import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import '../models/user_account.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/form_validators.dart';
import '../widgets/app_background.dart';
import '../widgets/validated_input.dart';
import 'home_catalog.dart';
import 'register_user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _authService.entrar(
        email: _loginController.text.trim(),
        senha: _passwordController.text,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeCatalogScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(AuthService.mensagemErro(e)),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Erro inesperado ao entrar. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _goToRegister() async {
    final newUser = await Navigator.push<UserAccount>(
      context,
      MaterialPageRoute(builder: (_) => const RegisterUserScreen()),
    );

    if (newUser != null && mounted) {
      setState(() {
        _loginController.text = newUser.email;
        _passwordController.text = newUser.password;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.success,
          content: Text('Cadastro concluído! Clique em ENTRAR.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipOval(
                      child: Image.asset(
                        AppAssets.logo,
                        width: 110,
                        height: 110,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accentPrimary.withValues(alpha: 0.6),
                              width: 2.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.sports_esports_rounded,
                            size: 56,
                            color: AppColors.accentSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'LOGIN',
                      style: TextStyle(fontSize: 36, letterSpacing: 2),
                    ),
                    const SizedBox(height: 26),
                    ValidatedInput(
                      label: 'Email',
                      controller: _loginController,
                      keyboardType: TextInputType.emailAddress,
                      hintText: 'exemplo@email.com',
                      validator: FormValidators.validateEmail,
                    ),
                    ValidatedInput(
                      label: 'Senha',
                      controller: _passwordController,
                      obscureText: true,
                      hintText: '••••••',
                      validator: FormValidators.validatePassword,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'ENTRAR',
                                style: TextStyle(fontSize: 22, letterSpacing: 1.5),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _loading ? null : _goToRegister,
                      child: const Text(
                        'Cadastre-se',
                        style: TextStyle(
                          fontSize: 19,
                          color: AppColors.accentSecondary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.accentSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}