import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_client.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false, _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await supabase.auth
          .signInWithPassword(email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      showMessage(context, 'Login successful! Welcome back.');
      Navigator.of(context).pushReplacement(fadeRoute(const HomeScreen()));
    } on AuthException catch (e) {
      if (!mounted) return;
      final notConfirmed = e.message.toLowerCase().contains('email not confirmed');
      showMessage(
        context,
        friendlyAuthError(e),
        error: true,
        action: notConfirmed
            ? SnackBarAction(
                label: 'RESEND',
                textColor: Colors.white,
                onPressed: () async {
                  try {
                    await supabase.auth.resend(type: OtpType.signup, email: _email.text.trim());
                    if (mounted) showMessage(context, 'Confirmation email sent again.');
                  } on AuthException catch (err) {
                    if (mounted) showMessage(context, friendlyAuthError(err), error: true);
                  }
                },
              )
            : null,
      );
    } catch (_) {
      if (mounted) showMessage(context, 'Something went wrong. Check your internet connection.', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuthBackground(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(children: [
                  const Appear(child: LogoBadge(Icons.lock_person_rounded)),
                  const SizedBox(height: 18),
                  const Text('Welcome Back',
                      style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Sign in to continue', style: TextStyle(color: Colors.white70, fontSize: 15)),
                  const SizedBox(height: 26),
                  Appear(
                    ms: 800,
                    child: AuthCard(
                      child: Form(
                        key: _formKey,
                        child: Column(children: [
                          AppField(
                            controller: _email,
                            label: 'Email address',
                            icon: Icons.email_rounded,
                            keyboard: TextInputType.emailAddress,
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 16),
                          AppField(
                            controller: _password,
                            label: 'Password',
                            icon: Icons.lock_rounded,
                            obscure: _hide,
                            action: TextInputAction.done,
                            onSubmit: _login,
                            validator: (v) => Validators.required(v, 'Password'),
                            suffix: IconButton(
                              icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: AppColors.muted),
                              onPressed: () => setState(() => _hide = !_hide),
                            ),
                          ),
                          const SizedBox(height: 24),
                          GradientButton(label: 'LOG IN', icon: Icons.login_rounded, loading: _loading, onPressed: _login),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text("Don't have an account?", style: TextStyle(color: Colors.white70)),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(fadeRoute(const RegisterScreen())),
                      child: const Text('Register',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: Colors.white)),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      );
}
