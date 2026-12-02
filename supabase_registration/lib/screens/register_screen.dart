import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_client.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'confirm_screen.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false, _hide = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final email = _email.text.trim();
      final res = await supabase.auth.signUp(email: email, password: _password.text);
      if (!mounted) return;
      if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
        showMessage(context, 'This email is already registered. Please log in.', error: true);
      } else if (res.session == null) {
        // Email confirmation is ON: show the "check your email" screen.
        Navigator.of(context).pushReplacement(fadeRoute(EmailSentScreen(email: email)));
      } else {
        showMessage(context, 'Account created successfully!');
        Navigator.of(context).pushAndRemoveUntil(fadeRoute(const HomeScreen()), (_) => false);
      }
    } on AuthException catch (e) {
      if (mounted) showMessage(context, friendlyAuthError(e), error: true);
    } catch (_) {
      if (mounted) showMessage(context, 'Something went wrong. Check your internet connection.', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _eye() => IconButton(
        icon: Icon(_hide ? Icons.visibility_rounded : Icons.visibility_off_rounded, color: AppColors.muted),
        onPressed: () => setState(() => _hide = !_hide),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuthBackground(
          child: Stack(children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 56, 22, 22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(children: [
                    const Appear(child: LogoBadge(Icons.person_add_alt_1_rounded)),
                    const SizedBox(height: 18),
                    const Text('Create Account',
                        style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text('Join us in just a few seconds', style: TextStyle(color: Colors.white70, fontSize: 15)),
                    const SizedBox(height: 24),
                    Appear(
                      ms: 800,
                      child: AuthCard(
                        child: Form(
                          key: _formKey,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                              suffix: _eye(),
                              onChanged: (_) => setState(() {}),
                              validator: Validators.password,
                            ),
                            PasswordStrength(_password.text),
                            const SizedBox(height: 16),
                            AppField(
                              controller: _confirm,
                              label: 'Confirm password',
                              icon: Icons.lock_outline_rounded,
                              obscure: _hide,
                              suffix: _eye(),
                              action: TextInputAction.done,
                              onSubmit: _register,
                              validator: (v) => Validators.confirm(v, _password.text),
                            ),
                            const SizedBox(height: 24),
                            GradientButton(label: 'REGISTER', icon: Icons.how_to_reg_rounded, loading: _loading, onPressed: _register),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('Already have an account?', style: TextStyle(color: Colors.white70)),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Log in',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: Colors.white)),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ]),
        ),
      );
}
