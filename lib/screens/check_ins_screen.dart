import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../domain/membership_rules.dart';
import '../format.dart';
import '../state/gym_controller.dart';
import '../theme.dart';
import '../widgets/empty_hint.dart';
import 'member_detail_screen.dart';

class CheckInsScreen extends StatelessWidget {
  const CheckInsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    if (desk.checkIns.isEmpty) {
      return const EmptyHint(
        title: 'No check-ins yet',
        detail: 'A check-in from a member page shows up here.',
      );
    }

    final tiles = <Widget>[];
    DateTime? currentDay;
    for (final visit in desk.checkIns) {
      final day = MembershipRules.dateOnly(visit.at);
      if (currentDay != day) {
        currentDay = day;
        tiles.add(
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              dayHeading(day, desk.today),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        );
      }
      final member = desk.memberById(visit.memberId);
      tiles.add(
        Card(
          child: ListTile(
            onTap: member == null ? null : () => openMember(context, member.id),
            title: Text(
              member?.name ?? 'Removed member',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              member == null
                  ? formatTime(visit.at)
                  : '${desk.planById(member.planId)?.name ?? 'Plan'} · ${formatTime(visit.at)}',
              style: const TextStyle(color: deskMuted),
            ),
          ),
        ),
      );
      tiles.add(const SizedBox(height: 8));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: tiles,
    );
  }
}
