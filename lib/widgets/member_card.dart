import 'package:material_ui/material_ui.dart';

import '../domain/membership_rules.dart';
import '../theme.dart';
import 'member_avatar.dart';
import 'status_chip.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.name,
    required this.planLabel,
    required this.coverage,
    required this.status,
    required this.onTap,
  });

  final String name;
  final String planLabel;
  final String coverage;
  final MembershipStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              MemberAvatar(name: name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(status: status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      planLabel,
                      style: const TextStyle(color: deskMuted, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coverage,
                      style: TextStyle(
                        color: coverageColor(status),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
