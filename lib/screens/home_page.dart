import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../utils/format.dart';
import '../widgets/app_drawer.dart';
import '../widgets/common.dart';
import 'account_page.dart';
import 'booking_form_page.dart';
import 'my_bookings_page.dart';
import 'room_detail_page.dart';
import 'rooms_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _go(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgorund,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: const Text('Room Booking'),
        actions: [
          IconButton(
            tooltip: 'My account',
            onPressed: () => _go(context, const AccountPage()),
            icon: const Icon(Icons.person),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: maroon,
        foregroundColor: white,
        onPressed: () => _go(context, const BookingFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Book a room'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final user = appState.currentUser;
          final firstName = (user?.name ?? 'user').split(' ').first;
          final upcoming = appState.myUpcoming;

          return PageBody(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
            children: [
              Text('Halo, $firstName!', style: h1),
              const SizedBox(height: 4),
              Text(
                '${greeting()} · ${formatLongDate(DateTime.now())}',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _StatTile(
                    icon: Icons.event_available,
                    value: '${upcoming.length}',
                    label: 'Upcoming\nbookings',
                    onTap: () => _go(context, const MyBookingsPage()),
                  ),
                  const SizedBox(width: 12),
                  _StatTile(
                    icon: Icons.meeting_room,
                    value: '${appState.roomsFreeNow}',
                    label: 'Rooms free\nright now',
                    onTap: () => _go(context, const RoomsPage()),
                  ),
                  const SizedBox(width: 12),
                  _StatTile(
                    icon: Icons.apartment,
                    value: '${appState.rooms.length}',
                    label: 'Rooms\nin total',
                    onTap: () => _go(context, const RoomsPage()),
                  ),
                ],
              ),
              SectionTitle(
                'Your upcoming bookings',
                action: upcoming.isEmpty ? null : 'See all',
                onAction: () => _go(context, const MyBookingsPage()),
              ),
              if (upcoming.isEmpty)
                _EmptyCard(
                  text: 'You have no upcoming bookings yet.',
                  button: 'Book a room now',
                  onPressed: () => _go(context, const BookingFormPage()),
                )
              else
                ...upcoming
                    .take(3)
                    .map(
                      (b) => BookingCard(
                        booking: b,
                        onCancel: () => confirmCancel(context, b),
                      ),
                    ),
              SectionTitle(
                'Rooms',
                action: 'See all',
                onAction: () => _go(context, const RoomsPage()),
              ),
              ...appState.rooms
                  .take(4)
                  .map(
                    (r) => RoomCard(
                      room: r,
                      onTap: () => _go(context, RoomDetailPage(room: r)),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: white,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: orange),
                const SizedBox(height: 8),
                Text(value, style: h2.copyWith(fontSize: 28)),
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({
    required this.text,
    required this.button,
    required this.onPressed,
  });

  final String text;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: eggShell.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_busy, color: maroon, size: 40),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onPressed,
            child: Text(button, style: const TextStyle(color: maroon)),
          ),
        ],
      ),
    );
  }
}
