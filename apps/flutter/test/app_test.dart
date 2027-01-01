import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core.dart';
import 'package:pocket/main.dart';
import 'package:pocket/store.dart';

class MemoryStorage implements Storage {
  List<Entry>? saved;

  @override
  Future<List<Entry>?> load() async => saved;

  @override
  Future<void> save(List<Entry> entries) async => saved = entries;
}

void main() {
  late MemoryStorage storage;
  late Store store;

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    storage = MemoryStorage();
    store = Store(storage, now: () => DateTime(2027, 1, 1, 23, 30));
    await store.load();
    await tester.pumpWidget(PocketApp(store));
    await tester.pumpAndSettle();
  }

  testWidgets('add an expense', (tester) async {
    await launch(tester);
    expect(find.text(r'$2,063.32'), findsOneWidget);

    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save')); // Disabled at $0.00.
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsOneWidget);

    for (final key in ['1', '2', '5']) {
      await tester.tap(find.text(key));
    }
    await tester.pump();
    expect(find.text(r'$1.25'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Save'), findsNothing);
    expect(find.text('New expense'), findsOneWidget);
    expect(find.text(r'$2,064.57'), findsOneWidget);
    expect(storage.saved!.length, smallSeed + 1);
  });

  testWidgets('a short swipe springs back, a long one deletes', (tester) async {
    await launch(tester);
    final first = storage.saved!.first;
    final row = find.text(money(first.cents)).first;

    await tester.drag(row, const Offset(-80, 0));
    await tester.pumpAndSettle();
    expect(storage.saved!.length, smallSeed);

    await tester.drag(row, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(storage.saved!.length, smallSeed - 1);
    expect(storage.saved!.any((e) => e.id == first.id), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long press on the title reseeds with 10,000 and back', (tester) async {
    await launch(tester);
    await tester.longPress(find.text('Pocket'));
    await tester.pumpAndSettle();
    expect(storage.saved!.length, stressSeed);
    await tester.longPress(find.text('Pocket'));
    await tester.pumpAndSettle();
    expect(storage.saved!.length, smallSeed);
  });

  testWidgets('system back closes the sheet', (tester) async {
    await launch(tester);
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
  });

  test('the file is written atomically and read back', () async {
    final dir = await Directory.systemTemp.createTemp('pocket');
    addTearDown(() => dir.delete(recursive: true));
    final files = FileStorage(Future.value(dir.path));
    expect(await files.load(), isNull);
    await files.save(seed(5, DateTime.utc(2027)));
    expect((await files.load())!.length, 5);
    expect(dir.listSync().map((f) => f.path.split('/').last), ['pocket.json']);
  });
}
