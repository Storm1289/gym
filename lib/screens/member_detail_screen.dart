import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/records.dart';
import '../domain/membership_rules.dart';
import '../format.dart';
import '../state/gym_controller.dart';
import '../theme.dart';
import '../widgets/member_avatar.dart';
import '../widgets/status_chip.dart';
import 'member_form_screen.dart';

void openMember(BuildContext context, int memberId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MemberDetailScreen(memberId: memberId),
    ),
  );
}

class MemberDetailScreen extends StatelessWidget {
  const MemberDetailScreen({super.key, required this.memberId});

  final int memberId;

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    final member = desk.memberById(memberId);
    if (member == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Member')),
        body: const Center(child: Text('This member was removed.')),
      );
    }

    final plan = desk.planById(member.planId);
    final status = desk.statusOf(member);
    final history = desk.checkInsFor(member.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () => openMemberForm(context, memberId: member.id),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove',
            onPressed: () {
              _delete(context, desk, member);
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MemberAvatar(name: member.name, radius: 26),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatPhone(member.phone),
                              style: const TextStyle(color: deskMuted),
                            ),
                          ],
                        ),
                      ),
                      StatusChip(status: status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    coverageLabel(desk.daysLeftOf(member)),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Covered until ${formatDay(member.validUntil)}',
                    style: const TextStyle(color: deskMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  _InfoRow(
                    label: 'Plan',
                    value: plan == null
                        ? 'Unknown'
                        : '${plan.name} · ${formatMoney(plan.priceRupees)}',
                  ),
                  _InfoRow(
                    label: 'Length',
                    value: plan == null ? '—' : '${plan.durationDays} days',
                  ),
                  _InfoRow(label: 'Joined', value: formatDay(member.joinedOn)),
                ],
              ),
            ),
          ),
          if (member.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(member.note),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    _checkIn(context, desk, member);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Check in'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    _renew(context, desk, member);
                  },
                  icon: const Icon(Icons.autorenew),
                  label: const Text('Renew'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Check-ins',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            const Text('No check-ins yet.', style: TextStyle(color: deskMuted))
          else
            for (final item in history.take(12))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(formatDay(item.at)),
                trailing: Text(
                  formatTime(item.at),
                  style: const TextStyle(color: deskMuted),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _checkIn(
    BuildContext context,
    GymController desk,
    Member member,
  ) async {
    try {
      final result = await desk.checkIn(member);
      if (!context.mounted) return;
      switch (result) {
        case CheckInResult.ok:
          _message(context, '${member.name} checked in');
        case CheckInResult.alreadyToday:
          _message(context, 'Already checked in today');
        case CheckInResult.expired:
          await _offerRenewAfterLapse(context, desk, member);
      }
    } catch (_) {
      if (!context.mounted) return;
      _message(context, 'Could not check in.');
    }
  }

  Future<void> _offerRenewAfterLapse(
    BuildContext context,
    GymController desk,
    Member member,
  ) async {
    final renew = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Membership lapsed'),
        content: Text(
          "${member.name}'s membership lapsed on ${formatDay(member.validUntil)}. Renew it before check-in.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Renew'),
          ),
        ],
      ),
    );
    if (renew != true || !context.mounted) return;
    try {
      final until = await desk.renew(member);
      if (!context.mounted || until == null) return;
      _message(context, 'Covered until ${formatDay(until)}');
    } catch (_) {
      if (!context.mounted) return;
      _message(context, 'Could not renew the membership.');
    }
  }

  Future<void> _renew(
    BuildContext context,
    GymController desk,
    Member member,
  ) async {
    final plan = desk.planById(member.planId);
    if (plan == null) return;
    final nextUntil = MembershipRules.extendUntil(
      validUntil: member.validUntil,
      durationDays: plan.durationDays,
      today: desk.today,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Renew ${plan.name}?'),
        content: Text(
          'Coverage runs until ${formatDay(member.validUntil)}. After renewal it runs until ${formatDay(nextUntil)}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Renew'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      final until = await desk.renew(member);
      if (!context.mounted || until == null) return;
      _message(context, 'Covered until ${formatDay(until)}');
    } catch (_) {
      if (!context.mounted) return;
      _message(context, 'Could not renew the membership.');
    }
  }

  Future<void> _delete(
    BuildContext context,
    GymController desk,
    Member member,
  ) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove member?'),
        content: Text(
          '${member.name} and their check-in history will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Remove',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (remove != true || !context.mounted) return;
    await desk.deleteMember(member.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: const TextStyle(color: deskMuted)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
