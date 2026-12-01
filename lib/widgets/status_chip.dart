import 'package:material_ui/material_ui.dart';

import '../domain/membership_rules.dart';
import '../theme.dart';

Color coverageColor(MembershipStatus status) {
  return switch (status) {
    MembershipStatus.active => deskMuted,
    MembershipStatus.expiring => const Color(0xFFFFC14D),
    MembershipStatus.expired => const Color(0xFFFF8D8D),
  };
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final MembershipStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (status) {
      MembershipStatus.active => ('Active', const Color(0xFF24330A), deskLime),
      MembershipStatus.expiring => (
        'Expiring',
        const Color(0xFF3A2C10),
        const Color(0xFFFFC14D),
      ),
      MembershipStatus.expired => (
        'Expired',
        const Color(0xFF3A1717),
        const Color(0xFFFF8D8D),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
