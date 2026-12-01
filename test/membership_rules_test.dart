import 'package:flutter_test/flutter_test.dart';
import 'package:gym_desk/domain/membership_rules.dart';

void main() {
  final today = DateTime(2026, 6, 15, 18, 30);

  test('a plan includes the start date', () {
    expect(
      MembershipRules.endDate(DateTime(2026, 6, 1), 30),
      DateTime(2026, 6, 30),
    );
    expect(
      MembershipRules.endDate(DateTime(2026, 1, 10, 22), 1),
      DateTime(2026, 1, 10),
    );
  });

  test('status uses the calendar day, not the clock time', () {
    expect(
      MembershipRules.statusOf(DateTime(2026, 6, 15, 1), today),
      MembershipStatus.expiring,
    );
    expect(
      MembershipRules.statusOf(DateTime(2026, 6, 22), today),
      MembershipStatus.expiring,
    );
    expect(
      MembershipRules.statusOf(DateTime(2026, 6, 23), today),
      MembershipStatus.active,
    );
    expect(
      MembershipRules.statusOf(DateTime(2026, 6, 14), today),
      MembershipStatus.expired,
    );
    expect(MembershipRules.daysLeft(DateTime(2026, 6, 14), today), -1);
  });

  test('renewal keeps paid days and restarts a lapsed plan today', () {
    expect(
      MembershipRules.extendUntil(
        validUntil: DateTime(2026, 6, 20),
        durationDays: 30,
        today: today,
      ),
      DateTime(2026, 7, 20),
    );
    expect(
      MembershipRules.extendUntil(
        validUntil: DateTime(2026, 6, 14),
        durationDays: 30,
        today: today,
      ),
      DateTime(2026, 7, 14),
    );
  });
}
