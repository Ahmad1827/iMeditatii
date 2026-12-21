import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design_system.dart';

// =============================================================================
// A PAGE TO READ UP CLOSE
//   The sheet and the papers' pictures: at 100% the page fills the width and
//   scrolls down. The wheel scrolls (with Shift, sideways); Ctrl + the wheel,
//   a trackpad's pinch or two fingers zoom in and out around the pointer,
//   and the page keeps scrolling at any size: zoomed in it scrolls both ways,
//   dragged with the mouse or a finger. The corner's buttons do the same
//   (−, +, back to the width), and so do the keys + − 0.
//
//   The page is laid out once at the width it has and then scaled, so its
//   lines wrap the same at any size, and the scroll views always know its
//   real size: zooming out never leaves a page that can't be scrolled.
// =============================================================================

/// What to tell the reader under a [ZoomView].
const zoomHelp = 'Rotița derulează. Ctrl + rotița sau două degete măresc și micșorează; trage ca să muți pagina.';

class ZoomView extends StatefulWidget {
  final Widget child;
  final double minZoom;
  final double maxZoom;

  const ZoomView({super.key, required this.child, this.minZoom = 0.5, this.maxZoom = 4});

  @override
  State<ZoomView> createState() => ZoomViewState();
}

class ZoomViewState extends State<ZoomView> {
  final _v = ScrollController();
  final _h = ScrollController();
  final _viewport = GlobalKey();
  double _zoom = 1;
  double _width = 0;
  final _touches = <int, Offset>{}; // fingers down, where they are (global)
  double? _pinchFrom; // the fingers' distance when the pinch began
  double _pinchZoom = 1; // the zoom then

  static const _steps = [0.5, 0.67, 0.8, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0, 4.0];

  double get zoom => _zoom;

  @override
  void dispose() {
    _v.dispose();
    _h.dispose();
    super.dispose();
  }

