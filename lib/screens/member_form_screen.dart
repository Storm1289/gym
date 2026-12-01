import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/records.dart';
import '../domain/membership_rules.dart';
import '../format.dart';
import '../state/gym_controller.dart';
import '../theme.dart';

void openMemberForm(BuildContext context, {int? memberId}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MemberFormScreen(memberId: memberId),
    ),
  );
}

class MemberFormScreen extends StatefulWidget {
  const MemberFormScreen({super.key, this.memberId});

  final int? memberId;

  @override
  State<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends State<MemberFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _note;
  late DateTime _joinedOn;
  late int _planId;
  var _saving = false;
  Member? _existing;

  @override
  void initState() {
    super.initState();
    final desk = context.read<GymController>();
    final member = widget.memberId == null
        ? null
        : desk.memberById(widget.memberId!);
    _existing = member;
    _name = TextEditingController(text: member?.name ?? '');
    _phone = TextEditingController(
      text: member == null ? '' : formatPhone(member.phone),
    );
    _note = TextEditingController(text: member?.note ?? '');
    _joinedOn = member?.joinedOn ?? MembershipRules.dateOnly(desk.today);
    _planId = member?.planId ?? desk.plans.first.id;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _periodUntouched {
    final existing = _existing;
    if (existing == null) return false;
    return existing.planId == _planId &&
        MembershipRules.dateOnly(existing.joinedOn) ==
            MembershipRules.dateOnly(_joinedOn);
  }

  DateTime _previewUntil(GymController desk) {
    final existing = _existing;
    if (_periodUntouched && existing != null) return existing.validUntil;
    final plan = desk.planById(_planId);
    if (plan == null) return _joinedOn;
    return MembershipRules.endDate(_joinedOn, plan.durationDays);
  }

  Future<void> _pickDate() async {
    final desk = context.read<GymController>();
    final today = MembershipRules.dateOnly(desk.today);
    var initial = MembershipRules.dateOnly(_joinedOn);
    if (initial.isAfter(today)) initial = today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(today.year - 3, today.month, today.day),
      lastDate: today,
    );
    if (picked == null) return;
    setState(() => _joinedOn = MembershipRules.dateOnly(picked));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final desk = context.read<GymController>();
    final error = await desk.saveMember(
      id: widget.memberId,
      name: _name.text,
      phone: _phone.text,
      planId: _planId,
      joinedOn: _joinedOn,
      note: _note.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    final editing = widget.memberId != null;
    final until = _previewUntil(desk);

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Edit member' : 'New member')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('member-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) {
                if ((value?.trim().length ?? 0) < 2) {
                  return "Enter the member's name.";
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('member-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (value) {
                final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
                if (digits.length != 10) {
                  return 'Enter a 10-digit phone number.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _planId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Plan'),
              items: [
                for (final plan in desk.plans)
                  DropdownMenuItem(
                    value: plan.id,
                    child: Text(
                      '${plan.name} · ${formatMoney(plan.priceRupees)} · ${plan.durationDays} days',
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() => _planId = value);
                    },
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                onTap: _saving ? null : _pickDate,
                title: const Text('Joined on'),
                subtitle: Text(formatDay(_joinedOn)),
                trailing: const Icon(Icons.calendar_today, color: deskMuted),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('member-note'),
              controller: _note,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if ((value?.trim().length ?? 0) > 140) {
                  return 'Keep the note under 140 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Covered until ${formatDay(until)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              _periodUntouched
                  ? 'A renewal stays in place until you change the plan or the joined date.'
                  : 'Coverage is one plan length from the joined date.',
              style: const TextStyle(color: deskMuted),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton(
            key: const Key('save-member'),
            onPressed: _saving
                ? null
                : () {
                    _save();
                  },
            child: Text(_saving ? 'Saving…' : 'Save member'),
          ),
        ),
      ),
    );
  }
}
