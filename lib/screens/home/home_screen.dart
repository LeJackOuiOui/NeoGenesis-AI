import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/theme/app_theme.dart';
import '../../core/utils/app_error_handler.dart';
import 'widgets/custom_sidebar.dart';
import 'views/view_dashboard.dart';
import 'views/view_inicio.dart';
import 'views/view_vacantes.dart';
import 'views/view_logs.dart';
import 'views/view_perfil.dart';
import 'views/view_registros.dart';
import 'views/view_mi_cv.dart';
import 'views/view_hr_assistant.dart';
import 'views/view_hr_assistant_inbox.dart';
import 'views/view_candidate_report.dart';
import 'views/view_candidate_cv_library.dart';
import '../../main.dart';
import '../auth/login_modal.dart';
import '../auth/register_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool? _sidebarExpanded;
  late final StreamSubscription<AuthState> _authSubscription;

  bool get _isLoggedIn => supabase.auth.currentSession != null;

  bool get _isAdmin {
    final role =
        (supabase.auth.currentUser?.userMetadata?['role'] as String?)
            ?.toLowerCase() ??
        '';
    return role == 'administrador' || role == 'admin';
  }

  bool get _isRRHH {
    final metadata = supabase.auth.currentUser?.userMetadata;
    final role = metadata?['role']?.toString().toLowerCase();
    return metadata?['isRRHH'] == true ||
        role == 'responsable rrhh' ||
        role == 'responsable de recursos humanos' ||
        role == 'reclutador';
  }

  @override
  void initState() {
    super.initState();

    _authSubscription = supabase.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      // Al iniciar o cerrar sesión se vuelve al inicio: landing pública o
      // dashboard del rol, según corresponda.
      if (data.event == AuthChangeEvent.signedIn ||
          data.event == AuthChangeEvent.signedOut) {
        setState(() => _selectedIndex = 0);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  /// Sin sesión: landing pública. Con sesión: dashboard según el rol.
  Widget _buildHome() {
    if (!_isLoggedIn) {
      return ViewInicio(
        onRegisterPressed: _showRegisterOptionsModal,
        onLoginPressed: _showLoginOptionsModal,
      );
    }
    return ViewDashboard(
      isAdmin: _isAdmin,
      isRRHH: _isRRHH,
      onNavigate: _onTabSelected,
    );
  }

  Widget _buildCurrentView() {
    // Sin sesión solo existe la landing, sin importar el índice seleccionado.
    if (!_isLoggedIn) return _buildHome();

    switch (_selectedIndex) {
      case 1:
        return const ViewVacantes();
      case 2:
        return (!_isAdmin && !_isRRHH) ? const ViewMiCv() : const ViewPerfil();
      case 3:
        return (!_isAdmin && !_isRRHH)
            ? const ViewPerfil()
            : (_isAdmin ? const ViewRegistros() : _buildHome());
      case 4:
        if (_isAdmin) return const ViewRegistros();
        return !_isRRHH ? const ViewHrAssistant() : _buildHome();
      case 5:
        return _isAdmin ? const ViewLogs() : _buildHome();
      case 6:
        return (_isAdmin || _isRRHH)
            ? const ViewHrAssistantInbox()
            : _buildHome();
      case 7:
        return (_isAdmin || _isRRHH)
            ? const ViewCandidateReport()
            : _buildHome();
      case 8:
        return (_isAdmin || _isRRHH)
            ? const ViewCandidateCvLibrary()
            : _buildHome();
      case 0:
      default:
        return _buildHome();
    }
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _onLogoutPressed() async {
    try {
      await supabase.auth.signOut();
      if (!mounted) return;

      setState(() {
        _selectedIndex = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesión cerrada correctamente.'),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      AppErrorHandler.show(context, e, onRetry: _onLogoutPressed);
    }
  }

  void _showRegisterOptionsModal() {
    final screenContext = context;

    showDialog(
      context: screenContext,
      builder: (context) => Dialog(
        backgroundColor: AppTheme.textDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Crear una cuenta',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Selecciona cómo quieres registrarte en NEOGENESIS IA:',
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
              const SizedBox(height: 24),
              _buildModalOption(
                icon: Icons.person_outline,
                title: 'Registrarme como usuario',
                subtitle: 'Crea una cuenta personal',
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: screenContext,
                    builder: (context) => const RegisterModal(isRRHH: false),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildModalOption(
                icon: Icons.business_outlined,
                title: 'Registrarme como empresa',
                subtitle: 'Crea una cuenta para gestionar procesos de RRHH',
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: screenContext,
                    builder: (context) => const RegisterModal(isRRHH: true),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLoginOptionsModal() {
    showDialog(context: context, builder: (context) => const LoginModal());
  }

  Widget _buildModalOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    double iconSize = 22,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryGreen, size: iconSize),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey[400], fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = _isLoggedIn;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;
        final isSidebarExpanded =
            _sidebarExpanded ?? constraints.maxWidth < 900;
        final canExpandOnHover = constraints.maxWidth >= 900;

        final sidebar = CustomSidebar(
          selectedIndex: _selectedIndex,
          isLoggedIn: isLoggedIn,
          isAdmin: _isAdmin,
          isRRHH: _isRRHH,
          isExpanded: isSidebarExpanded,
          onNavigationSelected: _onTabSelected,
          onHoverChanged: canExpandOnHover
              ? (isHovered) {
                  setState(() {
                    _sidebarExpanded = isHovered;
                  });
                }
              : (_) {},
          onToggle: () {
            setState(() {
              _sidebarExpanded = !isSidebarExpanded;
            });
          },
          onLoginPressed: _showLoginOptionsModal,
          onRegisterPressed: _showRegisterOptionsModal,
          onLogoutPressed: _onLogoutPressed,
        );

        return Scaffold(
          appBar: isMobile
              ? AppBar(
                  title: const Text(
                    'NEOGENESIS IA',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.textDark,
                  elevation: 0,
                )
              : null,
          drawer: isMobile
              ? Drawer(
                  child: CustomSidebar(
                    selectedIndex: _selectedIndex,
                    isLoggedIn: isLoggedIn,
                    isAdmin: _isAdmin,
                    isRRHH: _isRRHH,
                    isExpanded: true,
                    onNavigationSelected: (index) {
                      Navigator.pop(context);
                      _onTabSelected(index);
                    },
                    onHoverChanged: (_) {},
                    onToggle: () {
                      Navigator.pop(context);
                    },
                    onLoginPressed: () {
                      Navigator.pop(context);
                      _showLoginOptionsModal();
                    },
                    onRegisterPressed: () {
                      Navigator.pop(context);
                      _showRegisterOptionsModal();
                    },
                    onLogoutPressed: () {
                      Navigator.pop(context);
                      _onLogoutPressed();
                    },
                  ),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile) sidebar,
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFDCEFE4), Color(0xFFEAF4ED)],
                        ),
                      ),
                    ),
                    Positioned(
                      top: -145,
                      right: -115,
                      child: Container(
                        width: 430,
                        height: 430,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.primaryGreen.withValues(alpha: 0.16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryGreen.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 110,
                              spreadRadius: 55,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildCurrentView(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
