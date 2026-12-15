import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/theme/app_theme.dart';
import '../../core/utils/app_error_handler.dart';
import '../../core/utils/validators.dart';
import '../../data/services/api_service.dart';
import '../../data/services/audit_service.dart';
import '../../main.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_button.dart';

class LoginModal extends StatefulWidget {
  const LoginModal({super.key});

  @override
  State<LoginModal> createState() => _LoginModalState();
}

class _LoginModalState extends State<LoginModal> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nitController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late final ApiService _apiService;
  late final AuditService _auditService;

  bool _isEmpresa = false;
  final bool _rememberMe = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService(supabase);
    _auditService = AuditService(supabase);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nitController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final nit = _nitController.text.trim();

    setState(() => _isLoading = true);

    try {
      // 1. Iniciar sesión en Supabase
      await _apiService.login(email: email, password: password);

      // 2. Obtener el perfil del usuario logueado
      final userProfile = await _apiService.getCurrentUserProfile();
      final currentUserId = supabase.auth.currentUser?.id;

      // 3. Validar NIT si seleccionó Empresa
      if (_isEmpresa) {
        if (userProfile == null || userProfile.companyNit != nit) {
          await _apiService.signOut();
          _showMessage(
            'El NIT ingresado no coincide con el registrado en esta cuenta corporativa.',
            isError: true,
          );
          return;
        }
      }

      await _auditService.logAuthAttempt(
        email: email,
        exitoso: true,
        usuarioId: currentUserId,
      );

      if (!mounted) return;
      Navigator.pop(context);
      _showMessage('Inicio de sesión exitoso.', isError: false);
    } on AuthException catch (error) {
      if (!mounted) return;
      await _auditService.logAuthAttempt(
        email: email,
        exitoso: false,
        detalleError: error.message,
      );
      if (!mounted) return;
      AppErrorHandler.show(context, error, onRetry: _signIn);
    } catch (error) {
      if (!mounted) return;
      await _auditService.logAuthAttempt(
        email: email,
        exitoso: false,
        detalleError: error.toString(),
      );
      if (!mounted) return;
      AppErrorHandler.show(context, error, onRetry: _signIn);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : AppTheme.primaryGreen,
      ),
    );
  }

  Widget? _hideCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 800 && size.height >= 560;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850, maxHeight: 620),
        child: Builder(
          builder: (context) {
            final brandPanel = Container(
              color: AppTheme.lightGreenBg,
              padding: EdgeInsets.all(isWide ? 32 : 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/logo_Neogenesis.png',
                    height: isWide ? 120 : 72,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.auto_awesome,
                      size: isWide ? 100 : 56,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  SizedBox(height: isWide ? 20 : 10),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: isWide ? 22 : 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                      children: const [
                        TextSpan(text: 'Bienvenido a\n'),
                        TextSpan(
                          text: 'NeoGenesis ',
                          style: TextStyle(color: AppTheme.textDark),
                        ),
                        TextSpan(
                          text: 'IA',
                          style: TextStyle(color: AppTheme.primaryGreen),
                        ),
                      ],
                    ),
                  ),
                  if (isWide) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Inicia sesión para acceder a todas las funcionalidades de la plataforma y gestionar tu información de manera segura.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            );

            final formPanel = Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 20,
                vertical: 24,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isEmpresa = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: !_isEmpresa
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: !_isEmpresa
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.05,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Usuario',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: !_isEmpresa
                                        ? AppTheme.primaryGreen
                                        : Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isEmpresa = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _isEmpresa
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: _isEmpresa
                                      ? [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.05,
                                            ),
                                            blurRadius: 4,
                                          ),
                                        ]
                                      : [],
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Empresa',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: _isEmpresa
                                        ? AppTheme.primaryGreen
                                        : Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isEmpresa ? 'Portal de Empresas' : 'Portal de Usuarios',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEmpresa
                          ? 'Ingresa el NIT y tus credenciales'
                          : 'Ingresa tus credenciales para continuar',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    if (_isEmpresa) ...[
                      CustomTextField(
                        controller: _nitController,
                        hintText: 'NIT de la empresa',
                        prefixIcon: Icons.business_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        maxLength: 10,
                        validator: FormValidators.companyNit,
                      ),
                      const SizedBox(height: 14),
                    ],
                    CustomTextField(
                      controller: _emailController,
                      hintText: 'Correo electrónico',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      inputFormatters: [FormValidators.emailInputFormatter],
                      maxLength: 254,
                      buildCounter: _hideCounter,
                      validator: FormValidators.email,
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _passwordController,
                      hintText: 'Contraseña',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      onSuffixPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                      validator: (value) => value == null || value.isEmpty
                          ? 'Ingresa tu contraseña'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: CustomButton(
                        text: 'Iniciar sesión',
                        onPressed: _signIn,
                        isLoading: _isLoading,
                      ),
                    ),
                  ],
                ),
              ),
            );

            if (isWide) {
              return Row(
                children: [
                  Expanded(child: brandPanel),
                  Expanded(
                    child: SingleChildScrollView(
                      child: formPanel,
                    ), // scroll también aquí
                  ),
                ],
              );
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [brandPanel, formPanel],
              ),
            );
          },
        ),
      ),
    );
  }
}
