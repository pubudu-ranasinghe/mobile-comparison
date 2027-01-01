import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart' hide Summary;

import 'core.dart';

/// Where entries live between launches.
abstract class Storage {
  Future<List<Entry>?> load();
  Future<void> save(List<Entry> entries);
}

/// `pocket.json`, read and written on a background isolate.
class FileStorage implements Storage {
  FileStorage(this.directory);

  final Future<String> directory;

  @override
  Future<List<Entry>?> load() async => _read('${await directory}/pocket.json');

  @override
  Future<void> save(List<Entry> entries) async => _write('${await directory}/pocket.json', entries);

  // Static so the closures sent to the isolate capture only their arguments.
  static Future<List<Entry>?> _read(String path) => Isolate.run(() {
    try {
      return decode(File(path).readAsStringSync());
    } catch (_) {
      return null; // Missing or unreadable.
    }
  });

  static Future<void> _write(String path, List<Entry> entries) => Isolate.run(() {
    final temp = File('$path.tmp')..writeAsStringSync(encode(entries), flush: true);
    temp.renameSync(path);
  });
}

class Store extends ChangeNotifier {
  Store(this._storage, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final Storage _storage;
  final DateTime Function() _now;

  List<Entry> _entries = const [];
  Future<void> _saves = Future.value();

  /// Null until the file has been read.
  Summary? summary;

  /// The entry just added, which fades in once.
  int? newId;

  Future<void> load() async {
    final saved = await _storage.load();
    _apply(saved ?? seed(smallSeed, dateOf(_now())), save: saved == null);
  }

  void add(int cents, int cat) {
    final now = _now();
    final id = _entries.fold(0, (max, e) => e.id > max ? e.id : max) + 1;
    final entry = Entry(id, cents, cat, 'New expense', dateOf(now), now.hour * 60 + now.minute);
    newId = id;
    _apply([..._entries, entry]..sort(newestFirst));
  }

  void delete(int id) => _apply([
    for (final e in _entries)
      if (e.id != id) e,
  ]);

  void toggleStress() {
    if (summary == null) return;
    _apply(seed(_entries.length > smallSeed * 2 ? smallSeed : stressSeed, dateOf(_now())));
  }

  /// Moves "Today" along if the date changed while the app was in the background.
  void refresh() {
    if (summary != null && summary!.today != dateOf(_now())) _apply(_entries, save: false);
  }

  void _apply(List<Entry> next, {bool save = true}) {
    _entries = next;
    summary = summarize(next, dateOf(_now()));
    notifyListeners();
    if (save) {
      // One write at a time, in order.
      _saves = _saves.then((_) => _storage.save(next)).catchError((Object e) {
        debugPrint('Could not save: $e');
      });
    }
  }
}