  /// To [z], keeping the point of the page under [focal] (in the view, by
  /// default its middle) where it is.
  void zoomTo(double z, {Offset? focal}) {
    z = z.clamp(widget.minZoom, widget.maxZoom).toDouble();
    if ((z - _zoom).abs() < 1e-4 || _width <= 0) return;
    final height = _v.hasClients ? _v.position.viewportDimension : 0.0;
    final f = focal ?? Offset(_width / 2, height / 2);
    double pad(double z) => math.max(0, (_width - _width * z) / 2); // a page narrower than the view sits in its middle
    final x = ((_h.hasClients ? _h.offset : 0.0) + f.dx - pad(_zoom)) / _zoom;
    final y = ((_v.hasClients ? _v.offset : 0.0) + f.dy) / _zoom;
    setState(() => _zoom = z);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      void jump(ScrollController c, double to) {
        if (c.hasClients) c.jumpTo(to.clamp(c.position.minScrollExtent, c.position.maxScrollExtent).toDouble());
      }

      jump(_h, x * z + pad(z) - f.dx);
      jump(_v, y * z - f.dy);
    });
  }

  void _step(int dir) {
    final next =
        dir > 0
            ? _steps.firstWhere((s) => s > _zoom + 0.01, orElse: () => widget.maxZoom)
            : _steps.lastWhere((s) => s < _zoom - 0.01, orElse: () => widget.minZoom);
    zoomTo(next);
  }

  Offset? _inView(Offset global) {
    final box = _viewport.currentContext?.findRenderObject();
    return box is RenderBox ? box.globalToLocal(global) : null;
  }

  // The page's listener sits inside the scroll views, so it hears a wheel
  // first and can claim Ctrl + the wheel before they scroll with it.
  void _signal(PointerSignalEvent e) {
    final keys = HardwareKeyboard.instance;
    if (e is PointerScaleEvent) {
      // a trackpad's pinch, and Ctrl + the wheel in a browser
      // a pinch comes in small steps; one notch of a wheel would be ×1.65, so it is held to ×1.25
      GestureBinding.instance.pointerSignalResolver.register(
        e,
        (e) => zoomTo(_zoom * (e as PointerScaleEvent).scale.clamp(0.8, 1.25), focal: _inView(e.position)),
      );
    } else if (e is PointerScrollEvent && (keys.isControlPressed || keys.isMetaPressed)) {
      GestureBinding.instance.pointerSignalResolver.register(
        e,
        (e) => zoomTo(_zoom * math.exp(-(e as PointerScrollEvent).scrollDelta.dy / 200).clamp(0.8, 1.25), focal: _inView(e.position)),
      );
    }
  }

  void _down(PointerDownEvent e) {
    if (e.kind != PointerDeviceKind.touch) return;
    _touches[e.pointer] = e.position;
    if (_touches.length == 2) {
      final p = _touches.values.toList();
      _pinchFrom = (p[0] - p[1]).distance;
      _pinchZoom = _zoom;
      setState(() {}); // two fingers zoom: the page stops scrolling under them
    }
  }

  void _move(PointerMoveEvent e) {
    if (!_touches.containsKey(e.pointer)) return;
    _touches[e.pointer] = e.position;
    final from = _pinchFrom;
    if (_touches.length < 2 || from == null || from < 1) return;
    final p = _touches.values.take(2).toList();
    zoomTo(_pinchZoom * (p[0] - p[1]).distance / from, focal: _inView((p[0] + p[1]) / 2));
  }

  void _up(PointerEvent e) {
    if (_touches.remove(e.pointer) == null) return;
    if (_touches.length < 2 && _pinchFrom != null) setState(() => _pinchFrom = null);
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    final c = e.character;
    if (c == '+' || c == '=') {
      _step(1);
    } else if (c == '-') {
      _step(-1);
    } else if (c == '0') {
      zoomTo(1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = _width = box.maxWidth;
      final z = _zoom;
      final pinching = _pinchFrom != null;
      final physics = pinching ? const NeverScrollableScrollPhysics() : null;
      final page = Listener(
        behavior: HitTestBehavior.translucent,
        onPointerSignal: _signal,
        child: SizedBox(
          width: math.max(w, w * z),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: w * z,
              // laid out at the view's width, then scaled: the same lines at any size
              child: FittedBox(fit: BoxFit.fitWidth, alignment: Alignment.topLeft, child: SizedBox(width: w, child: widget.child)),
            ),
          ),
        ),
      );
      return Focus(
        autofocus: true,
        onKeyEvent: _key,
        // the fingers are counted out here: while one scrolls the page, the
        // scroll views let no other pointer through to what is inside them
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: _up,
          onPointerCancel: _up,
          child: Stack(
            children: [
              ScrollConfiguration(
                // the mouse drags the page too; the two bars are the ones below, at the view's edges
                behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
                child: Scrollbar(
                  controller: _v,
                  child: Scrollbar(
                    controller: _h,
                    notificationPredicate: (n) => n.depth == 1,
                    child: SingleChildScrollView(
                      key: _viewport,
                      controller: _v,
                      physics: physics,
                      child: SingleChildScrollView(controller: _h, scrollDirection: Axis.horizontal, physics: physics, child: page),
                    ),
                  ),
                ),
              ),
              Positioned(right: 14, bottom: 14, child: _controls()),
            ],
          ),
        ),
      );
    },
  );

  Widget _controls() {
    Widget button(IconData icon, String tip, VoidCallback? onTap) => IconButton(
      tooltip: tip,
      icon: Icon(icon, size: 19),
      color: Pb.text,
      disabledColor: Pb.muted.withValues(alpha: 0.4),
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
    );
    return Material(
      color: Pb.surface,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: Pb.border)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(Icons.remove, 'Micșorează (−)', _zoom > widget.minZoom + 1e-3 ? () => _step(-1) : null),
            SizedBox(
              width: 50,
              child: Text(
                '${(_zoom * 100).round()}%',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Pb.text, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            button(Icons.add, 'Mărește (+)', _zoom < widget.maxZoom - 1e-3 ? () => _step(1) : null),
            button(Icons.fit_screen_outlined, 'Pe toată lățimea (0)', (_zoom - 1).abs() > 1e-3 ? () => zoomTo(1) : null),
          ],
        ),
      ),
    );
  }
}
