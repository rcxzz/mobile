import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/user_account.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/form_validators.dart';
import '../widgets/app_background.dart';
import '../widgets/validated_input.dart';

class RegisterUserScreen extends StatefulWidget {
  const RegisterUserScreen({super.key});

  @override
  State<RegisterUserScreen> createState() => _RegisterUserScreenState();
}

class _RegisterUserScreenState extends State<RegisterUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  bool _loading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final username = _usernameController.text.trim();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    try {
      await _authService.cadastrar(
        username: username,
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      final user = UserAccount(
        username: username,
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      if (!mounted) return;
      Navigator.pop(context, user);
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
          content: Text('Não foi possível concluir o cadastro.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: _loading ? null : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'CADASTRO',
                              style: TextStyle(fontSize: 32, letterSpacing: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ValidatedInput(
                      label: 'Usuário',
                      controller: _usernameController,
                      hintText: 'Ex: jogador01',
                      validator: (v) {
                        if (v == null || v.trim().length < 3) {
                          return 'O usuário deve ter no mínimo 3 caracteres';
                        }
                        return null;
                      },
                    ),
                    ValidatedInput(
                      label: 'Nome',
                      controller: _nameController,
                      hintText: 'Nome completo',
                      validator: (v) => FormValidators.requiredField(v, 'Nome'),
                    ),
                    ValidatedInput(
                      label: 'Email',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      hintText: 'exemplo@email.com',
                      validator: FormValidators.validateEmail,
                    ),
                    ValidatedInput(
                      label: 'Telefone (DDD + Número)',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      hintText: 'Ex: 42999998888',
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      validator: FormValidators.validatePhone,
                    ),
                    ValidatedInput(
                      label: 'Senha',
                      controller: _passwordController,
                      obscureText: true,
                      hintText: 'Mínimo 6 caracteres',
                      validator: FormValidators.validatePassword,
                    ),
                    ValidatedInput(
                      label: 'Confirmar senha',
                      controller: _confirmPasswordController,
                      obscureText: true,
                      hintText: 'Repita a senha',
                      validator: (v) {
                        if (v == null || v != _passwordController.text) {
                          return 'A confirmação deve ser igual à senha';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 210,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleRegister,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'AVANÇAR',
                                style: TextStyle(fontSize: 21, letterSpacing: 1.2),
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