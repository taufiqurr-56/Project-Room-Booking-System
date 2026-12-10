import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../widgets/common.dart';
import 'booking_form_page.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: backgorund,
        appBar: AppBar(
          backgroundColor: maroon,
          foregroundColor: white,
          title: const Text('My bookings'),
          bottom: const TabBar(
            labelColor: white,
            unselectedLabelColor: eggShell,
            indicatorColor: orange,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'History'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: maroon,
          foregroundColor: white,
          tooltip: 'Book a room',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookingFormPage()),
          ),
          child: const Icon(Icons.add),
        ),
        body: ListenableBuilder(
          listenable: appState,
          builder: (context, _) => TabBarView(
            children: [
              _list(
                context,
                appState.myUpcoming,
                'No upcoming bookings.\nTap + to book a room.',
                canCancel: true,
              ),
              _list(context, appState.myHistory, 'No past bookings yet.'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<Booking> items,
    String emptyText, {
    bool canCancel = false,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.event_note, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(emptyText, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return PageBody(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      children: items
          .map(
            (b) => BookingCard(
              booking: b,
              onCancel: canCancel ? () => confirmCancel(context, b) : null,
              onDelete: canCancel ? null : () => confirmDelete(context, b),
            ),
          )
          .toList(),
    );
  }
}
