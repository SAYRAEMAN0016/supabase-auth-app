import 'package:flutter/material.dart';
import '../utils/theme.dart';

/// Purple-to-pink gradient with soft floating circles.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});
  final Widget child;

  Widget _circle(double d, int alpha) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withAlpha(alpha)),
      );

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: kBrandGradient),
        child: Stack(fit: StackFit.expand, children: [
          Positioned(top: -70, left: -50, child: _circle(200, 30)),
          Positioned(top: 140, right: -60, child: _circle(160, 22)),
          Positioned(bottom: -80, left: 10, child: _circle(240, 22)),
          Positioned(bottom: 160, right: 36, child: _circle(64, 34)),
          SafeArea(child: child),
        ]),
      );
}

/// Fades and slides its child in when first shown.
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child, this.ms = 600});
  final Widget child;
  final int ms;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: ms),
        curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(
          opacity: v.clamp(0.0, 1.0).toDouble(),
          child: Transform.translate(offset: Offset(0, (1 - v) * 30), child: c),
        ),
        child: child,
      );
}

/// White rounded card with a soft shadow.
class AuthCard extends StatelessWidget {
  const AuthCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 30, offset: Offset(0, 14)),
          ],
        ),
        child: child,
      );
}

/// Round white badge with an icon, used as the screen logo.
class LogoBadge extends StatelessWidget {
  const LogoBadge(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
        width: 88,
        height: 88,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10))],
        ),
        child: Icon(icon, size: 44, color: AppColors.indigo),
      );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.obscure = false,
    this.keyboard,
    this.suffix,
    this.onChanged,
    this.action = TextInputAction.next,
    this.onSubmit,
  });
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType? keyboard;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final TextInputAction action;
  final VoidCallback? onSubmit;

  OutlineInputBorder _border(Color c, [double w = 0]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: w == 0 ? BorderSide.none : BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        validator: validator,
        onChanged: onChanged,
        textInputAction: action,
        onFieldSubmitted: (_) => onSubmit?.call(),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppColors.indigo),
          suffixIcon: suffix,
          filled: true,
          fillColor: AppColors.field,
          border: _border(Colors.transparent),
          enabledBorder: _border(Colors.transparent),
          focusedBorder: _border(AppColors.indigo, 1.8),
          errorBorder: _border(AppColors.red, 1.4),
          focusedErrorBorder: _border(AppColors.red, 1.8),
        ),
      );
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onPressed, this.loading = false, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onPressed == null && !loading ? 0.6 : 1,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            height: 54,
            decoration: BoxDecoration(
              gradient: kBrandGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Color(0x554F46E5), blurRadius: 16, offset: Offset(0, 8))],
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: loading ? null : onPressed,
              child: Center(
                child: loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.6, color: Colors.white),
                      )
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white), const SizedBox(width: 8)],
                        Text(label,
                            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
                      ]),
              ),
            ),
          ),
        ),
      );
}

/// Live password-strength bar with a requirement checklist.
class PasswordStrength extends StatelessWidget {
  const PasswordStrength(this.password, {super.key});
  final String password;

  @override
  Widget build(BuildContext context) {
    final checks = <(String, bool)>[
      ('At least 8 characters', password.length >= 8),
      ('One uppercase letter', RegExp(r'[A-Z]').hasMatch(password)),
      ('One lowercase letter', RegExp(r'[a-z]').hasMatch(password)),
      ('One number', RegExp(r'\d').hasMatch(password)),
    ];
    final score = checks.where((c) => c.$2).length;
    final color = score <= 1 ? AppColors.red : (score <= 3 ? AppColors.orange : AppColors.green);
    final label = password.isEmpty ? '' : (score <= 1 ? 'Weak' : (score <= 3 ? 'Medium' : 'Strong'));
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 6,
                margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                decoration: BoxDecoration(
                  color: i < score && password.isNotEmpty ? color : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 2, children: [
          for (final c in checks)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(c.$2 ? Icons.check_circle : Icons.circle_outlined,
                  size: 14, color: c.$2 ? AppColors.green : AppColors.muted),
              const SizedBox(width: 4),
              Text(c.$1, style: TextStyle(fontSize: 11.5, color: c.$2 ? AppColors.green : AppColors.muted)),
            ]),
        ]),
      ]),
    );
  }
}
