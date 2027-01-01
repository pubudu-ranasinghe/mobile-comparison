import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core.dart';

void main() {
  final today = DateTime.utc(2027, 1, 1);

  test('seed matches the spec check values', () {
    final entries = seed(smallSeed, today);
    final summary = summarize(entries, today);
    expect(entries.first.id, 1);
    expect(entries.first.cents, 1590);
    expect(entries.first.cat, 5);
    expect(summary.bars, [23385, 36022, 31904, 26429, 29774, 24459, 34359]);
    expect(money(summary.weekTotal), r'$2,063.32');
    expect(money(summary.bars.last), r'$343.59');
    expect(entries.fold(0, (sum, e) => sum + e.cents), 2512248);
    expect(seed(stressSeed, today).fold(0, (sum, e) => sum + e.cents), 25456973);
  });

  test('keypad shifts cents in and stops at the maximum', () {
    var cents = 0;
    for (final key in ['1', '2', '5']) {
      cents = press(cents, key);
    }
    expect(money(cents), r'$1.25');
    expect(press(cents, '⌫'), 12);
    expect(press(maxCents, '1'), maxCents);
    expect(press(100000, '00'), 100000 * 100 > maxCents ? 100000 : 10000000);
  });

  test('day titles', () {
    expect(dayTitle(today, today), 'Today');
    expect(dayTitle(DateTime.utc(2026, 12, 31), today), 'Yesterday');
    expect(dayTitle(DateTime.utc(2026, 12, 28), today), 'Mon 28 Dec');
    expect(clock(495), '08:15');
  });

  test('the file round trips', () {
    final entries = seed(20, today);
    expect(encode(decode(encode(entries))), encode(entries));
    expect(() => decode('{'), throwsFormatException);
  });
}
