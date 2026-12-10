// Small date/time helpers (no extra packages needed).

const _days = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// e.g. "Wednesday, 2 December 2026"
String formatLongDate(DateTime d) =>
    '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

/// e.g. "Wed, 2 Dec"
String formatShortDate(DateTime d) =>
    '${_days[d.weekday - 1].substring(0, 3)}, ${d.day} '
    '${_months[d.month - 1].substring(0, 3)}';

/// e.g. "Wed"
String weekdayShort(DateTime d) => _days[d.weekday - 1].substring(0, 3);

/// e.g. 8 -> "08:00"
String hourLabel(int h) => '${h.toString().padLeft(2, '0')}:00';

String timeRange(int start, int end) => '${hourLabel(start)} – ${hourLabel(end)}';

/// "Today", "Tomorrow" or the short date.
String relativeDay(DateTime d) {
  final today = dateOnly(DateTime.now());
  final diff = dateOnly(d).difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  return formatShortDate(d);
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 11) return 'Good morning';
  if (h < 15) return 'Good afternoon';
  if (h < 19) return 'Good evening';
  return 'Good night';
}
