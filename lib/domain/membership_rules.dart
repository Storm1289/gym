enum MembershipStatus { active, expiring, expired }

/// Coverage dates for a gym plan.
///
/// A plan of [durationDays] includes the start date. A 30-day plan that
/// starts on 1 June is covered through 30 June.
abstract final class MembershipRules {
  static const expiringWindowDays = 7;

  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime addDays(DateTime day, int days) {
    final date = dateOnly(day);
    return DateTime(date.year, date.month, date.day + days);
  }

  static DateTime endDate(DateTime start, int durationDays) {
    return addDays(start, durationDays - 1);
  }

  /// Calendar-day gap, using UTC so a daylight-saving shift cannot change it.
  static int daysBetween(DateTime from, DateTime to) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    return DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
  }

  static int daysLeft(DateTime validUntil, DateTime today) {
    return daysBetween(today, validUntil);
  }

  static MembershipStatus statusOf(DateTime validUntil, DateTime today) {
    final remaining = daysLeft(validUntil, today);
    if (remaining < 0) return MembershipStatus.expired;
    if (remaining <= expiringWindowDays) return MembershipStatus.expiring;
    return MembershipStatus.active;
  }

  /// Next coverage end. Expired plans restart today. Live plans continue
  /// the day after the current end, so paid days are not dropped.
  static DateTime extendUntil({
    required DateTime validUntil,
    required int durationDays,
    required DateTime today,
  }) {
    final end = dateOnly(validUntil);
    final day = dateOnly(today);
    final periodStart = day.isAfter(end) ? day : addDays(end, 1);
    return endDate(periodStart, durationDays);
  }
}
