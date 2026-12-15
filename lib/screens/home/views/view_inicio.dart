import 'package:flutter/material.dart';

import '../../../config/theme/app_theme.dart';
import '../widgets/home_carousel.dart';

/// Pantalla de inicio pública (visitantes sin sesión).
///
/// Solo contiene: hero con "Comenzar gratis" y "Conocer más", carrusel,
/// "Nuestros servicios" y "Acerca de". Con sesión iniciada, `HomeScreen`
/// muestra el dashboard del rol en su lugar.
class ViewInicio extends StatefulWidget {
  /// Abre el flujo de registro (selector usuario / empresa).
  final VoidCallback onRegisterPressed;

  /// Abre el inicio de sesión.
  final VoidCallback onLoginPressed;

  const ViewInicio({
    super.key,
    required this.onRegisterPressed,
    required this.onLoginPressed,
  });

  @override
  State<ViewInicio> createState() => _ViewInicioState();
}

class _Service {
  final IconData icon;
  final String title;
  final String description;
  final List<String> features;

  const _Service({
    required this.icon,
    required this.title,
    required this.description,
    required this.features,
  });
}

const _services = [
  _Service(
    icon: Icons.people_outline,
    title: 'Gestión de Empleados',
    description: 'Administra la información y el rendimiento de tu equipo.',
    features: [
      'Expedientes digitales consolidados',
      'Evaluaciones de desempeño automáticas',
      'Seguimiento de asistencia e incidencias',
    ],
  ),
  _Service(
    icon: Icons.calculate_outlined,
    title: 'Nómina Inteligente',
    description:
        'Simplifica el cálculo y control de la nómina de tu organización.',
    features: [
      'Cálculo automático de salarios',
      'Control de deducciones y prestaciones',
      'Reportes de nómina organizados',
    ],
  ),
  _Service(
    icon: Icons.analytics_outlined,
    title: 'Análisis de Datos',
    description:
        'Convierte los datos de tu equipo en decisiones más oportunas.',
    features: [
      'Indicadores de gestión humana',
      'Reportes visuales en tiempo real',
      'Apoyo para la toma de decisiones',
    ],
  ),
  _Service(
    icon: Icons.security_outlined,
    title: 'Seguridad y Permisos',
    description: 'Protege la información y controla el acceso a cada módulo.',
    features: [
      'Roles y permisos personalizados',
      'Protección de datos sensibles',
      'Control de actividad de usuarios',
    ],
  ),
  _Service(
    icon: Icons.psychology_outlined,
    title: 'Selección Inteligente',
    description:
        'Encuentra los candidatos con mayor afinidad con cada vacante.',
    features: [
      'Comparación semántica de CVs',
      'Puntaje por experiencia y habilidades',
      'Ranking automático de candidatos',
    ],
  ),
];

class _ViewInicioState extends State<ViewInicio> {
  final _scrollController = ScrollController();
  final _servicesKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToServices() {
    final target = _servicesKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            _Hero(
              onStart: widget.onRegisterPressed,
              onLearnMore: _scrollToServices,
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: const HomeCarousel(),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              key: _servicesKey,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const Text(
                    'Nuestros Servicios',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Soluciones inteligentes diseñadas para optimizar la gestión de tu organización.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                  const SizedBox(height: 32),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final cardWidth = width > 800
                          ? (width - 48) / 4
                          : (width > 500 ? (width - 16) / 2 : width);

                      return Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          for (final service in _services)
                            SizedBox(
                              width: cardWidth,
                              child: _ServiceCard(
                                service: service,
                                onTap: () => _showServiceDetail(service),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            const _About(),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  void _showServiceDetail(_Service service) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 620),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.lightGreenBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        service.icon,
                        color: AppTheme.primaryGreen,
                        size: 28,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar',
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  service.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  service.description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Capacidades destacadas:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                for (final feature in service.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: AppTheme.primaryGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                // Esta pantalla solo la ve un visitante sin sesión, así que el
                // módulo se explora después de iniciar sesión.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      widget.onLoginPressed();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Iniciar sesión para explorar',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Hero
// ============================================================
class _Hero extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onLearnMore;

  const _Hero({required this.onStart, required this.onLearnMore});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCEFE4), Color(0xFFEAF4ED)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 24,
              vertical: compact ? 28 : 40,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 20,
              runSpacing: 20,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: compact ? constraints.maxWidth : 500,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: compact ? 28 : 38,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                          children: const [
                            TextSpan(text: 'NeoGenesis '),
                            TextSpan(
                              text: 'IA',
                              style: TextStyle(color: AppTheme.primaryGreen),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'El futuro de la gestión humana, más inteligente y eficiente.',
                        style: TextStyle(
                          fontSize: compact ? 18 : 20,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Automatiza, optimiza y transforma la forma en que las organizaciones gestionan su talento humano con el poder de la Inteligencia Artificial.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: compact ? 18 : 24),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ElevatedButton(
                            onPressed: onStart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Comenzar gratis',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: onLearnMore,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.primaryGreen,
                              side: const BorderSide(
                                color: AppTheme.primaryGreen,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Conocer más',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!compact)
                  Image.asset(
                    'assets/images/logo_Neogenesis.png',
                    width: 240,
                    height: 240,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.auto_awesome,
                      size: 180,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// Tarjeta de servicio
// ============================================================
class _ServiceCard extends StatelessWidget {
  final _Service service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.lightGreenBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(service.icon, color: AppTheme.primaryGreen, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              service.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service.description,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Text(
                  'Saber más',
                  style: TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AppTheme.primaryGreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Acerca de
// ============================================================
class _About extends StatelessWidget {
  const _About();

  static const _highlights = [
    (
      Icons.bolt_outlined,
      'Selección más ágil',
      'Compara hojas de vida con cada vacante y ordena a los candidatos por afinidad.',
    ),
    (
      Icons.support_agent_outlined,
      'Dudas resueltas',
      'Un asistente responde consultas de RRHH y escala a una persona cuando hace falta.',
    ),
    (
      Icons.shield_outlined,
      'Acceso por roles',
      'Cada persona ve solo lo que le corresponde, con trazabilidad de la actividad.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFEAF4ED),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          const Text(
            'Acerca de NeoGenesis IA',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 750),
            child: Text(
              'NeoGenesis IA es una plataforma de gestión del talento humano para equipos de recursos humanos y reclutamiento. Reúne en un solo lugar las vacantes, las hojas de vida y las consultas de los empleados, y usa inteligencia artificial para apoyar la selección de personal y la atención interna.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 15,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 32),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final itemWidth = width > 800
                  ? (width.clamp(0.0, 900.0) - 32) / 3
                  : width;

              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  for (final (icon, title, text) in _highlights)
                    SizedBox(
                      width: itemWidth,
                      child: Column(
                        children: [
                          Icon(icon, color: AppTheme.primaryGreen, size: 30),
                          const SizedBox(height: 8),
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
