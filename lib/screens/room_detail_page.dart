import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'booking_form_page.dart';

/// Shows room info and its hour-by-hour schedule for a chosen day.
class RoomDetailPage extends StatefulWidget {
  const RoomDetailPage({super.key, required this.room});

  final Room room;

  @override
  State<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends State<RoomDetailPage> {
  DateTime _day = dateOnly(DateTime.now());

  void _bookAt([int? hour]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFormPage(
          room: widget.room,
          date: _day,
          startHour: hour,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final today = dateOnly(DateTime.now());
    final days = List.generate(14, (i) => today.add(Duration(days: i)));

    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: Text(room.name),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: PrimaryButton(
            label: 'Book this room',
            icon: Icons.add,
            height: 54,
            onPressed: () => _bookAt(),
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final bookings = appState.bookingsFor(room.id, _day);
          final now = DateTime.now();

          return PageBody(
            children: [
              // ---- room info
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(room.name, style: h2.copyWith(fontSize: 24)),
                        ),
                        StatusBadge(free: appState.isFreeNow(room.id)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _info(Icons.apartment, '${room.building}, floor ${room.floor}'),
                    _info(Icons.people, 'Capacity: ${room.capacity} people'),
                    _info(
                      Icons.schedule,
                      'Open ${hourLabel(AppState.openHour)} – '
                      '${hourLabel(AppState.closeHour)}',
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: room.facilities
                          .map(
                            (f) => Chip(
                              label: Text(f),
                              backgroundColor: eggShell,
                              side: BorderSide.none,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),

              // ---- day selector
              const SectionTitle('Schedule'),
              SizedBox(
                height: 74,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: days.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final d = days[i];
                    final selected = isSameDate(d, _day);
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _day = d),
                      child: Container(
                        width: 58,
                        decoration: BoxDecoration(
                          color: selected ? maroon : white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? maroon : Colors.grey.shade300,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              weekdayShort(d),
                              style: TextStyle(
                                color: selected ? white : Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              '${d.day}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: selected ? white : black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatLongDate(_day),
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 8),

              // ---- hourly timeline
              for (int h = AppState.openHour; h < AppState.closeHour; h++)
                _slot(h, bookings, now),
            ],
          );
        },
      ),
    );
  }

  Widget _slot(int hour, List<Booking> bookings, DateTime now) {
    Booking? booking;
    for (final b in bookings) {
      if (hour >= b.startHour && hour < b.endHour) {
        booking = b;
        break;
      }
    }
    final isPast = isSameDate(_day, now) && hour < now.hour;
    final mine = booking != null &&
        booking.userId == appState.currentUser?.id;

    Color bg;
    String text;
    if (booking != null) {
      bg = mine ? lightorange : const Color(0xFFF3D6D6);
      text = mine ? 'Your booking: ${booking.purpose}' : 'Booked: ${booking.purpose}';
    } else if (isPast) {
      bg = Colors.grey.shade200;
      text = 'Passed';
    } else {
      bg = const Color(0xFFE6F4EA);
      text = 'Available — tap to book';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              hourLabel(hour),
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Material(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: (booking == null && !isPast) ? () => _bookAt(hour) : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(icon, size: 18, color: maroon),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
