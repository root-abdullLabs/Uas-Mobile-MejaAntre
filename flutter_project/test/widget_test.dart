import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meja_antre_app/main.dart';

void main() {
  group('CafeController State Management', () {
    test('initial dataset and computed metrics are consistent', () {
      final controller = CafeController();
      addTearDown(controller.dispose);

      final m = controller.metrics;
      expect(m.totalTables, 12);
      expect(m.availableCount, 3);
      expect(m.occupiedCount, 5);
      expect(m.reservedCount, 2);
      expect(m.cleaningCount, 2);
      expect(m.waitingGroups, 5);
      expect(controller.history.length, 4);
      expect(controller.canUndo, isFalse);
      expect(controller.canRedo, isFalse);

      final pcts = computeStatusPercentages(m);
      final sum = pcts.values.fold<int>(0, (a, b) => a + b);
      expect(sum, 100);
      expect(pcts[TableStatus.occupied], 42);
    });

    test('autoAssignNextGuest prioritizes VIP and supports undo/redo', () {
      final controller = CafeController();
      addTearDown(controller.dispose);

      final result = controller.autoAssignNextGuest();
      expect(result, isNotNull);
      expect(result!.guest.name, 'Raka Pratama');
      expect(result.table.label, 'A3');
      expect(controller.queue.length, 4);
      expect(controller.metrics.occupiedCount, 6);
      expect(controller.canUndo, isTrue);

      expect(controller.undo(), isTrue);
      expect(controller.queue.length, 5);
      expect(controller.metrics.occupiedCount, 5);
      expect(controller.canRedo, isTrue);

      expect(controller.redo(), isTrue);
      expect(controller.queue.length, 4);
      expect(controller.metrics.occupiedCount, 6);
    });

    test('finishDining creates history record and moves table to cleaning', () {
      final controller = CafeController();
      addTearDown(controller.dispose);

      final initialHistory = controller.history.length;
      final visit = controller.finishDining('A1');
      expect(visit, isNotNull);
      expect(visit!.tableLabel, 'A1');
      expect(controller.history.length, initialHistory + 1);

      final a1 = controller.tables.firstWhere((t) => t.id == 'A1');
      expect(a1.status, TableStatus.cleaning);

      expect(controller.markTableClean('A1'), isTrue);
      final a1Clean = controller.tables.firstWhere((t) => t.id == 'A1');
      expect(a1Clean.status, TableStatus.available);
    });

    test('addQueueGuest, search filter, priority toggle, and clock simulation', () {
      final controller = CafeController();
      addTearDown(controller.dispose);

      final added = controller.addQueueGuest(
        name: 'Citra Dewi',
        partySize: 2,
        preferredZone: TableZone.indoor,
        priority: QueuePriority.regular,
        note: 'Minta colokan',
      );
      expect(added.ticketNumber, 'Q-06');

      controller.setQueueSearch('citra');
      expect(controller.filteredQueue.length, 1);
      controller.setQueueSearch('');

      controller.toggleGuestPriority(added.id);
      final updated = controller.queue.firstWhere((g) => g.id == added.id);
      expect(updated.priority, QueuePriority.vip);

      final before = controller.simMinutes;
      controller.advanceSimulationMinutes(10);
      expect(controller.simMinutes, before + 10);
    });
  });

  testWidgets('MejaAntreApp renders cleanly on 375x812 mobile', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MejaAntreApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('MejaAntre'), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Denah')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Antrean')), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Statistik')), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Antrean')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Raka Pratama'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Statistik')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Distribusi Status Meja'), findsOneWidget);
    expect(find.text('Arus Kunjungan per Jam'), findsOneWidget);

    await tester.tap(find.byTooltip('Ganti ke Tema Gelap'));
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('MejaAntreApp renders 3-pane console cleanly on 1440x900 desktop', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const MejaAntreApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('RUANG KERJA'), findsOneWidget);
    expect(find.text('Antrean Langsung'), findsOneWidget);
    expect(find.text('Denah Meja'), findsOneWidget);

    // Selecting table A2 switches right panel into Table Inspector
    await tester.tap(find.text('A2'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Inspektor Meja A2'), findsOneWidget);
  });
}
