import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../brand.dart';
import '../state/gym_controller.dart';
import '../theme.dart';
import 'check_ins_screen.dart';
import 'dashboard_screen.dart';
import 'member_form_screen.dart';
import 'members_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<GymController>();
    if (desk.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (desk.error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(desk.error!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    desk.load();
                  },
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Brand.appName,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 2),
            Text(
              Brand.gymName,
              style: TextStyle(
                fontSize: 13,
                color: deskMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: switch (desk.tabIndex) {
        0 => const DashboardScreen(),
        1 => const MembersScreen(),
        _ => const CheckInsScreen(),
      },
      floatingActionButton: desk.tabIndex == 1
          ? FloatingActionButton.extended(
              key: const Key('add-member'),
              onPressed: () => openMemberForm(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add member'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: desk.tabIndex,
        onDestinationSelected: desk.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Desk',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Members',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Check-ins',
          ),
        ],
      ),
    );
  }
}
