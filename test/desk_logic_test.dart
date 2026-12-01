import 'package:flutter_test/flutter_test.dart';
import 'package:gym_desk/data/gym_database.dart';
import 'package:gym_desk/data/records.dart';
import 'package:gym_desk/domain/membership_rules.dart';
import 'package:gym_desk/state/gym_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final today = DateTime(2026, 6, 15);

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late GymDatabase database;
  late GymController desk;

  setUp(() async {
    database = GymDatabase(filePath: inMemoryDatabasePath, now: () => today);
    desk = GymController(database, now: () => today);
    await desk.load();
  });

  tearDown(() async {
    await database.close();
  });

  test('seeded desk has active, expiring, and expired members', () {
    expect(desk.stats.members, 6);
    expect(desk.stats.active, 3);
    expect(desk.stats.expiring, 2);
    expect(desk.stats.expired, 1);
    expect(desk.stats.checkedInToday, 2);
    expect(desk.expiringMembers.map((member) => member.name), [
      'Meera Iyer',
      'Vikram Nair',
    ]);
  });

  test('renewal extends coverage and a note edit keeps it', () async {
    final meera = memberNamed(desk, 'Meera Iyer');
    final extended = await desk.renew(meera);
    expect(extended, DateTime(2026, 7, 20));
    expect(desk.memberById(meera.id)!.validUntil, DateTime(2026, 7, 20));

    final kept = desk.memberById(meera.id)!;
    final error = await desk.saveMember(
      id: kept.id,
      name: kept.name,
      phone: kept.phone,
      planId: kept.planId,
      joinedOn: kept.joinedOn,
      note: 'Updated note',
    );
    expect(error, isNull);
    expect(desk.memberById(kept.id)!.note, 'Updated note');
    expect(desk.memberById(kept.id)!.validUntil, DateTime(2026, 7, 20));
  });

  test(
    'changing the plan recalculates one period from the joined date',
    () async {
      final meera = memberNamed(desk, 'Meera Iyer');
      final error = await desk.saveMember(
        id: meera.id,
        name: meera.name,
        phone: meera.phone,
        planId: 3,
        joinedOn: meera.joinedOn,
        note: meera.note,
      );
      expect(error, isNull);
      expect(
        desk.memberById(meera.id)!.validUntil,
        MembershipRules.endDate(meera.joinedOn, 365),
      );
    },
  );

  test('check-in follows expiry and one visit per day', () async {
    final sara = memberNamed(desk, 'Sara Khan');
    expect(await desk.checkIn(sara), CheckInResult.alreadyToday);

    final rohan = memberNamed(desk, 'Rohan Das');
    expect(await desk.checkIn(rohan), CheckInResult.expired);
    final renewed = await desk.renew(rohan);
    expect(renewed, DateTime(2026, 9, 12));
    expect(await desk.checkIn(desk.memberById(rohan.id)!), CheckInResult.ok);

    final ananya = memberNamed(desk, 'Ananya Rao');
    expect(await desk.checkIn(ananya), CheckInResult.ok);
    expect(
      await desk.checkIn(desk.memberById(ananya.id)!),
      CheckInResult.alreadyToday,
    );
  });

  test('a member on their last covered day can still check in', () async {
    final error = await desk.saveMember(
      name: 'Last Day',
      phone: '9111111111',
      planId: 1,
      joinedOn: DateTime(2026, 5, 17),
      note: '',
    );
    expect(error, isNull);
    final member = memberNamed(desk, 'Last Day');
    expect(member.validUntil, today);
    expect(desk.statusOf(member), MembershipStatus.expiring);
    expect(await desk.checkIn(member), CheckInResult.ok);
  });

  test('duplicate phones are rejected and delete removes check-ins', () async {
    final meera = memberNamed(desk, 'Meera Iyer');
    final error = await desk.saveMember(
      name: 'Copy Cat',
      phone: meera.phone,
      planId: 1,
      joinedOn: today,
      note: '',
    );
    expect(error, contains('phone'));
    expect(desk.members.length, 6);

    final aarav = memberNamed(desk, 'Aarav Shah');
    expect(
      desk.checkIns.where((item) => item.memberId == aarav.id),
      isNotEmpty,
    );
    await desk.deleteMember(aarav.id);
    expect(desk.memberById(aarav.id), isNull);
    expect(desk.checkIns.where((item) => item.memberId == aarav.id), isEmpty);
    expect(desk.stats.members, 5);
  });
}

Member memberNamed(GymController desk, String name) {
  return desk.members.firstWhere((member) => member.name == name);
}
