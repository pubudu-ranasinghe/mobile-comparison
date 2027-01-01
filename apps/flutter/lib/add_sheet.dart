import 'package:flutter/widgets.dart';

import 'core.dart';
import 'theme.dart';

const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '00', '0', '⌫'];

/// The scrim and the bottom sheet. One spring moves both.
class AddSheet extends StatefulWidget {
  const AddSheet({super.key, required this.open, required this.onClose, required this.onSave});

  final bool open;
  final VoidCallback onClose;
  final void Function(int cents, int cat) onSave;

  @override
  State<AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<AddSheet> with SingleTickerProviderStateMixin {
  /// 0 is closed, 1 is open. The spring may overshoot a little.
  late final _shown = AnimationController.unbounded(vsync: this);
  int _opened = 0;

  @override
  void didUpdateWidget(AddSheet old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    if (widget.open) _opened++; // A new key, so each opening starts at $0.00 and Food.
    springTo(_shown, widget.open ? 1 : 0, precision: 0.002);
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shown,
      child: _SheetContent(key: ValueKey(_opened), onSave: widget.onSave),
      builder: (context, content) {
        if (!widget.open && !_shown.isAnimating) return const SizedBox();
        return IgnorePointer(
          ignoring: !widget.open,
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  label: 'Close',
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onClose,
                    child: ColoredBox(color: Color.fromRGBO(0, 0, 0, 0.4 * _shown.value.clamp(0.0, 1.0))),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionalTranslation(translation: Offset(0, 1 - _shown.value), child: content),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SheetContent extends StatefulWidget {
  const _SheetContent({super.key, required this.onSave});

  final void Function(int cents, int cat) onSave;

  @override
  State<_SheetContent> createState() => _SheetContentState();
}

class _SheetContentState extends State<_SheetContent> {
  int _cents = 0;
  int _cat = 0;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final safe = MediaQuery.paddingOf(context);
    final enabled = _cents > 0;
    // Opaque to hits, so taps on the sheet do not reach the scrim behind it.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20 + safe.left, 20, 20 + safe.right, 20 + safe.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Label(money(_cents), size: 48, weight: FontWeight.w700, align: TextAlign.center, tabular: true),
              for (var row = 0; row < 2; row++)
                Row(
                  spacing: 8,
                  children: [for (var i = row * 3; i < row * 3 + 3; i++) Expanded(child: _chip(palette, i))],
                ),
              Column(
                children: [
                  for (var row = 0; row < 4; row++)
                    Row(
                      children: [
                        for (final key in _keys.sublist(row * 3, row * 3 + 3))
                          Expanded(child: _Key(key, onTap: () => setState(() => _cents = press(_cents, key)))),
                      ],
                    ),
                ],
              ),
              Semantics(
                button: true,
                enabled: enabled,
                child: GestureDetector(
                  onTap: enabled ? () => widget.onSave(_cents, _cat) : null,
                  child: Opacity(
                    opacity: enabled ? 1 : 0.4,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: palette.accent, borderRadius: BorderRadius.circular(16)),
                      child: const Label('Save', color: white, weight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(Palette palette, int i) {
    final selected = i == _cat;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: () => setState(() => _cat = i),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: selected ? Color(categories[i].color) : palette.chip,
            shape: const StadiumBorder(),
          ),
          child: Label(categories[i].name, size: 14, color: selected ? white : palette.text),
        ),
      ),
    );
  }
}

class _Key extends StatefulWidget {
  const _Key(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_Key> createState() => _KeyState();
}

class _KeyState extends State<_Key> {
  bool _pressed = false;

  void _set(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _pressed ? Palette.of(context).chip : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Label(widget.label, size: 24, weight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
