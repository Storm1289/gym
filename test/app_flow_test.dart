import 'package:flutter_test/flutter_test.dart';
import 'package:gym_desk/app.dart';
import 'package:gym_desk/data/gym_database.dart';
import 'package:gym_desk/state/gym_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final today = DateTime(2026, 6, 15);

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('desk flow covers search, a lapsed member, and adding one', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final database = GymDatabase(
      filePath: inMemoryDatabasePath,
      now: () => today,
    );
    final desk = GymController(database, now: () => today);
    addTearDown(database.close);
    await tester.runAsync(desk.load);

    await tester.pumpWidget(
      ChangeNotifierProvider<GymController>.value(
        value: desk,
        child: const GymDeskApp(),
      ),
    );
    await frames(tester);

    expect(find.text('Northline Athletic'), findsOneWidget);
    expect(find.text('15 Jun 2026'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('stat-members'))).data,
      '6',
    );
    expect(find.text('Meera Iyer'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Members'),
      ),
    );
    await frames(tester);

    await tester.enterText(find.byKey(const Key('member-search')), 'Rohan');
    await frames(tester);
    expect(find.text('Rohan Das'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsNothing);

    await tester.tap(find.text('Rohan Das'));
    await frames(tester);
    expect(find.text('Expired'), findsOneWidget);

    await tester.tap(find.text('Check in'));
    await frames(tester);
    expect(find.textContaining('membership lapsed'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await frames(tester);

    await tester.tap(find.byTooltip('Back'));
    await frames(tester);
    await tester.tap(find.byTooltip('Clear'));
    await frames(tester);

    await tester.tap(find.byKey(const Key('add-member')));
    await frames(tester);
    await tester.enterText(find.byKey(const Key('member-name')), 'Neha Kapoor');
    await tester.enterText(find.byKey(const Key('member-phone')), '9000000001');
    await tester.tap(find.byKey(const Key('save-member')));
    await frames(tester);

    expect(find.text('Neha Kapoor'), findsWidgets);
    expect(desk.stats.members, 7);
  });
}

Future<void> frames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
