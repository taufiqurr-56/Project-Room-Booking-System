import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../widgets/app_drawer.dart';
import '../widgets/common.dart';
import 'forgot_password_page.dart';
import 'my_bookings_page.dart';
import 'onboard_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final user = appState.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final idCtrl = TextEditingController(text: user.studentId);
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: idCtrl,
                decoration: const InputDecoration(
                  labelText: 'Student / Staff ID',
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(error!, style: const TextStyle(color: maroon)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final err = await appState.updateProfile(
                  name: nameCtrl.text,
                  studentId: idCtrl.text,
                );
                if (err != null) {
                  setDialogState(() => error = err);
                } else if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save', style: TextStyle(color: maroon)),
            ),
          ],
        ),
      ),
    );
  }

  /// Konfirmasi lalu hapus akun (booking milik user ikut terhapus).
  Future<void> _deleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'Your account and all of your bookings will be deleted permanently.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep it'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: maroon)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await appState.deleteAccount();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const OnboardPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: const Text('My account'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final user = appState.currentUser;
          if (user == null) {
            return const Center(child: Text('You are not logged in.'));
          }
          final total = appState.myBookings.where((b) => !b.cancelled).length;
          final upcoming = appState.myUpcoming.length;

          return PageBody(
            children: [
              const SizedBox(height: 10),
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: eggShell,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: h1.copyWith(fontSize: 40),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: h2.copyWith(fontSize: 24),
                textAlign: TextAlign.center,
              ),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              Card(
                color: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person, color: maroon),
                      title: const Text('Full name'),
                      subtitle: Text(user.name),
                    ),
                    ListTile(
                      leading: const Icon(Icons.badge, color: maroon),
                      title: const Text('Student / Staff ID'),
                      subtitle: Text(
                        user.studentId.isEmpty ? '-' : user.studentId,
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email, color: maroon),
                      title: const Text('Email'),
                      subtitle: Text(user.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.event_note, color: maroon),
                      title: const Text('Bookings'),
                      subtitle: Text('$upcoming upcoming · $total in total'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyBookingsPage(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit, color: maroon),
                      title: const Text('Edit profile'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editProfile(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.lock_reset, color: maroon),
                      title: const Text('Change password'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotPasswordPage(),
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: maroon),
                      title: const Text('Delete account'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _deleteAccount(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Log out',
                icon: Icons.logout,
                height: 54,
                onPressed: () => logoutAndExit(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
