import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../domain/membership_rules.dart';
import 'records.dart';

class GymDatabase {
  GymDatabase({this.filePath, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final String? filePath;
  final DateTime Function() _now;

  Database? _db;
  Future<Database>? _opening;

  Future<Database> open() async {
    if (_db != null) return _db!;
    if (_opening != null) return _opening!;
    final future = _open();
    _opening = future;
    try {
      _db = await future;
      return _db!;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final db = _db;
    _db = null;
    _opening = null;
    if (db != null) await db.close();
  }

  Future<List<Plan>> plans() async {
    final db = await open();
    final rows = await db.query('plans', orderBy: 'id');
    return rows.map(Plan.fromRow).toList();
  }

  Future<List<Member>> members() async {
    final db = await open();
    final rows = await db.query('members', orderBy: 'name COLLATE NOCASE');
    return rows.map(Member.fromRow).toList();
  }

  Future<List<CheckIn>> checkIns() async {
    final db = await open();
    final rows = await db.query(
      'check_ins',
      orderBy: 'checked_in_at DESC, id DESC',
    );
    return rows.map(CheckIn.fromRow).toList();
  }

  Future<void> insertMember({
    required String name,
    required String phone,
    required int planId,
    required DateTime joinedOn,
    required DateTime validUntil,
    required String note,
  }) async {
    final db = await open();
    await db.insert('members', {
      'name': name,
      'phone': phone,
      'plan_id': planId,
      'joined_on': isoDate(joinedOn),
      'valid_until': isoDate(validUntil),
      'note': note,
    });
  }

  Future<void> updateMember({
    required int id,
    required String name,
    required String phone,
    required int planId,
    required DateTime joinedOn,
    required DateTime validUntil,
    required String note,
  }) async {
    final db = await open();
    await db.update(
      'members',
      {
        'name': name,
        'phone': phone,
        'plan_id': planId,
        'joined_on': isoDate(joinedOn),
        'valid_until': isoDate(validUntil),
        'note': note,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateValidUntil(int id, DateTime validUntil) async {
    final db = await open();
    await db.update(
      'members',
      {'valid_until': isoDate(validUntil)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteMember(int id) async {
    final db = await open();
    await db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertCheckIn({
    required int memberId,
    required DateTime at,
  }) async {
    final db = await open();
    await db.insert('check_ins', {
      'member_id': memberId,
      'checked_in_at': isoDateTime(at),
    });
  }

  Future<Database> _open() async {
    final path = filePath ?? await _defaultPath();
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db);
      },
    );
  }

  Future<String> _defaultPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return p.join(directory.path, 'gym_desk.db');
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE plans (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        duration_days INTEGER NOT NULL,
        price INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        plan_id INTEGER NOT NULL,
        joined_on TEXT NOT NULL,
        valid_until TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        FOREIGN KEY (plan_id) REFERENCES plans (id)
      )
    ''');
    await db.execute('''
      CREATE TABLE check_ins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        member_id INTEGER NOT NULL,
        checked_in_at TEXT NOT NULL,
        FOREIGN KEY (member_id) REFERENCES members (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _seed(Database db) async {
    const plans = [
      (id: 1, name: 'Monthly', days: 30, price: 1500),
      (id: 2, name: 'Quarterly', days: 90, price: 4000),
      (id: 3, name: 'Yearly', days: 365, price: 12000),
    ];
    for (final plan in plans) {
      await db.insert('plans', {
        'id': plan.id,
        'name': plan.name,
        'duration_days': plan.days,
        'price': plan.price,
      });
    }

    final today = MembershipRules.dateOnly(_now());

    Future<int> member({
      required String name,
      required String phone,
      required int planId,
      required int joinedDaysAgo,
      String note = '',
    }) {
      final joined = MembershipRules.addDays(today, -joinedDaysAgo);
      final days = plans.firstWhere((plan) => plan.id == planId).days;
      return db.insert('members', {
        'name': name,
        'phone': phone,
        'plan_id': planId,
        'joined_on': isoDate(joined),
        'valid_until': isoDate(MembershipRules.endDate(joined, days)),
        'note': note,
      });
    }

    final aarav = await member(
      name: 'Aarav Shah',
      phone: '9845011122',
      planId: 3,
      joinedDaysAgo: 40,
      note: 'Morning sessions, locker 14',
    );
    final meera = await member(
      name: 'Meera Iyer',
      phone: '9900123456',
      planId: 1,
      joinedDaysAgo: 24,
    );
    await member(
      name: 'Rohan Das',
      phone: '9812345678',
      planId: 2,
      joinedDaysAgo: 110,
      note: 'Asked about a student discount',
    );
    final sara = await member(
      name: 'Sara Khan',
      phone: '9765432109',
      planId: 1,
      joinedDaysAgo: 0,
    );
    final vikram = await member(
      name: 'Vikram Nair',
      phone: '9654321098',
      planId: 2,
      joinedDaysAgo: 83,
    );
    final ananya = await member(
      name: 'Ananya Rao',
      phone: '9543210987',
      planId: 1,
      joinedDaysAgo: 12,
      note: 'Knee rehab, avoid jumping drills',
    );

    Future<void> visit(int memberId, int daysAgo, int hour, int minute) {
      final day = MembershipRules.addDays(today, -daysAgo);
      return db.insert('check_ins', {
        'member_id': memberId,
        'checked_in_at': isoDateTime(
          DateTime(day.year, day.month, day.day, hour, minute),
        ),
      });
    }

    await visit(sara, 0, 7, 5);
    await visit(aarav, 0, 6, 40);
    await visit(ananya, 1, 18, 12);
    await visit(meera, 1, 8, 5);
    await visit(vikram, 2, 17, 40);
    await visit(aarav, 3, 6, 55);
  }
}
