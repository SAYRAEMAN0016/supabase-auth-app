import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_client.dart';
import '../utils/helpers.dart';
import '../utils/theme.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<User?> _future = _load();

  /// Fetches the authenticated user from Supabase.
  Future<User?> _load() async {
    try {
      final res = await supabase.auth.getUser();
      return res.user ?? supabase.auth.currentUser;
    } catch (_) {
      return supabase.auth.currentUser;
    }
  }

  Future<void> _logout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to continue.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(fadeRoute(const LoginScreen()), (_) => false);
  }

  Widget _tile(IconData icon, Color color, String label, String value, {bool copy = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 15, color: AppColors.ink, fontWeight: FontWeight.w600)),
            ]),
          ),
          if (copy)
            IconButton(
              tooltip: 'Copy',
              icon: const Icon(Icons.copy_rounded, size: 20, color: AppColors.muted),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                showMessage(context, 'Copied to clipboard');
              },
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: FutureBuilder<User?>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const AuthBackground(child: Center(child: CircularProgressIndicator(color: Colors.white)));
            }
            final user = snap.data;
            if (user == null) {
              return AuthBackground(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Could not load your account.', style: TextStyle(color: Colors.white, fontSize: 18)),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context)
                          .pushAndRemoveUntil(fadeRoute(const LoginScreen()), (_) => false),
                      child: const Text('Back to login'),
                    ),
                  ]),
                ),
              );
            }
            final email = user.email ?? 'unknown';
            final verified = user.emailConfirmedAt != null;
            return RefreshIndicator(
              onRefresh: () async {
                setState(() => _future = _load());
                await _future;
              },
              child: ListView(padding: EdgeInsets.zero, children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 34),
                  decoration: const BoxDecoration(
                    gradient: kBrandGradient,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(children: [
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        IconButton(
                          tooltip: 'Log out',
                          onPressed: _logout,
                          icon: const Icon(Icons.logout_rounded, color: Colors.white),
                        ),
                      ]),
                      Appear(
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white,
                          child: Text(email[0].toUpperCase(),
                              style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: AppColors.indigo)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text('Welcome!', style: TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(email,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withAlpha(45), borderRadius: BorderRadius.circular(20)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(verified ? Icons.verified_rounded : Icons.warning_amber_rounded,
                              size: 18, color: verified ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A)),
                          const SizedBox(width: 6),
                          Text(verified ? 'Email verified' : 'Email not verified',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ]),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Appear(
                        ms: 800,
                        child: Column(children: [
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 10, 10, 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [BoxShadow(color: Color(0x1A4F46E5), blurRadius: 22, offset: Offset(0, 8))],
                            ),
                            child: Column(children: [
                              _tile(Icons.email_rounded, AppColors.indigo, 'Email', email, copy: true),
                              const Divider(height: 1),
                              _tile(Icons.badge_rounded, AppColors.violet, 'User ID', user.id, copy: true),
                              const Divider(height: 1),
                              _tile(Icons.verified_user_rounded, AppColors.green, 'Email confirmed at', formatDate(user.emailConfirmedAt)),
                              const Divider(height: 1),
                              _tile(Icons.event_rounded, AppColors.orange, 'Account created', formatDate(user.createdAt)),
                              const Divider(height: 1),
                              _tile(Icons.login_rounded, AppColors.pink, 'Last sign-in', formatDate(user.lastSignInAt)),
                              const Divider(height: 1),
                              _tile(Icons.hub_rounded, AppColors.indigo, 'Sign-in method', '${user.appMetadata['provider'] ?? 'email'}'),
                            ]),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(18)),
                            child: const Row(children: [
                              Icon(Icons.shield_rounded, color: AppColors.violet),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text('You are securely signed in with Supabase Authentication. Pull down to refresh your details.',
                                    style: TextStyle(color: AppColors.ink, fontSize: 13)),
                              ),
                            ]),
                          ),
                          const SizedBox(height: 18),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                              foregroundColor: AppColors.red,
                              side: const BorderSide(color: AppColors.red),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 20),
                        ]),
                      ),
                    ),
                  ),
                ),
              ]),
            );
          },
        ),
      );
}
