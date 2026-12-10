import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../screens/account_page.dart';
import '../screens/booking_form_page.dart';
import '../screens/my_bookings_page.dart';
import '../screens/onboard_page.dart';
import '../screens/rooms_page.dart';

/// Logs out and returns to the onboarding screen.
Future<void> logoutAndExit(BuildContext context) async {
  await appState.logout();
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const OnboardPage()),
    (route) => false,
  );
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.pop(context); // close drawer
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.currentUser;
    return Drawer(
      backgroundColor: backgorund,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: maroon),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: eggShell,
                  child: Text(
                    (user?.name.isNotEmpty ?? false)
                        ? user!.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: maroon,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  user?.name ?? '',
                  style: const TextStyle(
                    color: white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: const TextStyle(color: white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: maroon),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle, color: maroon),
            title: const Text('Book a room'),
            onTap: () => _open(context, const BookingFormPage()),
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room, color: maroon),
            title: const Text('All rooms'),
            onTap: () => _open(context, const RoomsPage()),
          ),
          ListTile(
            leading: const Icon(Icons.event_note, color: maroon),
            title: const Text('My bookings'),
            onTap: () => _open(context, const MyBookingsPage()),
          ),
          ListTile(
            leading: const Icon(Icons.person, color: maroon),
            title: const Text('My account'),
            onTap: () => _open(context, const AccountPage()),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: maroon),
            title: const Text('Log out'),
            onTap: () => logoutAndExit(context),
          ),
        ],
      ),
    );
  }
}
