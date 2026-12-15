// Cliente LLM para las Edge Functions.
//
// Habla el protocolo "Chat Completions" de OpenAI, que también implementan
// Gemini (Google AI Studio), Groq y otros proveedores. Cambiar de proveedor es
// solo cambiar variables de entorno, sin tocar el código:
//
//   LLM_API_KEY            clave del proveedor (si falta, usa OPENAI_API_KEY)
//   LLM_BASE_URL           URL base de la API compatible con OpenAI
//   LLM_MODEL              nombre del modelo (si falta, usa OPENAI_MODEL)
//   LLM_REASONING_EFFORT   opcional: "minimal" | "low" | "medium" | "high"
//                          (solo para modelos con razonamiento; ver README)

export type LlmConfig = {
  apiKey: string;
  baseUrl: string;
  model: string;
  reasoningEffort?: string;
};

export type JsonRequest = {
  system: string;
  user: string;
  schemaName: string;
  schema: Record<string, unknown>;
  /** En modelos con razonamiento, los tokens de "pensamiento" cuentan aquí. */
  maxTokens: number;
  timeoutMs: number;
};

export class LlmError extends Error {
  constructor(message: string, readonly status: number, readonly body: string) {
    super(message);
    this.name = 'LlmError';
  }
}

export function getLlmConfig(): LlmConfig | null {
  const apiKey = Deno.env.get('LLM_API_KEY') ?? Deno.env.get('OPENAI_API_KEY');
  if (!apiKey) return null;

  return {
    apiKey,
    baseUrl: (Deno.env.get('LLM_BASE_URL') ?? 'https://api.openai.com/v1').replace(/\/+$/, ''),
    model: Deno.env.get('LLM_MODEL') ?? Deno.env.get('OPENAI_MODEL') ?? 'gpt-4o-mini',
    reasoningEffort: Deno.env.get('LLM_REASONING_EFFORT') || undefined,
  };
}

/**
 * Pide una respuesta JSON que cumpla `schema`.
 *
 * Primero usa `json_schema` (salida estructurada). Si el proveedor o el modelo
 * no lo soporta (HTTP 400/422), reintenta con `json_object` y el esquema
 * dentro del prompt compartiendo el presupuesto restante de `timeoutMs`.
 * En ambos casos se valida que la respuesta sea JSON.
 * Un timeout lanza `AbortError`; un error del proveedor lanza `LlmError`.
 */
export async function completeJson<T>(config: LlmConfig, request: JsonRequest): Promise<T> {
  const startedAt = Date.now();
  const baseTimeoutMs = Math.max(1000, request.timeoutMs);

  const structured = await send(
    config,
    request,
    {
      type: 'json_schema',
      json_schema: { name: request.schemaName, strict: true, schema: request.schema },
    },
    request.system,
    baseTimeoutMs,
    'json_schema',
  );

  if (structured.ok) return parseContent<T>(await structured.json());

  const structuredError = await structured.text();
  if (structured.status !== 400 && structured.status !== 422) {
    throw new LlmError('El proveedor de IA respondió con error.', structured.status, structuredError);
  }

  const elapsedMs = Date.now() - startedAt;
  const remainingTimeoutMs = baseTimeoutMs - elapsedMs;
  if (remainingTimeoutMs <= 250) {
    throw new DOMException(
      `Tiempo agotado tras rechazar json_schema (timeoutMs=${baseTimeoutMs}, elapsedMs=${elapsedMs}, model=${config.model}, baseUrl=${config.baseUrl})`,
      'AbortError',
    );
  }

  console.warn(
    'El proveedor rechazó json_schema; se reintenta con json_object.',
    structured.status,
    `remainingTimeoutMs=${remainingTimeoutMs}`,
    structuredError.slice(0, 300),
  );

  const fallbackSystem =
    `${request.system}\n\nResponde únicamente con un objeto JSON válido, sin texto adicional ni bloques de código, que cumpla este esquema JSON:\n${JSON.stringify(request.schema)}`;

  const fallback = await send(
    config,
    request,
    { type: 'json_object' },
    fallbackSystem,
    remainingTimeoutMs,
    'json_object',
  );

  if (!fallback.ok) {
    throw new LlmError('El proveedor de IA respondió con error.', fallback.status, await fallback.text());
  }
  return parseContent<T>(await fallback.json());
}

async function send(
  config: LlmConfig,
  request: JsonRequest,
  responseFormat: Record<string, unknown>,
  system: string,
  timeoutMs: number,
  phase: 'json_schema' | 'json_object',
): Promise<Response> {
  const body: Record<string, unknown> = {
    model: config.model,
    temperature: 0,
    max_completion_tokens: request.maxTokens,
    messages: [
      { role: 'system', content: system },
      { role: 'user', content: request.user },
    ],
    response_format: responseFormat,
  };
  if (config.reasoningEffort) body.reasoning_effort = config.reasoningEffort;

  const controller = new AbortController();
  const timeout = setTimeout(() => {
    controller.abort(
      new DOMException(
        `Request aborted after ${timeoutMs}ms (phase=${phase}, model=${config.model}, baseUrl=${config.baseUrl})`,
        'AbortError',
      ),
    );
  }, timeoutMs);

  try {
    return await fetch(`${config.baseUrl}/chat/completions`, {
      method: 'POST',
      signal: controller.signal,
      headers: { Authorization: `Bearer ${config.apiKey}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    });
  } finally {
    clearTimeout(timeout);
  }
}

function parseContent<T>(completion: { choices?: Array<{ message?: { content?: unknown } }> }): T {
  const content = completion.choices?.[0]?.message?.content;
  if (typeof content !== 'string' || content.trim() === '') {
    throw new LlmError('El proveedor de IA devolvió una respuesta vacía.', 200, '');
  }
  // Algunos modelos envuelven el JSON en ```json ... ```.
  const clean = content.trim().replace(/^```(?:json)?\s*/i, '').replace(/\s*```$/, '');
  try {
    return JSON.parse(clean) as T;
  } catch {
    throw new LlmError('El proveedor de IA no devolvió un JSON válido.', 200, clean.slice(0, 300));
  }
}