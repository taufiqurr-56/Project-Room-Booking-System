import 'package:flutter/material.dart';

import '../app_state.dart';
import '../constants.dart';
import '../models.dart';
import '../utils/format.dart';

/// Orange filled text field style used across the app.
InputDecoration fieldDecoration(
  String hint,
  IconData icon, {
  Widget? suffix,
  String? label,
}) {
  return InputDecoration(
    contentPadding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
    fillColor: lightorange,
    filled: true,
    hintText: hint,
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    prefixIcon: Icon(icon),
    suffixIcon: suffix,
  );
}

/// Centers content and limits its width so it looks good on web/desktop too.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(24),
    this.maxWidth = 720,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ListView(padding: padding, children: children),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = maroon,
    this.textColor = white,
    this.height = 60,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final double height;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: textColor),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: h2.copyWith(color: textColor, fontSize: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Red error box shown under forms.
class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final msg = message;
    if (msg == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: maroon.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: maroon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg, style: const TextStyle(color: maroon)),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: h2.copyWith(fontSize: 20)),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(action!, style: const TextStyle(color: maroon)),
            ),
        ],
      ),
    );
  }
}

/// Green "Available now" / grey "In use" badge.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.free});

  final bool free;

  @override
  Widget build(BuildContext context) {
    final color = free ? const Color(0xFF2E7D32) : const Color(0xFF757575);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        free ? 'Available now' : 'Not available now',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RoomCard extends StatelessWidget {
  const RoomCard({super.key, required this.room, required this.onTap});

  final Room room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: eggShell,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.meeting_room, color: maroon, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${room.building} · Floor ${room.floor} · '
                      '${room.capacity} seats',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(free: appState.isFreeNow(room.id)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: maroon),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    this.onCancel,
    this.onDelete,
  });

  final Booking booking;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete; // hapus dari history

  @override
  Widget build(BuildContext context) {
    final room = appState.roomById(booking.roomId);
    String status;
    Color statusColor;
    if (booking.cancelled) {
      status = 'Cancelled';
      statusColor = Colors.grey;
    } else if (booking.isOngoing) {
      status = 'Ongoing';
      statusColor = const Color(0xFF2E7D32);
    } else if (booking.isPast) {
      status = 'Finished';
      statusColor = Colors.blueGrey;
    } else {
      status = 'Confirmed';
      statusColor = orange;
    }

    return Card(
      color: white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    room.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _line(Icons.calendar_today, formatLongDate(booking.date)),
            _line(
              Icons.access_time,
              timeRange(booking.startHour, booking.endHour),
            ),
            _line(Icons.notes, booking.purpose),
            _line(Icons.people, '${booking.attendees} people'),
            if (onCancel != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: maroon,
                    side: const BorderSide(color: maroon),
                  ),
                  onPressed: onCancel,
                  icon: const Icon(Icons.close),
                  label: const Text('Cancel booking'),
                ),
              ),
            ],
            if (onDelete != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: maroon),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// Asks the user to confirm, then cancels the booking.
Future<void> confirmCancel(BuildContext context, Booking booking) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Cancel booking?'),
      content: Text(
        'Cancel ${appState.roomById(booking.roomId).name} on '
        '${formatShortDate(booking.date)}, '
        '${timeRange(booking.startHour, booking.endHour)}?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep it'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Yes, cancel', style: TextStyle(color: maroon)),
        ),
      ],
    ),
  );
  if (ok == true) {
    final error = await appState.cancelBooking(booking.id!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Booking cancelled.')),
      );
    }
  }
}

/// Meminta konfirmasi, lalu menghapus booking dari history.
Future<void> confirmDelete(BuildContext context, Booking booking) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete from history?'),
      content: const Text('This booking will be removed permanently.'),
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
  if (ok == true) {
    final error = await appState.deleteBooking(booking.id!);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error ?? 'Booking deleted.')),
      );
    }
  }
}
