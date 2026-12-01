class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.durationDays,
    required this.priceRupees,
  });

  final int id;
  final String name;
  final int durationDays;
  final int priceRupees;

  factory Plan.fromRow(Map<String, Object?> row) {
    return Plan(
      id: row['id'] as int,
      name: row['name'] as String,
      durationDays: row['duration_days'] as int,
      priceRupees: row['price'] as int,
    );
  }
}

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.planId,
    required this.joinedOn,
    required this.validUntil,
    required this.note,
  });

  final int id;
  final String name;
  final String phone;
  final int planId;
  final DateTime joinedOn;
  final DateTime validUntil;
  final String note;

  factory Member.fromRow(Map<String, Object?> row) {
    return Member(
      id: row['id'] as int,
      name: row['name'] as String,
      phone: row['phone'] as String,
      planId: row['plan_id'] as int,
      joinedOn: _parseDate(row['joined_on'] as String),
      validUntil: _parseDate(row['valid_until'] as String),
      note: row['note'] as String? ?? '',
    );
  }
}

class CheckIn {
  const CheckIn({required this.id, required this.memberId, required this.at});

  final int id;
  final int memberId;
  final DateTime at;

  factory CheckIn.fromRow(Map<String, Object?> row) {
    return CheckIn(
      id: row['id'] as int,
      memberId: row['member_id'] as int,
      at: DateTime.parse(row['checked_in_at'] as String),
    );
  }
}

DateTime _parseDate(String value) {
  final parts = value.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

String isoDate(DateTime value) {
  final date = DateTime(value.year, value.month, value.day);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String isoDateTime(DateTime value) {
  String two(int number) => number.toString().padLeft(2, '0');
  return '${isoDate(value)}T${two(value.hour)}:${two(value.minute)}:${two(value.second)}';
}
