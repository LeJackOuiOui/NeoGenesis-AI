// Búsqueda web opcional para el asistente de RRHH (Tavily).
//
// Secretos:
//   TAVILY_API_KEY      clave de https://app.tavily.com (plan gratuito, sin tarjeta)
//   WEB_SEARCH_MODE     off (por defecto) | fallback | only
//                         off      nunca busca en internet
//                         fallback busca en internet solo si la base interna no responde
//                         only     ignora la base interna y busca siempre en internet
//   WEB_SEARCH_CONTEXT  texto que se agrega a la búsqueda (por defecto "Colombia")

export type WebSearchMode = 'off' | 'fallback' | 'only';

export type WebResult = { title: string; url: string; content: string };

export function getWebSearchMode(): WebSearchMode {
  const mode = (Deno.env.get('WEB_SEARCH_MODE') ?? 'off').trim().toLowerCase();
  if (mode !== 'fallback' && mode !== 'only') return 'off';
  if (!Deno.env.get('TAVILY_API_KEY')) {
    console.warn(`WEB_SEARCH_MODE=${mode} pero falta TAVILY_API_KEY; la búsqueda web queda desactivada.`);
    return 'off';
  }
  return mode;
}

/** Devuelve hasta 5 resultados, o [] si la búsqueda falla (nunca lanza). */
export async function searchWeb(question: string): Promise<WebResult[]> {
  const apiKey = Deno.env.get('TAVILY_API_KEY');
  if (!apiKey) return [];

  const context = Deno.env.get('WEB_SEARCH_CONTEXT') ?? 'Colombia';
  const url = Deno.env.get('TAVILY_API_URL') ?? 'https://api.tavily.com/search';
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 8_000);

  try {
    const response = await fetch(url, {
      method: 'POST',
      signal: controller.signal,
      headers: { Authorization: `Bearer ${apiKey}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        query: `${question} ${context}`.trim().slice(0, 400),
        search_depth: 'basic',
        max_results: 5,
      }),
    });
    if (!response.ok) {
      console.error('La búsqueda web falló.', response.status, (await response.text()).slice(0, 300));
      return [];
    }
    const data = await response.json() as { results?: Array<Record<string, unknown>> };
    return (data.results ?? [])
      .filter((item) => typeof item.url === 'string' && typeof item.content === 'string')
      .map((item) => ({
        title: typeof item.title === 'string' && item.title.trim() ? item.title.trim() : String(item.url),
        url: String(item.url),
        content: String(item.content).slice(0, 2_000),
      }));
  } catch (error) {
    console.error('La búsqueda web falló.', error instanceof Error ? error.message : error);
    return [];
  } finally {
    clearTimeout(timeout);
  }
}
