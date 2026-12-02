import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';

class Validators {
  static String? required(String? v, String name) =>
      (v == null || v.trim().isEmpty) ? '$name is required' : null;

  static String? email(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Email is required';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password is required';
    if (s.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(s)) return 'Add at least one uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(s)) return 'Add at least one lowercase letter';
    if (!RegExp(r'\d').hasMatch(s)) return 'Add at least one number';
    return null;
  }

  static String? confirm(String? v, String password) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != password) return 'Passwords do not match';
    return null;
  }
}

/// Turns Supabase error text into a friendly message.
String friendlyAuthError(AuthException e) {
  final m = e.message.toLowerCase();
  if (m.contains('invalid login credentials')) {
    return 'Wrong email or password. Please try again.';
  }
  if (m.contains('email not confirmed')) {
    return 'Your email is not confirmed yet. Open the link we emailed you.';
  }
  if (m.contains('already registered') || m.contains('already been registered')) {
    return 'This email is already registered. Please log in.';
  }
  if (m.contains('rate limit') || m.contains('too many')) {
    return 'Too many attempts. Please wait a few minutes and try again.';
  }
  return e.message;
}

void showMessage(BuildContext context, String text,
    {bool error = false, SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? AppColors.red : AppColors.green,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      action: action,
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ]),
    ));
}

String formatDate(String? iso) {
  final d = DateTime.tryParse(iso ?? '')?.toLocal();
  if (d == null) return '-';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${months[d.month - 1]} ${d.year}, $h:${d.minute.toString().padLeft(2, '0')} $ap';
}

/// Smooth fade + slide page transition.
Route<T> fadeRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) {
        final c = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );
