import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../theme.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({super.key, required this.name, this.radius = 22});

  final String name;
  final double radius;

  static const _colors = [
    Color(0xFFD6FF4A),
    Color(0xFF8BE9FD),
    Color(0xFFFFC14D),
    Color(0xFFFF8D8D),
    Color(0xFFD0B3FF),
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        _colors[name.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
            _colors.length];
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      child: Text(
        initials(name),
        style: TextStyle(
          color: deskInk,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.68,
        ),
      ),
    );
  }
}
