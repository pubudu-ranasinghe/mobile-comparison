/// Data, formatting and seeding. No Flutter imports, so it tests as plain Dart.
library;

import 'dart:convert';

class Entry {
  const Entry(this.id, this.cents, this.cat, this.note, this.date, this.minute);

  final int id;
  final int cents;
  final int cat;
  final String note;

  /// The local calendar date, held as UTC midnight so day arithmetic ignores DST.
  final DateTime date;

  /// Minutes after midnight.
  final int minute;
}

class Category {
  const Category(this.name, this.color, this.notes);

  final String name;
  final int color;
  final List<String> notes;
}

const categories = [
  Category('Food', 0xFFE8833A, ['Lunch', 'Groceries', 'Coffee']),
  Category('Transport', 0xFF3B82C4, ['Train ticket', 'Fuel', 'Taxi']),
  Category('Shopping', 0xFFB45BC9, ['Clothes', 'Books', 'Gift']),
  Category('Home', 0xFF2F9E6E, ['Supplies', 'Electricity', 'Internet']),
  Category('Fun', 0xFFD9507A, ['Cinema', 'Concert', 'Games']),
  Category('Health', 0xFF1F9EA8, ['Pharmacy', 'Gym', 'Dentist']),
];

DateTime dateOf(DateTime local) => DateTime.utc(local.year, local.month, local.day);

DateTime addDays(DateTime date, int days) => DateTime.utc(date.year, date.month, date.day + days);

int newestFirst(Entry a, Entry b) {
  var order = b.date.compareTo(a.date);
  if (order == 0) order = b.minute - a.minute;
  if (order == 0) order = b.id - a.id;
  return order;
}

// ---- Formatting

String _two(int n) => n < 10 ? '0$n' : '$n';

/// "$1,234.56" whatever the locale.
String money(int cents) {
  final whole = '${cents ~/ 100}';
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  return '\$$grouped.${_two(cents % 100)}';
}

String clock(int minute) => '${_two(minute ~/ 60)}:${_two(minute % 60)}';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String weekdayInitial(DateTime date) => _weekdays[date.weekday - 1][0];

String dayTitle(DateTime date, DateTime today) {
  if (date == today) return 'Today';
  if (date == addDays(today, -1)) return 'Yesterday';
  return '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';
}

const maxCents = 9999999;

/// Keypad input: digits shift in as cents. Keys past the maximum are ignored.
int press(int cents, String key) {
  if (key == '⌫') return cents ~/ 10;
  var next = cents;
  for (var i = 0; i < key.length; i++) {
    next = next * 10 + int.parse(key[i]);
  }
  return next > maxCents ? cents : next;
}

// ---- Seed data

const smallSeed = 1000;
const stressSeed = 10000;

/// 32-bit xorshift, so every build generates the same data.
class _XorShift {
  int _x = 2027;

  int next() {
    _x ^= (_x << 13) & 0xFFFFFFFF;
    _x ^= _x >> 17;
    _x ^= (_x << 5) & 0xFFFFFFFF;
    return _x;
  }

  int below(int n) => next() % n;
}

List<Entry> seed(int count, DateTime today) {
  final random = _XorShift();
  return List.generate(count, (i) {
    final cat = random.below(categories.length);
    final cents = 100 + random.below(4900);
    final note = categories[cat].notes[random.below(3)];
    return Entry(i + 1, cents, cat, note, addDays(today, -(i ~/ 12)), 1320 - (i % 12) * 75);
  })..sort(newestFirst);
}

// ---- What the screen shows

abstract class ListItem {
  const ListItem();

  /// Stable across changes, so rows keep their state when others come and go.
  Object get key;
}

class DayItem extends ListItem {
  const DayItem(this.date);

  final DateTime date;

  @override
  Object get key => date;
}

class RowItem extends ListItem {
  const RowItem(this.entry);

  final Entry entry;

  @override
  Object get key => entry.id;
}

class Summary {
  Summary(this.today, this.items, this.bars) : weekTotal = bars.fold(0, (a, b) => a + b);

  final DateTime today;
  final List<ListItem> items;

  /// Day totals in cents, oldest (6 days ago) first.
  final List<int> bars;
  final int weekTotal;
}

/// [entries] must already be sorted newest first.
Summary summarize(List<Entry> entries, DateTime today) {
  final bars = List.filled(7, 0);
  final items = <ListItem>[];
  DateTime? day;
  for (final entry in entries) {
    if (entry.date != day) {
      day = entry.date;
      items.add(DayItem(entry.date));
    }
    items.add(RowItem(entry));
    final age = today.difference(entry.date).inDays;
    if (age >= 0 && age < 7) bars[6 - age] += entry.cents;
  }
  return Summary(today, items, bars);
}

// ---- The file

String _isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';

String encode(List<Entry> entries) => jsonEncode({
  'version': 1,
  'entries': [
    for (final e in entries)
      {'id': e.id, 'cents': e.cents, 'cat': e.cat, 'note': e.note, 'date': _isoDate(e.date), 'minute': e.minute},
  ],
});

/// Throws on anything unreadable; the caller reseeds.
List<Entry> decode(String text) {
  final root = jsonDecode(text) as Map<String, dynamic>;
  return [
    for (final o in (root['entries'] as List).cast<Map<String, dynamic>>())
      Entry(
        o['id'] as int,
        o['cents'] as int,
        RangeError.checkValidIndex(o['cat'] as int, categories),
        o['note'] as String,
        DateTime.parse('${o['date']}T00:00:00Z'),
        o['minute'] as int,
      ),
  ]..sort(newestFirst);
}
