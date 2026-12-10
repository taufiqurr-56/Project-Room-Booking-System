import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'my_bookings_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key, this.room, this.date, this.startHour});

  final Room? room;
  final DateTime? date;
  final int? startHour;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  late String _roomId;
  late DateTime _date;
  late int _start;
  late int _end;
  final _purposeCtrl = TextEditingController();
  final _attendeesCtrl = TextEditingController(text: '1');
  String? _error;

  @override
  void initState() {
    super.initState();
    _roomId = widget.room?.id ?? appState.rooms.first.id;
    _date = dateOnly(widget.date ?? DateTime.now());

    final now = DateTime.now();
    int start = widget.startHour ?? AppState.openHour;
    if (widget.startHour == null && isSameDate(_date, now)) {
      // suggest the next full hour today
      start = now.hour + 1;
    }
    if (start < AppState.openHour) start = AppState.openHour;
    if (start >= AppState.closeHour) {
      // too late today -> suggest tomorrow morning
      if (widget.date == null) _date = _date.add(const Duration(days: 1));
      start = widget.startHour == null
          ? AppState.openHour
          : AppState.closeHour - 1;
    }
    _start = start;
    _end = _start + 1;
  }

  @override
  void dispose() {
    _purposeCtrl.dispose();
    _attendeesCtrl.dispose();
    super.dispose();
  }

  Room get _room => appState.roomById(_roomId);

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(today) ? today : _date,
      firstDate: today,
      lastDate: today.add(const Duration(days: AppState.maxDaysAhead)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: maroon),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    final attendees = int.tryParse(_attendeesCtrl.text.trim()) ?? 0;
    final error = await appState.book(
      roomId: _roomId,
      date: _date,
      startHour: _start,
      endHour: _end,
      purpose: _purposeCtrl.text,
      attendees: attendees,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 48),
        title: const Text('Booking confirmed!'),
        content: Text(
          '${_room.name}\n${formatLongDate(_date)}\n${timeRange(_start, _end)}',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // dialog
              Navigator.pop(context); // form
            },
            child: const Text('Done', style: TextStyle(color: maroon)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MyBookingsPage()),
              );
            },
            child: const Text('See my bookings', style: TextStyle(color: maroon)),
          ),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required String label,
    required IconData icon,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: lightorange,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: white,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startHours = [
      for (int h = AppState.openHour; h < AppState.closeHour; h++) h,
    ];
    final endHours = [
      for (int h = _start + 1; h <= AppState.closeHour; h++) h,
    ];

    return Scaffold(
      backgroundColor: backgorund,
      appBar: AppBar(
        backgroundColor: maroon,
        foregroundColor: white,
        title: const Text('Book a room'),
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final dayBookings = appState.bookingsFor(_roomId, _date);
          final conflict = appState.conflictFor(_roomId, _date, _start, _end);

          return PageBody(
            children: [
              _dropdown<String>(
                label: 'Room',
                icon: Icons.meeting_room,
                value: _roomId,
                items: appState.rooms
                    .map(
                      (r) => DropdownMenuItem(
                        value: r.id,
                        child: Text(
                          '${r.name}  (${r.capacity} seats)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _roomId = v);
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date',
                    prefixIcon: const Icon(Icons.calendar_today),
                    suffixIcon: const Icon(Icons.edit_calendar),
                    filled: true,
                    fillColor: lightorange,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(formatLongDate(_date)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _dropdown<int>(
                      label: 'Start',
                      icon: Icons.access_time,
                      value: _start,
                      items: startHours
                          .map(
                            (h) => DropdownMenuItem(
                              value: h,
                              child: Text(hourLabel(h)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _start = v;
                          if (_end <= _start) _end = _start + 1;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dropdown<int>(
                      label: 'End',
                      icon: Icons.access_time_filled,
                      value: _end,
                      items: endHours
                          .map(
                            (h) => DropdownMenuItem(
                              value: h,
                              child: Text(hourLabel(h)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _end = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _attendeesCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: fieldDecoration(
                  'Number of attendees',
                  Icons.people,
                  label: 'Attendees (max ${_room.capacity})',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _purposeCtrl,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: fieldDecoration(
                  'e.g. Class replacement, study group, org meeting',
                  Icons.notes,
                  label: 'Purpose',
                ),
              ),

              // ---- live availability check
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: conflict == null
                      ? const Color(0xFFE6F4EA)
                      : const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      conflict == null ? Icons.check_circle : Icons.cancel,
                      color: conflict == null
                          ? const Color(0xFF2E7D32)
                          : maroon,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        conflict == null
                            ? '${_room.name} is available '
                                  '${timeRange(_start, _end)}.'
                            : 'Not available: already booked '
                                  '${timeRange(conflict.startHour, conflict.endHour)}.',
                      ),
                    ),
                  ],
                ),
              ),
              if (dayBookings.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Already booked on this day:',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: dayBookings
                      .map(
                        (b) => Chip(
                          label: Text(timeRange(b.startHour, b.endHour)),
                          backgroundColor: const Color(0xFFF3D6D6),
                          side: BorderSide.none,
                        ),
                      )
                      .toList(),
                ),
              ],
              ErrorBox(_error),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Confirm booking',
                icon: Icons.check,
                onPressed: _submit,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
