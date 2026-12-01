import 'package:intl/intl.dart';

import 'domain/membership_rules.dart';

final _day = DateFormat('d MMM y');
final _time = DateFormat('h:mm a');

String formatDay(DateTime date) => _day.format(date);

String formatTime(DateTime date) => _time.format(date);

String formatMoney(int rupees) {
  final digits = rupees.abs().toString();
  final buffer = StringBuffer(rupees < 0 ? '-₹' : '₹');
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

String formatPhone(String digits) {
  if (digits.length != 10) return digits;
  return '${digits.substring(0, 5)} ${digits.substring(5)}';
}

String initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
      .toUpperCase();
}

String coverageLabel(int days) {
  if (days < 0) {
    final ago = -days;
    return ago == 1 ? 'Expired yesterday' : 'Expired $ago days ago';
  }
  if (days == 0) return 'Ends today';
  if (days == 1) return '1 day left';
  return '$days days left';
}

String dayHeading(DateTime day, DateTime today) {
  final date = MembershipRules.dateOnly(day);
  final current = MembershipRules.dateOnly(today);
  if (date == current) return 'Today';
  if (date == MembershipRules.addDays(current, -1)) return 'Yesterday';
  return formatDay(date);
}
