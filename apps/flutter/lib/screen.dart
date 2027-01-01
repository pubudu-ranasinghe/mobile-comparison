import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'add_sheet.dart';
import 'core.dart';
import 'list.dart';
import 'store.dart';
import 'theme.dart';

class PocketScreen extends StatefulWidget {
  const PocketScreen(this.store, {super.key, this.onReady});

  final Store store;
  final VoidCallback? onReady;

  @override
  State<PocketScreen> createState() => _PocketScreenState();
}

class _PocketScreenState extends State<PocketScreen> {
  final _scroll = ScrollController();
  late final _lifecycle = AppLifecycleListener(onResume: widget.store.refresh);
  bool _sheetOpen = false;
  bool _reportedReady = false;

  @override
  void initState() {
    super.initState();
    _lifecycle; // Starts listening.
    widget.store.addListener(_changed);
    _reportReady();
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    _lifecycle.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    _reportReady();
  }

  void _reportReady() {
    if (_reportedReady || widget.store.summary == null) return;
    _reportedReady = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onReady?.call());
  }

  void _save(int cents, int cat) {
    setState(() => _sheetOpen = false);
    widget.store.add(cents, cat);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final safe = MediaQuery.paddingOf(context);
    final summary = widget.store.summary;
    final icons = palette.brightness == Brightness.light ? Brightness.dark : Brightness.light;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: const Color(0x00000000),
        statusBarBrightness: palette.brightness, // iOS
        statusBarIconBrightness: icons, // Android
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: icons,
        systemNavigationBarContrastEnforced: false,
      ),
      child: PopScope(
        canPop: !_sheetOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _sheetOpen = false);
        },
        child: ColoredBox(
          color: palette.background,
          child: Stack(
            children: [
              if (summary != null) Positioned.fill(child: EntryList(widget.store, _scroll)),
              Positioned(
                right: 20 + safe.right,
                bottom: 20 + safe.bottom,
                child: _AddButton(onTap: () => setState(() => _sheetOpen = true)),
              ),
              Positioned.fill(
                child: AddSheet(open: _sheetOpen, onClose: () => setState(() => _sheetOpen = false), onSave: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The title, the 7-day total and the chart. Holds the animations, so scrolling away and back
/// (which keeps this sliver's state alive) does not replay them.
class Header extends StatefulWidget {
  const Header(this.summary, {super.key, required this.onLongPressTitle});

  final Summary summary;
  final VoidCallback onLongPressTitle;

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final List<AnimationController> _bars = List.generate(7, (_) => AnimationController.unbounded(vsync: this));
  late final _total = AnimationController.unbounded(vsync: this, value: widget.summary.weekTotal.toDouble());

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _animate();
  }

  @override
  void didUpdateWidget(Header old) {
    super.didUpdateWidget(old);
    if (old.summary != widget.summary) _animate();
  }

  void _animate() {
    final bars = widget.summary.bars;
    var max = 1;
    for (final b in bars) {
      if (b > max) max = b;
    }
    for (var i = 0; i < 7; i++) {
      final height = bars[i] * 96 / max;
      springTo(_bars[i], height < 4 ? 4 : height, precision: 0.1);
    }
    springTo(_total, widget.summary.weekTotal.toDouble(), precision: 1);
  }

  @override
  void dispose() {
    for (final bar in _bars) {
      bar.dispose();
    }
    _total.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onLongPress: widget.onLongPressTitle,
            child: const Label('Pocket', size: 28, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 16),
        Label('Last 7 days', size: 13, color: palette.secondary),
        AnimatedBuilder(
          animation: _total,
          builder: (context, _) => Label(
            money(_total.isAnimating ? _total.value.round() : widget.summary.weekTotal),
            size: 40,
            weight: FontWeight.w700,
            tabular: true,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(height: 96, child: CustomPaint(painter: _ChartPainter(_bars, palette))),
        const SizedBox(height: 4),
        Row(
          spacing: 8,
          children: [
            for (var age = 6; age >= 0; age--)
              Expanded(
                child: Label(
                  weekdayInitial(addDays(widget.summary.today, -age)),
                  size: 11,
                  color: palette.secondary,
                  align: TextAlign.center,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.bars, this.palette) : super(repaint: Listenable.merge(bars));

  final List<AnimationController> bars;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 8.0;
    final width = (size.width - gap * 6) / 7;
    final paint = Paint();
    for (var i = 0; i < bars.length; i++) {
      final height = bars[i].value < 0 ? 0.0 : bars[i].value;
      paint.color = i == 6 ? palette.accent : palette.barIdle;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * (width + gap), size.height - height, width, height),
          const Radius.circular(6),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) => old.palette != palette;
}

class _AddButton extends StatefulWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<_AddButton> with SingleTickerProviderStateMixin {
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add expense',
      excludeSemantics: true,
      onTap: widget.onTap,
      child: Listener(
        onPointerDown: (_) => springTo(_scale, 0.92),
        onPointerUp: (_) => springTo(_scale, 1),
        onPointerCancel: (_) => springTo(_scale, 1),
        child: GestureDetector(
          onTap: widget.onTap,
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Palette.of(context).accent, shape: BoxShape.circle),
              child: const Label('+', size: 32, color: white),
            ),
          ),
        ),
      ),
    );
  }
}
