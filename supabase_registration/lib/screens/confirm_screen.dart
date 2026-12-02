import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_client.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';

/// Shown after registration while Supabase waits for the email to be confirmed.
class EmailSentScreen extends StatefulWidget {
  const EmailSentScreen({super.key, required this.email});
  final String email;
  @override
  State<EmailSentScreen> createState() => _EmailSentScreenState();
}

class _EmailSentScreenState extends State<EmailSentScreen> {
  bool _sending = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await supabase.auth.resend(type: OtpType.signup, email: widget.email);
      if (mounted) showMessage(context, 'Confirmation email sent again.');
    } on AuthException catch (e) {
      if (mounted) showMessage(context, friendlyAuthError(e), error: true);
    } catch (_) {
      if (mounted) showMessage(context, 'Could not resend. Check your connection.', error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _step(int n, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.indigo,
            child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.ink, fontSize: 14.5))),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: AuthBackground(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Appear(
                  child: AuthCard(
                    child: Column(children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: kBrandGradient),
                        child: const Icon(Icons.mark_email_read_rounded, color: Colors.white, size: 50),
                      ),
                      const SizedBox(height: 18),
                      const Text('Check your email',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.ink)),
                      const SizedBox(height: 8),
                      const Text('Registration successful! We sent a confirmation link to',
                          textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text(widget.email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.indigo, fontSize: 16)),
                      const SizedBox(height: 18),
                      _step(1, 'Open your email inbox (check Spam too)'),
                      _step(2, 'Click "Confirm your mail" in the message'),
                      _step(3, 'Come back here and log in'),
                      const SizedBox(height: 20),
                      GradientButton(
                        label: 'GO TO LOGIN',
                        icon: Icons.login_rounded,
                        onPressed: () => Navigator.of(context)
                            .pushAndRemoveUntil(fadeRoute(const LoginScreen()), (_) => false),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: _sending ? null : _resend,
                        icon: _sending
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh_rounded),
                        label: const Text("Didn't get it? Resend email"),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
