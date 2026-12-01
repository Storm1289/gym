import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.valueKey,
  });

  final String label;
  final int value;
  final IconData icon;
  final VoidCallback onTap;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: deskLime, size: 20),
              const Spacer(),
              Text(
                '$value',
                key: valueKey,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: const TextStyle(color: deskMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
