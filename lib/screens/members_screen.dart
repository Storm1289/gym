import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../format.dart';
import '../state/gym_controller.dart';
import '../widgets/empty_hint.dart';
import '../widgets/member_card.dart';
import 'member_detail_screen.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController(text: context.read<GymController>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    final visible = desk.visibleMembers;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            key: const Key('member-search'),
            controller: _search,
            onChanged: desk.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search name or phone',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: desk.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: () {
                        _search.clear();
                        desk.setQuery('');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final filter in MemberFilter.values) ...[
                FilterChip(
                  label: Text('${filter.label} ${desk.countFor(filter)}'),
                  selected: desk.filter == filter,
                  showCheckmark: false,
                  onSelected: (_) => desk.setFilter(filter),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: visible.isEmpty
              ? EmptyHint(title: _emptyTitle(desk), detail: _emptyDetail(desk))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: visible.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final member = visible[index];
                    final plan = desk.planById(member.planId);
                    final planLabel = plan == null
                        ? formatPhone(member.phone)
                        : '${plan.name} · ${formatMoney(plan.priceRupees)}';
                    return MemberCard(
                      name: member.name,
                      planLabel: planLabel,
                      coverage: coverageLabel(desk.daysLeftOf(member)),
                      status: desk.statusOf(member),
                      onTap: () => openMember(context, member.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _emptyTitle(GymController desk) {
    if (desk.query.trim().isNotEmpty) return 'No matching members';
    if (desk.filter == MemberFilter.all) return 'No members yet';
    return 'No ${desk.filter.label.toLowerCase()} members';
  }

  String _emptyDetail(GymController desk) {
    if (desk.query.trim().isNotEmpty) {
      return 'Try another name, or clear the search.';
    }
    if (desk.filter == MemberFilter.all) {
      return 'Add the first member to start the desk.';
    }
    return 'Everyone is outside this status right now.';
  }
}
