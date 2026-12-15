# NEOGENESIS IA

Aplicación Flutter conectada a Supabase.

## Roles y pantalla de inicio

- **Sin sesión:** solo la landing pública (`view_inicio.dart`): Comenzar gratis, Conocer más, carrusel, Nuestros servicios y Acerca de.
- **Usuario:** dashboard con Vacantes, Mi Hoja de Vida, Asistente RRHH y Perfil.
- **Empresa / reclutador** (mismo rol, `isRRHH`): dashboard con Vacantes, Perfil, Consultas a RRHH, Reporte de candidatos y Biblioteca de CV.
- **Administrador:** dashboard con Verificar empresas, Logs y las opciones de empresa.

Las opciones del dashboard (`view_dashboard.dart`) son las mismas del sidebar y usan los mismos índices que `HomeScreen._buildCurrentView`. Si agregas una vista, actualiza los tres sitios.

## Estructura de `lib/`

```
lib/
  main.dart                 Inicialización de Supabase y MaterialApp
  config/theme/             Tema y colores (AppTheme)
  core/
    utils/                  Validadores, manejo de errores, exportación a Excel
    widgets/                Widgets reutilizables (botón, campo de texto, tarjeta, fondo)
  data/
    models/                 Modelos de datos
    services/               Acceso a Supabase y lógica de negocio
  screens/
    auth/                   Login, registro y OTP
    candidates/             Ranking, selección y entrevista de candidatos
    home/
      home_screen.dart      Shell: sidebar, drawer móvil y selección de vista
      views/                Vistas que se muestran dentro del shell (view_*.dart)
      widgets/              Sidebar y carrusel de la pantalla de inicio
    profile/                Disponibilidad del reclutador
```

## Ejecutar en local

Las credenciales de Supabase se pasan en tiempo de compilación:

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://TU-PROYECTO.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICA
```

El despliegue web (`.github/workflows/deploy_web.yml`) las toma de los secretos `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` del repositorio y publica en GitHub Pages al hacer push a `develop`. Si el workflow falla en `flutter analyze` o `flutter test`, no se publica la nueva versión.

En Supabase (Authentication → URL Configuration) agrega la URL de GitHub Pages como *Site URL* y *Redirect URL*.

## Asistente interno de RRHH

El asistente responde consultas de empleados usando documentos activos de
`public.hr_knowledge_documents`. Si no puede respaldar una respuesta con una
fuente pertinente, registra la consulta como `waiting_for_hr` y la muestra en
la bandeja **Consultas a RRHH**. Las consultas y las respuestas humanas quedan
guardadas en `public.hr_assistant_interactions`.

### Despliegue

1. Aplica la migración `supabase/migrations/202610290001_create_hr_assistant.sql`.
2. Despliega la función `hr-assistant` con verificación JWT habilitada.
3. Configura `OPENAI_API_KEY` como secreto de Supabase. Opcionalmente, configura
   `OPENAI_MODEL` (por defecto `gpt-4o-mini`). La clave nunca debe incluirse en
   la aplicación Flutter.
4. Agrega documentos internos en `hr_knowledge_documents` con título, área y
   contenido; RRHH puede administrarlos desde Supabase. Solo los documentos
   activos se consideran para las respuestas.

La función permite consultar únicamente a perfiles con rol `Empleado` que no
estén inactivos. RRHH y administradores pueden consultar la bandeja y responder
las preguntas escaladas; cada empleado solo puede leer su propio historial.
