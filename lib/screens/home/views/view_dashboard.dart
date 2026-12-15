import 'package:flutter/material.dart';
import '../../../config/theme/app_theme.dart';

/// Panel principal para sesiones iniciadas.
/// Las opciones replican las del sidebar y usan los mismos índices que
/// `HomeScreen._buildCurrentView`, así que `onNavigate` es `_onTabSelected`.
class ViewDashboard extends StatelessWidget {
  final bool isAdmin;
  final bool isRRHH;
  final ValueChanged<int> onNavigate;

  const ViewDashboard({
    super.key,
    required this.isAdmin,
    required this.isRRHH,
    required this.onNavigate,
  });

  String get _title {
    if (isAdmin) return 'Panel de administración';
    if (isRRHH) return 'Panel de empresa';
    return 'Mi panel';
  }

  String get _subtitle {
    if (isAdmin)
      return 'Gestiona empresas, consultas y la actividad del sistema.';
    if (isRRHH)
      return 'Revisa y gestiona tus vacantes, candidatos, hojas de vida y consultas.';
    return 'Todo lo que puedes hacer en NEOGENESIS IA.';
  }

  List<_DashItem> get _items {
    // Mismo criterio que el sidebar: admin y RRHH no usan las vistas de candidato.
    final candidateSide = !isAdmin && !isRRHH;

    return [
      const _DashItem(
        label: 'Vacantes',
        description: 'Consulta las vacantes disponibles.',
        icon: Icons.work_outline,
        index: 1,
      ),
      if (candidateSide)
        const _DashItem(
          label: 'Mi Hoja de Vida',
          description: 'Completa y actualiza tu hoja de vida.',
          icon: Icons.description_outlined,
          index: 2,
        ),
      if (candidateSide)
        const _DashItem(
          label: 'Asistente RRHH',
          description: 'Resuelve tus dudas con el área de recursos humanos.',
          icon: Icons.support_agent_outlined,
          index: 4,
        ),
      _DashItem(
        label: 'Perfil',
        description: 'Revisa y edita los datos de tu cuenta.',
        icon: Icons.person_outline,
        index: candidateSide ? 3 : 2,
      ),
      if (isAdmin)
        const _DashItem(
          label: 'Verificar empresas',
          description: 'Revisa las empresas registradas.',
          icon: Icons.business_outlined,
          index: 4,
        ),
      if (isAdmin)
        const _DashItem(
          label: 'Logs',
          description: 'Consulta el registro de actividad del sistema.',
          icon: Icons.terminal_outlined,
          index: 5,
        ),
      if (isAdmin || isRRHH)
        const _DashItem(
          label: 'Consultas a RRHH',
          description: 'Atiende las consultas enviadas por los candidatos.',
          icon: Icons.mark_unread_chat_alt_outlined,
          index: 6,
        ),
      if (isAdmin || isRRHH)
        const _DashItem(
          label: 'Reporte de candidatos',
          description: 'Analiza el estado de los candidatos.',
          icon: Icons.assessment_outlined,
          index: 7,
        ),
      if (isAdmin || isRRHH)
        const _DashItem(
          label: 'Biblioteca de CV',
          description: 'Busca y revisa las hojas de vida.',
          icon: Icons.folder_open_outlined,
          index: 8,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final padding = screenWidth < 600 ? 20.0 : 32.0;
        const maxContentWidth = 1100.0;
        const spacing = 16.0;

        final contentWidth = (screenWidth - padding * 2).clamp(
          0.0,
          maxContentWidth,
        );
        final columns = contentWidth >= 900 ? 3 : (contentWidth >= 560 ? 2 : 1);
        final cardWidth = (contentWidth - spacing * (columns - 1)) / columns;

        return SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _title,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _subtitle,
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final item in items)
                        SizedBox(
                          width: cardWidth,
                          child: _DashCard(
                            item: item,
                            onTap: () => onNavigate(item.index),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DashItem {
  final String label;
  final String description;
  final IconData icon;
  final int index;

  const _DashItem({
    required this.label,
    required this.description,
    required this.icon,
    required this.index,
  });
}

class _DashCard extends StatelessWidget {
  final _DashItem item;
  final VoidCallback onTap;

  const _DashCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryGreen.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppTheme.lightGreenBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: AppTheme.primaryGreen, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
