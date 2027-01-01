import 'package:flutter/widgets.dart';

import 'core.dart';
import 'screen.dart';
import 'store.dart';
import 'theme.dart';

const _rowHeight = 64.0;

/// The space a deleted row (and maybe its day header) leaves behind, while it closes up.
class _Gap extends ListItem {
  _Gap(this.id, this.before, this.height);

  final int id;

  /// Key of the item this sits above, or null at the end of the list.
  final Object? before;
  final double height;

  @override
  Object get key => 'gap $id';
}

/// The one scroll view: header, then the entries grouped by day, built lazily.
class EntryList extends StatefulWidget {
  const EntryList(this.store, this.scroll, {super.key});

  final Store store;
  final ScrollController scroll;

  @override
  State<EntryList> createState() => _EntryListState();
}

class _EntryListState extends State<EntryList> {
  final List<_Gap> _gaps = [];
  Summary? _shown;
  List<ListItem> _items = const [];
  Map<Object, int> _index = const {};

  void _rebuildItems(Summary summary) {
    _shown = summary;
    _items = summary.items;
    if (_gaps.isNotEmpty) {
      _items = [..._items];
      for (final gap in _gaps) {
        final at = gap.before == null ? _items.length : _items.indexWhere((item) => item.key == gap.before);
        if (at >= 0) _items.insert(at, gap);
      }
    }
    _index = {for (var i = 0; i < _items.length; i++) _items[i].key: i};
  }

  void _delete(Entry entry, double headerHeight) {
    final items = _items;
    final i = _index[entry.id];
    if (i == null) return;
    // The day header goes too when this was the day's only entry.
    final alone = i > 0 && items[i - 1] is DayItem && (i + 1 == items.length || items[i + 1] is! RowItem);
    final before = i + 1 < items.length ? items[i + 1].key : null;
    _gaps.add(_Gap(entry.id, before, _rowHeight + (alone ? headerHeight : 0)));
    widget.store.delete(entry.id);
  }

  void _closed(_Gap gap) {
    if (!mounted) return;
    setState(() {
      _gaps.remove(gap);
      _shown = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.store.summary!;
    if (!identical(summary, _shown)) _rebuildItems(summary);

    final palette = Palette.of(context);
    final safe = MediaQuery.paddingOf(context);
    final headerHeight = 32 + MediaQuery.textScalerOf(context).scale(13) * 1.35;

    return CustomScrollView(
      controller: widget.scroll,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20 + safe.left, 16 + safe.top, 20 + safe.right, 0),
          sliver: SliverList.list(children: [Header(summary, onLongPressTitle: widget.store.toggleStress)]),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20 + safe.left, 0, 20 + safe.right, 96 + safe.bottom),
          sliver: SliverList.builder(
            itemCount: _items.length,
            findChildIndexCallback: (key) => _index[(key as ValueKey<Object>).value],
            itemBuilder: (context, i) {
              final item = _items[i];
              return KeyedSubtree(
                key: ValueKey(item.key),
                child: switch (item) {
                  DayItem() => Padding(
                    padding: const EdgeInsets.only(top: 24, bottom: 8),
                    child: Label(
                      dayTitle(item.date, summary.today),
                      size: 13,
                      color: palette.secondary,
                      weight: FontWeight.w600,
                    ),
                  ),
                  RowItem() => _SwipeRow(
                    item.entry,
                    appear: item.entry.id == widget.store.newId,
                    onAppeared: () => widget.store.newId = null,
                    onDelete: () => _delete(item.entry, headerHeight),
                  ),
                  _Gap() => _ClosingGap(item.height, onClosed: () => _closed(item)),
                  _ => const SizedBox(),
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ClosingGap extends StatefulWidget {
  const _ClosingGap(this.height, {required this.onClosed});

  final double height;
  final VoidCallback onClosed;

  @override
  State<_ClosingGap> createState() => _ClosingGapState();
}

class _ClosingGapState extends State<_ClosingGap> with SingleTickerProviderStateMixin {
  late final _height = AnimationController.unbounded(vsync: this, value: widget.height);

  @override
  void initState() {
    super.initState();
    springTo(_height, 0, precision: 0.5).whenComplete(widget.onClosed);
  }

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _height,
    builder: (context, _) => SizedBox(height: _height.value.clamp(0.0, widget.height)),
  );
}

class _SwipeRow extends StatefulWidget {
  const _SwipeRow(this.entry, {required this.appear, required this.onAppeared, required this.onDelete});

  final Entry entry;
  final bool appear;
  final VoidCallback onAppeared;
  final VoidCallback onDelete;

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow> with TickerProviderStateMixin {
  late final _offset = AnimationController.unbounded(vsync: this);
  AnimationController? _appear;
  double _dragged = 0;

  @override
  void initState() {
    super.initState();
    if (widget.appear) {
      _appear = AnimationController.unbounded(vsync: this);
      springTo(_appear!, 1);
      widget.onAppeared();
    }
  }

  @override
  void dispose() {
    _offset.dispose();
    _appear?.dispose();
    super.dispose();
  }

  void _release(double width) {
    if (-_dragged > width * 0.4) {
      springTo(_offset, -width, precision: 1).whenComplete(() {
        if (mounted) widget.onDelete();
      });
    } else {
      springTo(_offset, 0, precision: 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final row = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) {
            _offset.stop();
            _dragged = _offset.value;
          },
          onHorizontalDragUpdate: (details) {
            _dragged = (_dragged + details.delta.dx).clamp(-width, 0.0);
            _offset.value = _dragged;
          },
          onHorizontalDragEnd: (_) => _release(width),
          onHorizontalDragCancel: () => _release(width),
          child: AnimatedBuilder(
            animation: _offset,
            child: ColoredBox(color: palette.background, child: _RowContent(widget.entry)),
            builder: (context, content) => Stack(
              fit: StackFit.expand,
              children: [
                // Built only while swiping.
                if (_offset.value < 0)
                  ColoredBox(
                    color: palette.danger,
                    child: const Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 20),
                        child: Label('Delete', color: white, weight: FontWeight.w600),
                      ),
                    ),
                  )
                else
                  const SizedBox(),
                Transform.translate(offset: Offset(_offset.value, 0), child: content),
              ],
            ),
          ),
        );
      },
    );

    final appear = _appear;
    if (appear == null) return SizedBox(height: _rowHeight, child: row);
    return AnimatedBuilder(
      animation: appear,
      child: row,
      builder: (context, child) => SizedBox(
        height: _rowHeight * appear.value.clamp(0.0, 1.0),
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: _rowHeight,
            maxHeight: _rowHeight,
            child: Opacity(opacity: appear.value.clamp(0.0, 1.0), child: child),
          ),
        ),
      ),
    );
  }
}

class _RowContent extends StatelessWidget {
  const _RowContent(this.entry);

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final category = categories[entry.cat];
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Color(category.color), shape: BoxShape.circle),
          child: Label(category.name[0], size: 17, color: white, weight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Label(entry.note),
              Label('${category.name} · ${clock(entry.minute)}', size: 13, color: Palette.of(context).secondary),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Label(money(entry.cents), weight: FontWeight.w600, tabular: true),
      ],
    );
  }
}
