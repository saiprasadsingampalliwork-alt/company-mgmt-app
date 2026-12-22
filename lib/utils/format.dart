const monthNames = [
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

const monthShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String formatDayMonth(DateTime date) =>
    '${date.day} ${monthShort[date.month - 1]}';

String formatFullDate(DateTime date) =>
    '${date.day} ${monthShort[date.month - 1]} ${date.year}';

String formatMonthYear(DateTime date) =>
    '${monthShort[date.month - 1]} ${date.year}';

/// Indian real-estate shorthand: lakhs under a crore, crores from ₹1 Cr.
String formatRupees(int amount) {
  if (amount >= 10000000) {
    return '₹${(amount / 10000000).toStringAsFixed(1)} Cr';
  }
  return '₹${(amount / 100000).toStringAsFixed(1)} L';
}

String formatPriceRange(int min, int max) =>
    '${formatRupees(min)} – ${formatRupees(max)}';

int? parseRupees(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.isEmpty) return null;
  return int.tryParse(digits);
}

String formatSlash(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String formatSlashTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${formatSlash(date)}, $hour:$minute';
}

String formatPhone(String digits) {
  final clean = digits.replaceAll(RegExp(r'\D'), '');
  if (clean.length == 10) {
    return '+91 ${clean.substring(0, 5)} ${clean.substring(5)}';
  }
  if (clean.length == 12 && clean.startsWith('91')) {
    return formatPhone(clean.substring(2));
  }
  return digits.trim();
}

int phoneDigitCount(String value) => value.replaceAll(RegExp(r'\D'), '').length;

int inclusiveDays(DateTime start, DateTime end) =>
    dateOnly(end).difference(dateOnly(start)).inDays + 1;

bool overlapsMonth(DateTime start, DateTime end, DateTime month) {
  final from = DateTime(month.year, month.month);
  final to = DateTime(month.year, month.month + 1, 0);
  return !dateOnly(end).isBefore(from) && !dateOnly(start).isAfter(to);
}

bool matchesQuery(String query, List<String> fields) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  return fields.any((field) => field.toLowerCase().contains(needle));
}

String dueLabel(DateTime due) {
  final diff = dateOnly(due).difference(dateOnly(DateTime.now())).inDays;
  if (diff == 0) return 'Due today';
  if (diff == 1) return 'Due tomorrow';
  if (diff == -1) return 'Due yesterday';
  if (diff < 0) return 'Overdue · ${formatDayMonth(due)}';
  return 'Due ${formatDayMonth(due)}';
}

String followUpLabel(DateTime date) {
  final day = dateOnly(date);
  final today = dateOnly(DateTime.now());
  if (isSameDay(day, today)) return 'Follow-up today';
  if (day.isBefore(today)) return 'Follow-up overdue';
  return 'Follow-up ${formatDayMonth(date)}';
}

String autoRefreshLabel(int seconds) =>
    seconds <= 0 ? 'Off' : '$seconds seconds';

(DateTime?, DateTime?) quickRange(String quick, [DateTime? now]) {
  final today = dateOnly(now ?? DateTime.now());
  switch (quick) {
    case 'Today':
      return (today, today);
    case 'This Week':
      final start = today.subtract(Duration(days: today.weekday - 1));
      return (start, start.add(const Duration(days: 6)));
    case 'This Month':
      return (
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1, 0),
      );
    case 'Last Month':
      return (
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month, 0),
      );
    case 'Last 3 Months':
      return (DateTime(today.year, today.month - 3, today.day), today);
    default:
      return (null, null);
  }
}

bool withinRange(DateTime value, DateTime? from, DateTime? to) {
  final day = dateOnly(value);
  if (from != null && day.isBefore(dateOnly(from))) return false;
  if (to != null && day.isAfter(dateOnly(to))) return false;
  return true;
}

/// Insight amounts, printed the way the website's `Wc` helper does.
///
/// 1,000 becomes `₹1.0K`, 1 lakh `₹1.0L`, and 1 crore `₹1.0Cr`.
String formatInsightAmount(num amount) {
  final value = amount.toDouble();
  if (value >= 10000000) {
    return '₹${(value / 10000000).toStringAsFixed(1)}Cr';
  }
  if (value >= 100000) {
    return '₹${(value / 100000).toStringAsFixed(1)}L';
  }
  if (value >= 1000) {
    return '₹${(value / 1000).toStringAsFixed(1)}K';
  }
  return '₹${value.toStringAsFixed(0)}';
}

/// Drops a trailing `.0`, which is how the website prints rates and counts.
String formatInsightNumber(num value) {
  final asDouble = value.toDouble();
  if (asDouble == asDouble.roundToDouble() && asDouble.abs() < 1000000000000) {
    return asDouble.toInt().toString();
  }
  return asDouble.toString();
}
