import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../state/gym_controller.dart';
import '../theme.dart';
import '../widgets/stat_card.dart';
import 'member_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    final stats = desk.stats;
    final expiring = desk.expiringMembers;
    final visits = desk.todaysCheckIns;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          formatDay(desk.today),
          style: const TextStyle(color: deskMuted, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        const Text(
          'Front desk',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Coverage, expiries, and today’s check-ins.',
          style: TextStyle(color: deskMuted),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
          children: [
            StatCard(
              label: 'Members',
              value: stats.members,
              icon: Icons.groups_outlined,
              valueKey: const Key('stat-members'),
              onTap: () => desk.showMembers(MemberFilter.all),
            ),
            StatCard(
              label: 'Active',
              value: stats.active,
              icon: Icons.verified_outlined,
              valueKey: const Key('stat-active'),
              onTap: () => desk.showMembers(MemberFilter.active),
            ),
            StatCard(
              label: 'Expiring',
              value: stats.expiring,
              icon: Icons.schedule,
              valueKey: const Key('stat-expiring'),
              onTap: () => desk.showMembers(MemberFilter.expiring),
            ),
            StatCard(
              label: 'Expired',
              value: stats.expired,
              icon: Icons.event_busy_outlined,
              valueKey: const Key('stat-expired'),
              onTap: () => desk.showMembers(MemberFilter.expired),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const _SectionTitle('Expiring soon'),
        const SizedBox(height: 8),
        if (expiring.isEmpty)
          const Text(
            'Nobody expires in the next 7 days.',
            style: TextStyle(color: deskMuted),
          )
        else
          for (final member in expiring) ...[
            _PersonRow(
              title: member.name,
              detail: coverageLabel(desk.daysLeftOf(member)),
              onTap: () => openMember(context, member.id),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 14),
        Row(
          children: [
            const Expanded(child: _SectionTitle("Today's check-ins")),
            Text(
              '${visits.length}',
              style: const TextStyle(
                color: deskLime,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visits.isEmpty)
          const Text(
            'Nobody has checked in yet today.',
            style: TextStyle(color: deskMuted),
          )
        else
          for (final visit in visits.take(5))
            _PersonRow(
              title: desk.memberById(visit.memberId)?.name ?? 'Member',
              detail: formatTime(visit.at),
              onTap: () => openMember(context, visit.memberId),
            ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text(detail, style: const TextStyle(color: deskMuted)),
      ),
    );
  }
}
