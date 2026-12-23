import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'sky_backdrop.dart';
import 'sky_life.dart';
import 'sky_cast.dart';
import 'day_night.dart';
import 'theme_manager.dart';
import 'ui_components.dart';

// ============================================================================
// HomeSky — fundal + nori interactivi + armate care marșează
// + tab secret cu arc/praștie + buton care ascunde TOT conținutul paginii.
//
// scene: HomeScene.meadow  -> păsări (pagina principală, lecții)
//        HomeScene.fantasy -> dragoni (probleme, autentificare)
// peste tot: soarele, noaptea luna, stelele și licuricii, ziua puful de păpădie (sky_life.dart)
//
// `blockers`    = zonele cu conținut (carduri); acolo click-urile merg normal.
// `cardsHidden` = true -> tot conținutul (child) coboară și dispare,
//                 ca să se vadă scena (dragoni, armate).
// `cheerSignal` = schimbă valoarea ca armata să strige și dragonii să scuipe foc.
// ============================================================================
enum HomeScene { meadow, fantasy }

class HomeSky extends StatefulWidget {
  final Widget child;
  final List<GlobalKey> blockers;
  final bool cardsHidden;
  final VoidCallback? onToggleCards;
  final bool armies;
  final String hideLabel;
  final String showLabel;
  final HomeScene scene;
  final int cheerSignal;

  /// The hide button as an icon, its label in a tooltip, where cards scroll under it.
  final bool smallToggle;

  const HomeSky({
    super.key,
    required this.child,
    this.blockers = const [],
    this.cardsHidden = false,
    this.onToggleCards,
    this.armies = true,
    this.hideLabel = 'Ascunde panourile',
    this.showLabel = 'Arată panourile',
    this.scene = HomeScene.meadow,
    this.cheerSignal = 0,
    this.smallToggle = false,
  });

  /// Called by a code editor on every change; for a moment after it the scene
  /// behind the editor is drawn less often, so the frames go to the typing.
  static void noteTyping() => _typedAt = DateTime.now().millisecondsSinceEpoch;
  static int _typedAt = 0;

  /// The time the sun and the moon follow; the tests set their own.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;
  /// What the clouds, the birds and the armies are drawn by lot with; the same.
  @visibleForTesting
  static math.Random Function() dice = math.Random.new;
  static bool get typing => DateTime.now().millisecondsSinceEpoch - _typedAt < 700;

  @override
  State<HomeSky> createState() => _HomeSkyState();
}

enum _Weapon { bow, sling }

class _Cloud {
  _Cloud({required this.x, required this.y, required this.scale, required this.speed, required this.shape});
  final int shape; // which of the painted ones
  double x;
  double y;
  final double scale;
  final double speed;
  double vx = 0;
  double puff = 0;
  double rainUntil = 0;
  bool held = false;
  Rect get rect => Rect.fromCenter(center: Offset(x, y), width: 250 * scale, height: 72 * scale);
}

class _Bird {
  _Bird({required this.x, required this.y, required this.vx, required this.phase, required this.scale});
  final double scale;
  double x;
  double y;
  double vx;
  double vy = 0;
  final double phase;
  bool startled = false;
}

class _Dragon {
  _Dragon({
    required this.x,
    required this.y,
    required this.vx,
    required this.scale,
    required this.phase,
    required this.look,
    required this.nextBreath,
  });
  double x;
  double y;
  double vx;
  double vy = 0;
  final double scale;
  final double phase;
  final CastUnit look;
  double fire = 0;
  double nextBreath;
  bool fleeing = false;
}

class _Drop {
  _Drop(this.x, this.y, this.born);
  double x;
  double y;
  final double born;
}

class _Feather {
  _Feather({required this.x, required this.y, required this.vx, required this.vy, required this.born});
  double x, y, vx, vy;
  double rot = 0;
  final double born;
}

class _Shot {
  _Shot(this.start, this.v0, this.born, this.flight, this.kind);
  final Offset start;
  final Offset v0;
  final double born;
  final double flight;
  final _Weapon kind;
  bool landed = false;
  double landedAt = 0;

  Offset pos(double t) =>
      Offset(start.dx + v0.dx * t, start.dy + v0.dy * t + 0.5 * _HomeSkyState.g * t * t);
  double angle(double t) => math.atan2(v0.dy + _HomeSkyState.g * t, v0.dx);
}

class _Spark {
  _Spark(this.at, this.color, this.born);
  final Offset at;
  final Color color;
  final double born;
}

// ----------------------------------------------------------------- armies
enum _Company { knights, vikings, rangers, wizards }

/// Who marches in a company: the riders in front, the ones on foot after them.
class _Muster {
  const _Muster(this.flag, this.foot, {this.rider, this.shields = false});
  final String flag;
  final List<String> foot;
  final String? rider;
  final bool shields;
  Iterable<String> get all => [flag, ...foot, if (rider != null) rider!];
}

const Map<_Company, _Muster> _musters = {
  _Company.knights: _Muster('flag_knight', ['knight', 'knight', 'knight2'], rider: 'knight_rider', shields: true),
  _Company.vikings: _Muster('flag_viking', ['viking', 'viking', 'viking2'], shields: true),
  _Company.rangers: _Muster('flag_ranger', ['ranger', 'ranger2'], rider: 'ranger_rider'),
  _Company.wizards: _Muster('flag_wizard', ['wizard', 'wizard2']),
};

const List<String> _dragonLooks = ['dragon_green', 'dragon_red', 'dragon_blue'];

/// Every figure the scene can ask for.
@visibleForTesting
Set<String> get sceneCast => {for (final m in _musters.values) ...m.all, ..._dragonLooks};

class _Soldier {
  _Soldier(this.look, this.dx, this.lane, this.seed, {required this.rides, this.banner = false});
  final CastUnit look;
  final bool rides;
  final double dx;
  final double lane;
  final double seed; // 0 to 1: nobody does anything at the same moment as the others
  final bool banner;

  double walk = 0; // seconds walked
  double lag = 0;
  double downFor = 0;
  double downLeft = 0;
  double react = 0;
  double guard = 0;
}

class _Army {
  _Army({required this.x, required this.company, required this.members});
  double x;
  double t = 0;
  double cheer = 0;
  final _Company company;
  final List<_Soldier> members;
}

class _HomeSkyState extends State<HomeSky> {
  static const double g = 900;

  static const double _armySpeed = 32;
  static const double _armyGap = 9;
  static const double _cheerLen = 1.8;
  final _rnd = HomeSky.dice();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final ValueNotifier<int> _fxFrame = ValueNotifier(0); // the weapon layer, only while it has something to draw
  late final PacedTicker _ticker;
  ValueListenable<bool>? _visible; // false while another page covers this one
  final GlobalKey _tabKey = GlobalKey();
  final GlobalKey _btnKey = GlobalKey();

  double _now = 0;
  double _last = 0;
  Size _size = Size.zero;
  bool _reduce = false;

  // The scene redraws about 30 times a second (PacedTicker), 12 while code is
  // being typed over it. If even that is too much for this computer, the
  // animations turn off (ThemeManager.motionTooSlow).
  static const Duration _rest = Duration(milliseconds: 26);
  static const Duration _restTyping = Duration(milliseconds: 80);
  double _t0 = 0; // time already run before the ticker last started
  double _lastPaint = -1;
  double _runSince = 0;
  bool _fxBusy = false;
  final List<double> _gaps = [];

  final List<_Cloud> _clouds = [];
  final List<_Bird> _birds = [];
  final List<_Drop> _drops = [];
  final List<_Feather> _feathers = [];
  final List<_Shot> _shots = [];
  final List<_Spark> _sparks = [];
  double _nextFlock = 4;
  double? _moon, _sun; // where on their way they are; null: not moved yet
  double _sunNow() => _sun ?? risen;

  final List<_Dragon> _dragons = [];
  double _nextDragon = 3;

  _Army? _army;
  double _nextArmy = 2;
  double _armyRaise = 0;
  bool _armyHint = false;
  _Company? _coming; // the next one to pass, while its pictures load
  _Company? _lastCompany;
  String? _nextLook; // the same, for the dragons

  _Weapon? _weapon;
  bool _drawerOpen = false;
  bool _tabHover = false;
  int _hits = 0;
  Offset _aim = Offset.zero;
  bool _aimValid = false;

  _Cloud? _held;
  Offset _grabOffset = Offset.zero;
  Offset _downPos = Offset.zero;
  bool _moved = false;
  Offset _lastMovePos = Offset.zero;
  double _lastMoveTime = 0;
  double _throwVx = 0;
  bool _hoverThing = false;
  bool _hoverClick = false;

  bool get _fantasy => widget.scene == HomeScene.fantasy;

  @override
  void initState() {
    super.initState();
    _ticker = PacedTicker(_tick);
    SkyPictures.load();
    ThemeManager.motionNotifier.addListener(_syncMotion);
    HardwareKeyboard.instance.addHandler(_onKey);
    DayNight.skies.add(_where);
    DayNight.changing.addListener(_onDayNight);
  }

  /// Where this sky is on the screen, for the day to change around it.
  Rect? _where() {
    final box = mounted && (_visible?.value ?? true) ? context.findRenderObject() : null;
    return box is RenderBox && box.attached && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
  }

  /// A night that begins here brings its moon, a day its sun; the morning wakes the birds.
  void _onDayNight() {
    if (_where() == null || _size == Size.zero) return;
    if (DayNight.changing.value) {
      if (DayNight.night.value == 0) {
        moonRises(_size, HomeSky.clock());
        _moon = risen; // also when nothing moves and no tick will say it
      } else if (DayNight.night.value == 1) {
        sunRises(_size, HomeSky.clock());
        _sun = risen;
      }
    } else if (!ThemeManager.isDark && _birds.isEmpty) {
      _nextFlock = math.min(_nextFlock, _now + 0.4);
    }
  }

  bool get _still => _reduce || !ThemeManager.motionNotifier.value;

  // Runs the ticker while the scene moves; when it stops, the clouds stay
  // where they are and everything else leaves.
  void _syncMotion() {
    if (!mounted) return;
    if (_still) {
      if (_ticker.isActive) {
        _t0 = _now;
        _ticker.stop();
      }
      // neither of them stays out of the sky
      bool out(double? u) => u != null && (u < 0.1 || u > 0.9);
      if (out(_moon)) _moon = null;
      if (out(_sun)) _sun = null;
      _birds.clear();
      _dragons.clear();
      _drops.clear();
      _feathers.clear();
      _shots.clear();
      _sparks.clear();
      _army = null;
      _held?.held = false;
      _held = null;
      _weapon = null;
      _drawerOpen = false;
      _armyHint = false;
      if (_size != Size.zero) _ensureClouds();
      _frame.value++;
      _fxFrame.value++;
      setState(() {});
    } else if (!_ticker.isActive) {
      _last = _now;
      _runSince = _now;
      _gaps.clear();
      _ticker.start();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.getNotifier(context);
    if (identical(visible, _visible)) return;
    _visible?.removeListener(_onVisible);
    _visible = visible..addListener(_onVisible);
    _onVisible();
  }

  void _onVisible() => _ticker.muted = !_visible!.value;

  @override
  void didUpdateWidget(covariant HomeSky old) {
    super.didUpdateWidget(old);
    if (widget.cheerSignal != old.cheerSignal) _celebrate();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    DayNight.skies.remove(_where);
    DayNight.changing.removeListener(_onDayNight);
    ThemeManager.motionNotifier.removeListener(_syncMotion);
    _visible?.removeListener(_onVisible);
    _ticker.dispose();
    _frame.dispose();
    _fxFrame.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.escape && _weapon != null) {
      setState(() => _weapon = null);
      return true;
    }
    return false;
  }

  void _celebrate() {
    final a = _army;
    if (a != null) a.cheer = _cheerLen;
    for (final d in _dragons) {
      d.fire = 1;
    }
  }

  Offset get _origin => Offset(_size.width - 70, _size.height - 64);

  double _flightFor(double dist) => _weapon == _Weapon.sling ? 0.22 + dist / 2600 : 0.35 + dist / 1800;

  Offset _v0For(Offset target, double flight) {
    final d = target - _origin;
    return Offset(d.dx / flight, (d.dy - 0.5 * g * flight * flight) / flight);
  }

  void _ensureClouds() {
    if (_clouds.isEmpty) {
      // spread over the width, the small ones far away: higher up and slower
      final count = _size.width < 700 ? 4 : 6;
      for (var i = 0; i < count; i++) {
        final near = i / (count - 1);
        final slot = (i * 5 + 2) % count + 0.15 + _rnd.nextDouble() * 0.7;
        _clouds.add(_Cloud(
          x: slot / count * _size.width,
          y: _size.height * (0.07 + near * 0.17 + _rnd.nextDouble() * 0.10),
          scale: (0.55 + near * 0.75) * (_size.width < 700 ? 0.8 : 1),
          speed: 5 + near * 7 + _rnd.nextDouble() * 2,
          shape: i % 3,
        ));
      }
    }
  }

  // ------------------------------------------------------------------ dragons
  _Dragon? _dragonAt(Offset p, {double slack = 0}) {
    for (final d in _dragons) {
      final head = Offset(d.x + (d.vx < 0 ? -1 : 1) * 34 * d.scale, d.y - 10 * d.scale);
      if ((Offset(d.x, d.y) - p).distance < 34 * d.scale + slack || (head - p).distance < 14 * d.scale + slack) return d;
    }
    return null;
  }

  void _spawnDragon() {
    _nextLook ??= _pick(_dragonLooks);
    if (!Cast.ready([_nextLook!])) return;
    final look = Cast.unit(_nextLook!);
    _nextLook = null;
    if (look == null) return;
    final dir = _rnd.nextBool() ? 1.0 : -1.0;
    final y0 = _size.height * (0.08 + _rnd.nextDouble() * 0.22);
    final sp = 55 + _rnd.nextDouble() * 30;
    final sc = 0.85 + _rnd.nextDouble() * 0.45;
    void add(double back, double dy, double s) => _dragons.add(_Dragon(
          x: (dir > 0 ? -150.0 : _size.width + 150) - dir * back,
          y: y0 + dy,
          vx: dir * sp,
          scale: s,
          phase: _rnd.nextDouble() * math.pi * 2,
          look: look,
          nextBreath: _now + 3 + _rnd.nextDouble() * 6,
        ));
    add(0, 0, sc);
    if (_rnd.nextDouble() < 0.35) add(120, 28, sc * 0.6);
    _nextDragon = _now + 18 + _rnd.nextDouble() * 12;
  }

  void _hurtDragon(_Dragon d) {
    d.fire = 1;
    d.fleeing = true;
    d.vy = -110;
    d.vx *= 1.9;
    for (var i = 0; i < 8; i++) {
      _feathers.add(_Feather(
        x: d.x,
        y: d.y,
        vx: (_rnd.nextDouble() - 0.5) * 80,
        vy: -10 + _rnd.nextDouble() * 40,
        born: _now,
      ));
    }
  }

  // ------------------------------------------------------------------ army helpers
  // far enough to belong to the hills: they walk along a crest of the painting
  double get _armyScale => (_size.height / 850).clamp(0.8, 1.3).toDouble();
  double get _unit => 18.5 * _armyScale; // pixels in a unit of the 3D world
  double _groundAt(double x) => ridgeAt(_size, x) + 2;
  double get _pointStartX => math.min(_size.width * 0.55, 600.0);

  T _pick<T>(List<T> l) => l[_rnd.nextInt(l.length)];

  double _xOf(_Army a, _Soldier m) => a.x + m.dx * _armyScale + m.lag;

  _Army _makeArmy(_Company c) {
    final muster = _musters[c]!;
    final (riders, foot) = switch (c) {
      _Company.knights => (3 + _rnd.nextInt(3), 6 + _rnd.nextInt(4)),
      _Company.vikings => (0, 11 + _rnd.nextInt(5)),
      _Company.rangers => (4 + _rnd.nextInt(3), 5 + _rnd.nextInt(3)),
      _Company.wizards => (0, 8 + _rnd.nextInt(4)),
    };
    final members = <_Soldier>[];
    var dx = 0.0;
    for (var i = 0; i < riders + foot; i++) {
      final rides = i < riders;
      if (i == riders && riders > 0) dx += 6;
      members.add(_Soldier(
        Cast.unit(rides ? muster.rider! : _pick(muster.foot))!,
        dx + (i == 0 ? 0 : _rnd.nextDouble() * 5),
        rides ? (i.isOdd ? 7.0 : 0.0) : (i % 3) * 5.5,
        _rnd.nextDouble(),
        rides: rides,
        banner: i == 0,
      ));
      dx += rides ? 58 : 29;
    }
    return _Army(x: _size.width + 60, company: c, members: members);
  }

  // ------------------------------------------------------------------ loop
  void _tick(Duration e) {
    _now = _t0 + e.inMicroseconds / 1e6;
    final dt = math.min(_now - _last, 0.05);
    _last = _now;
    if (_size == Size.zero) return;
    _ensureClouds();

    _moon = moonProgress(_size, HomeSky.clock());
    _sun = sunProgress(_size, HomeSky.clock());
    final drift = _reduce ? 0.0 : 1.0;
    final decay = math.pow(0.15, dt).toDouble();

    for (final c in _clouds) {
      c.puff = math.max(0.0, c.puff - dt * 2.5);
      if (_now < c.rainUntil && _drops.length < 400) {
        for (var i = 0; i < 2; i++) {
          _drops.add(_Drop(c.x + (_rnd.nextDouble() - 0.5) * 170 * c.scale, c.y + 20 * c.scale, _now));
        }
      }
      if (c.held) continue;
      c.x += (c.speed * drift + c.vx) * dt;
      c.vx *= decay;
      final half = 125 * c.scale;
      if (c.x - half > _size.width + 40) c.x = -half - 30;
      if (c.x + half < -60) c.x = _size.width + half + 30;
    }

    for (final d in _drops) {
      d.y += 460 * dt;
      d.x -= 20 * dt;
    }
    _drops.removeWhere((d) => _now - d.born > 1.3 || d.y > _size.height);

    if (_fantasy) {
      if (!_reduce && _now >= _nextDragon) _spawnDragon();
      for (final d in _dragons) {
        d.x += d.vx * dt;
        d.y += d.vy * dt + math.sin(_now * 1.2 + d.phase) * 14 * dt;
        d.fire = math.max(0.0, d.fire - dt * 0.9);
        if (!d.fleeing && _now >= d.nextBreath) {
          d.fire = 1;
          d.nextBreath = _now + 8 + _rnd.nextDouble() * 10;
        }
      }
      _dragons.removeWhere((d) => d.x < -280 || d.x > _size.width + 280 || d.y < -220);
    } else if (!_reduce && _now >= _nextFlock) {
      final y0 = _size.height * (0.10 + _rnd.nextDouble() * 0.18);
      final speed = 70 + _rnd.nextDouble() * 20;
      // a wedge: one in front, the others behind it on two sides
      final count = 5 + _rnd.nextInt(4), size = 0.7 + _rnd.nextDouble() * 0.35;
      for (var i = 0; i < count; i++) {
        final row = (i + 1) ~/ 2, side = i.isOdd ? 1 : -1;
        _birds.add(_Bird(
          x: -40.0 - row * 34 * size - _rnd.nextDouble() * 7,
          y: y0 + side * row * 13 * size + _rnd.nextDouble() * 5,
          vx: speed,
          phase: row * -0.55 + _rnd.nextDouble() * 0.5,
          scale: size * (0.92 + _rnd.nextDouble() * 0.16),
        ));
      }
      _nextFlock = _now + 22 + _rnd.nextDouble() * 8;
    }
    for (final b in _birds) {
      b.x += b.vx * dt;
      b.y += b.vy * dt + math.sin(_now * 1.5 + b.phase) * 6 * dt;
    }
    _birds.removeWhere((b) => b.x > _size.width + 60 || b.y < -60);

    for (final f in _feathers) {
      f.x += f.vx * dt;
      f.y += f.vy * dt;
      f.vy += 30 * dt;
      f.rot += dt * 3;
    }
    _feathers.removeWhere((f) => _now - f.born > 1.8);

    for (final s in _shots) {
      if (!s.landed && _now - s.born >= s.flight) {
        s.landed = true;
        s.landedAt = _now;
        _impact(s.pos(s.flight));
      }
    }
    _shots.removeWhere((s) => s.landed && _now - s.landedAt > (s.kind == _Weapon.bow ? 2.5 : 0.0));
    _sparks.removeWhere((sp) => _now - sp.born > 0.5);

    if (!_reduce && widget.armies) {
      final a = _army;
      if (a == null) {
        if (_now >= _nextArmy) {
          final c = _coming ?? _pick<_Company>([for (final c in _Company.values) if (c != _lastCompany) c]);
          _coming = c;
          if (Cast.ready(_musters[c]!.all)) {
            _army = _makeArmy(c);
            _lastCompany = c;
            _coming = null;
          }
        }
      } else {
        a.x -= _armySpeed * dt;
        a.t += dt;
        a.cheer = math.max(0.0, a.cheer - dt);
        final sc = _armyScale;
        var tail = 0.0;
        for (final m in a.members) {
          m.react = math.max(0.0, m.react - dt * 1.7);
          m.guard = math.max(0.0, m.guard - dt);
          if (m.downLeft > 0) {
            m.downLeft = math.max(0.0, m.downLeft - dt);
            m.lag += _armySpeed * dt;
          } else if (m.lag > 0) {
            m.lag = math.max(0.0, m.lag - _armySpeed * 0.9 * dt);
            m.walk += dt * 1.9;
          } else {
            m.walk += dt;
          }
          tail = math.max(tail, m.dx * sc + m.lag);
        }
        if (a.x + tail < -160) {
          _army = null;
          _nextArmy = _now + _armyGap;
        }
      }
    }
    final ar = _army;
    _armyRaise = ar == null ? 0.0 : ((_pointStartX - ar.x) / 70).clamp(0.0, 1.0).toDouble();
    final hint = ar != null && _armyRaise > 0.3 && ar.x > -40 && !_drawerOpen;
    if (hint != _armyHint) {
      _armyHint = hint;
      if (mounted) setState(() {});
    }

    final gap = _now - _lastPaint;
    // while code is being typed the keys come first: the scene keeps moving,
    // drawn fewer times a second, and is back to its pace when the typing stops
    final typing = HomeSky.typing;
    _ticker.wait = typing ? _restTyping : _rest;
    _lastPaint = _now;
    _frame.value++;
    final fx = _weapon != null || _shots.isNotEmpty || _sparks.isNotEmpty;
    if (fx || _fxBusy) _fxFrame.value++;
    _fxBusy = fx;
    if (typing) {
      _gaps.clear(); // these gaps are ours, not a slow computer's
    } else {
      _checkPace(gap);
    }
  }

  // A slow computer shows up as long gaps between our own paints. Skip the
  // first seconds (loading) and gaps from a hidden tab, then look at the median.
  void _checkPace(double gap) {
    if (_now - _runSince < 3 || gap > 0.5) return;
    _gaps.add(gap);
    if (_gaps.length < 8 || _gaps.fold(0.0, (a, b) => a + b) < 2) return;
    _gaps.sort();
    final median = _gaps[_gaps.length ~/ 2];
    _gaps.clear();
    if (median > 0.06) ThemeManager.motionTooSlow();
  }

  void _startle(_Bird b) {
    b.startled = true;
    b.vx *= 2.2;
    b.vy = -160;
    for (var i = 0; i < 6; i++) {
      _feathers.add(_Feather(
        x: b.x,
        y: b.y,
        vx: (_rnd.nextDouble() - 0.5) * 60,
        vy: -20 + _rnd.nextDouble() * 30,
        born: _now,
      ));
    }
  }

  bool _hitSoldier(_Army a, _Soldier m) {
    final hasShield = _musters[a.company]!.shields;
    if (hasShield && m.guard > 0 && _rnd.nextDouble() < 0.55) {
      m.react = 0.5;
      m.guard = math.max(m.guard, 2.0);
      return false;
    }
    m.downFor = m.rides ? 1.6 : 2.6;
    m.downLeft = m.downFor;
    m.react = 0;
    final mx = _xOf(a, m);
    for (final o in a.members) {
      if (identical(o, m)) continue;
      if ((_xOf(a, o) - mx).abs() < 170 * _armyScale) o.guard = 3.0;
    }
    return true;
  }

  void _impact(Offset p) {
    var hit = false;
    var blocked = false;
    for (final c in _clouds) {
      if (c.rect.inflate(6).contains(p)) {
        c.puff = 1;
        c.rainUntil = _now + 2.5;
        hit = true;
        break;
      }
    }
    for (final b in _birds) {
      if (!b.startled && (Offset(b.x, b.y) - p).distance < 26) {
        _startle(b);
        hit = true;
      }
    }
    if (_fantasy) {
      final d = _dragonAt(p, slack: 6);
      if (d != null && !d.fleeing) {
        _hurtDragon(d);
        hit = true;
      }
    }
    final a = _army;
    if (a != null) {
      final m = _soldierAt(p, slack: 5);
      if (m != null && m.downLeft == 0) {
        if (_hitSoldier(a, m)) {
          hit = true;
        } else {
          blocked = true;
        }
      }
    }
    _sparks.add(_Spark(
      p,
      blocked ? const Color(0xFFDDE3E6) : (hit ? const Color(0xFFF4D06F) : const Color(0xFF9A8F7A)),
      _now,
    ));
    if (hit && mounted) setState(() => _hits++);
  }

  // ------------------------------------------------------------------ input
  _Cloud? _cloudAt(Offset p) {
    for (final c in _clouds.reversed) {
      if (c.rect.contains(p)) return c;
    }
    return null;
  }

  _Bird? _birdAt(Offset p) {
    for (final b in _birds) {
      if ((Offset(b.x, b.y) - p).distance < 24) return b;
    }
    return null;
  }

  _Soldier? _soldierAt(Offset p, {double slack = 0}) {
    final a = _army;
    if (a == null) return null;
    final order = [...a.members]..sort((x, y) => y.lane.compareTo(x.lane));
    final k = _unit;
    for (final m in order) {
      final wx = _xOf(a, m);
      final wy = _groundAt(wx) + m.lane * _armyScale;
      final Rect r;
      if (m.rides) {
        r = Rect.fromLTRB(wx - 1.6 * k, wy - 4.0 * k, wx + 1.5 * k, wy);
      } else if (m.downLeft > 0) {
        r = Rect.fromLTRB(wx - 0.6 * k, wy - 1.0 * k, wx + 2.2 * k, wy + 0.2 * k);
      } else {
        r = Rect.fromLTRB(wx - 0.75 * k, wy - 2.5 * k, wx + 0.75 * k, wy);
      }
      if (r.inflate(slack).contains(p)) return m;
    }
    return null;
  }

  bool _clickableAt(Offset p) => _soldierAt(p) != null || (_fantasy && _dragonAt(p) != null);

  bool _blocked(Offset global) {
    // when the content is hidden, its cards no longer block the scene
    for (final k in [if (!widget.cardsHidden) ...widget.blockers, _tabKey, _btnKey]) {
      final ro = k.currentContext?.findRenderObject();
      if (ro is RenderBox && ro.attached && ro.hasSize) {
        final r = ro.localToGlobal(Offset.zero) & ro.size;
        if (r.contains(global)) return true;
      }
    }
    return false;
  }

  void _shoot(Offset target) {
    if (_shots.length > 30) return;
    final flight = _flightFor((target - _origin).distance);
    _shots.add(_Shot(_origin, _v0For(target, flight), _now, flight, _weapon!));
  }

  void _onDown(PointerDownEvent e) {
    if (_blocked(e.position)) return;
    final p = e.localPosition;
    if (_weapon != null) {
      _shoot(p);
      return;
    }
    final a = _army;
    final s = _soldierAt(p);
    if (a != null && s != null) {
      if (s.downLeft > 0) {
        s.downLeft = math.min(s.downLeft, 0.35);
      } else if (s.banner) {
        a.cheer = _cheerLen;
      } else {
        s.react = 1;
      }
      return;
    }
    if (_fantasy) {
      final d = _dragonAt(p);
      if (d != null) {
        d.fire = 1;
        return;
      }
    }
    final b = _birdAt(p);
    if (b != null && !b.startled) {
      _startle(b);
      return;
    }
    final c = _cloudAt(p);
    if (c != null) {
      _held = c;
      c.held = true;
      _grabOffset = Offset(c.x, c.y) - p;
      _downPos = p;
      _moved = false;
      _lastMovePos = p;
      _lastMoveTime = e.timeStamp.inMicroseconds / 1e6;
      _throwVx = 0;
      setState(() {});
    }
  }

  void _onMove(PointerMoveEvent e) {
    final c = _held;
    if (c == null || e.kind == PointerDeviceKind.touch) return;
    final p = e.localPosition;
    if ((p - _downPos).distance > 6) _moved = true;
    final t = e.timeStamp.inMicroseconds / 1e6;
    final dtm = math.max(t - _lastMoveTime, 0.008);
    _throwVx = (p.dx - _lastMovePos.dx) / dtm;
    _lastMovePos = p;
    _lastMoveTime = t;
    final np = p + _grabOffset;
    c.x = np.dx;
    c.y = np.dy.clamp(30.0, _size.height * 0.6).toDouble();
  }

  void _release() {
    final c = _held;
    if (c == null) return;
    c.held = false;
    _held = null;
    if (!_moved) {
      c.puff = 1;
      c.rainUntil = _now + 2.5;
    } else {
      c.vx = _throwVx.clamp(-500.0, 500.0).toDouble();
    }
    setState(() {});
  }

  void _onHover(PointerHoverEvent e) {
    _aim = e.localPosition;
    final blocked = _blocked(e.position);
    _aimValid = !blocked;
    final click = !blocked && _clickableAt(_aim);
    final over = !blocked && !click && (_cloudAt(_aim) != null || _birdAt(_aim) != null);
    if (over != _hoverThing || click != _hoverClick) {
      setState(() {
        _hoverThing = over;
        _hoverClick = click;
      });
    }
  }

  // ------------------------------------------------------------------ UI
  Widget _cardsButton() {
    final hidden = widget.cardsHidden;
    final small = widget.smallToggle && !hidden;
    final label = hidden ? widget.showLabel : widget.hideLabel;
    return Positioned(
      top: 12,
      right: 16,
      child: Tooltip(
        message: small ? label : '',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: widget.onToggleCards,
            child: Container(
              key: _btnKey,
              padding: small ? const EdgeInsets.all(10) : const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Pb.surface.withOpacity(0.94),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Pb.border),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(AppColors.isDark ? 0.3 : 0.08), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: small ? 18 : 16, color: Pb.muted, semanticLabel: small ? label : null),
                  if (!small) ...[
                    const SizedBox(width: 6),
                    Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Pb.text)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _secretTab() {
    final showHandle = _tabHover || _drawerOpen || _armyHint;

    final handle = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _tabHover = true),
      onExit: (_) => setState(() => _tabHover = false),
      child: GestureDetector(
        onTap: () => setState(() {
          _drawerOpen = !_drawerOpen;
          if (!_drawerOpen) _weapon = null;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: showHandle ? 24 : 7,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Pb.text.withOpacity(showHandle ? 0.75 : 0.09),
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
          ),
          child: showHandle
              ? Icon(_drawerOpen ? Icons.chevron_left : Icons.chevron_right, size: 16, color: Pb.surface)
              : null,
        ),
      ),
    );

    Widget btn(_Weapon w, String label) {
      final sel = _weapon == w;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => setState(() => _weapon = sel ? null : w),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 62,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: sel ? Pb.primary.withOpacity(0.14) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: sel ? Pb.primary : Pb.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: 30, height: 30, child: CustomPaint(painter: _IconPainter(w, sel ? Pb.primary : Pb.text))),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: sel ? Pb.link : Pb.text)),
              ],
            ),
          ),
        ),
      );
    }

    final drawer = Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Pb.surface.withOpacity(0.96),
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
        border: Border.all(color: Pb.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(AppColors.isDark ? 0.3 : 0.08), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(_Weapon.bow, 'Arc'),
          const SizedBox(height: 6),
          btn(_Weapon.sling, 'Praștie'),
          const SizedBox(height: 8),
          Text('Ținte: $_hits', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Pb.text)),
          const SizedBox(height: 2),
          Text('Esc = stop', style: TextStyle(fontSize: 10.5, color: Pb.muted)),
        ],
      ),
    );

    return Positioned(
      left: 0,
      top: _size.height * 0.5,
      child: Container(
        key: _tabKey,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [if (_drawerOpen) drawer, handle],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _reduce = MediaQuery.of(context).disableAnimations;
    if (_ticker.isActive == _still || (_still && _clouds.isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncMotion());
    }
    final still = _still;
    DayNight.settle();
    final hidden = widget.cardsHidden;

    final MouseCursor cursor = _weapon != null
        ? SystemMouseCursors.precise
        : (_held != null
            ? SystemMouseCursors.grabbing
            : (_hoverClick ? SystemMouseCursors.click : (_hoverThing ? SystemMouseCursors.grab : MouseCursor.defer)));

    return LayoutBuilder(builder: (context, box) {
      _size = Size(box.maxWidth, box.maxHeight);
      return MouseRegion(
        cursor: cursor,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: still ? null : _onDown,
          onPointerMove: still ? null : _onMove,
          onPointerUp: still ? null : (_) => _release(),
          onPointerCancel: still ? null : (_) => _release(),
          onPointerHover: still ? null : _onHover,
          child: Stack(
            children: [
              Positioned.fill(child: RepaintBoundary(child: SkyBackdrop(sun: _sunNow))),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(child: CustomPaint(painter: _SkyPainter(this, Listenable.merge([_frame, SkyPictures.arrived, DayNight.night])))),
                ),
              ),
              // all that stands on the sky changes its colours together
              Positioned.fill(
                child: ThemeFade(
                  child: Stack(children: [
              // the whole page content sinks and fades out when hidden
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: hidden,
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeInOutCubic,
                    offset: hidden ? const Offset(0, 0.3) : Offset.zero,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOut,
                      opacity: hidden ? 0 : 1,
                      child: widget.child,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(child: CustomPaint(painter: _WeaponPainter(this, _fxFrame))),
                ),
              ),
              if (!still) _secretTab(),
              if (widget.onToggleCards != null) _cardsButton(),
                  ]),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// ============================================================================
// PAINTERS
// ============================================================================
class _SkyPainter extends CustomPainter {
  _SkyPainter(this.s, Listenable repaint) : super(repaint: repaint);
  final _HomeSkyState s;

  @override
  void paint(Canvas canvas, Size size) {
    final now = s._now;
    final fantasy = s._fantasy;

    final fade = s._still ? 1.0 : SkyPictures.fade;

    final night = DayNight.night.value; // 0 by day, 1 by night

    if (night < 1) {
      final calm = DayNight.calm && night > 0;
      paintSun(canvas, size, s._sunNow(), now, night: calm ? 0 : night, morning: DayNight.morning, fade: calm ? fade * (1 - night) : fade);
    }
    if (night > 0) {
      final stars = span(night, 0.6, 1);
      if (stars > 0) paintTwinkles(canvas, size, now, strength: stars);
      if (!s._still && night == 1) paintFallingStar(canvas, size, now);
      if (DayNight.calm && night < 1) {
        paintMoon(canvas, size, s._moon ?? risen, fade: fade * night);
      } else if (night > 0.42) {
        final morning = DayNight.morning;
        paintMoon(
          canvas,
          size,
          s._moon ?? risen,
          fade: fade * span(night, 0.42, 0.6),
          rise: night == 1 ? 1 : span(night, morning ? 0.5 : 0.42, 1),
          morning: morning,
        );
      }
    }

    final army = s._army;
    if (army != null) _paintArmy(canvas, s, army, night);
    if (!s._still) {
      if (night < 1) paintSeeds(canvas, size, now, strength: 1 - span(night, 0.1, 0.6));
      if (night > 0.5) paintFireflies(canvas, size, now, strength: span(night, 0.5, 1));
    }

    final clouds = SkyPictures.clouds;
    final cloudPaint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Colors.white.withOpacity((0.94 - 0.32 * night) * fade)
      ..colorFilter = night == 0 ? null : ColorFilter.mode(_cloudLight(night), BlendMode.modulate);

    for (final c in s._clouds) {
      final sc = c.scale * (1 + 0.15 * math.sin(c.puff * math.pi));
      final x = c.x;
      final y = c.y;
      if (now < c.rainUntil) {
        _softOval(
          canvas,
          Rect.fromCenter(center: Offset(x, y + 6 * sc), width: 210 * sc, height: 44 * sc),
          const Color(0xFF9FB4C4).withOpacity(0.28),
          refW: 210,
          refH: 44,
          sigma: 16,
        );
      }
      if (clouds == null) continue;
      final w = clouds.width.toDouble(), h = clouds.height / 3;
      canvas.drawImageRect(
        clouds,
        Rect.fromLTWH(0, h * c.shape, w, h),
        Rect.fromCenter(center: Offset(x, y), width: 345 * sc, height: 345 * sc * h / w),
        cloudPaint,
      );
    }

    final rain = Paint()
      ..color = const Color(0xFF7FB2D9).withOpacity(0.75 - 0.25 * night)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (final d in s._drops) {
      canvas.drawLine(Offset(d.x, d.y), Offset(d.x + 2, d.y - 8), rain);
    }

    final feathers = Color.lerp(const Color(0xFF486173), const Color(0xFFB3B9EA), night)!.withOpacity(0.78 - 0.23 * night);
    for (final b in s._birds) {
      // beats its wings for a while, then glides
      final force = b.startled ? 1.25 : 0.16 + 0.84 * (0.5 + 0.5 * math.sin(now * 0.7 + b.phase)).clamp(0.0, 1.0);
      paintBird(canvas, Offset(b.x, b.y), b.scale, now * (b.startled ? 17 : 7.5) + b.phase, force, feathers, left: b.vx < 0);
    }

    for (final d in s._dragons) {
      _paintDragon(canvas, d, now, night);
    }

    for (final f in s._feathers) {
      final k = ((now - f.born) / 1.8).clamp(0.0, 1.0).toDouble();
      canvas.save();
      canvas.translate(f.x, f.y);
      canvas.rotate(f.rot);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 7, height: 2.6),
        Paint()..color = (fantasy ? const Color(0xFF7A8C7E) : const Color(0xFF8A8F86)).withOpacity(1 - k),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) => false;

  /// White by day, blue by night, the colour of peaches when the sun is low.
  static Color _cloudLight(double night) {
    final evening = DayNight.calm ? 0.0 : math.sin(math.pi * ((night - 0.05) / 0.85).clamp(0.0, 1.0));
    return Color.lerp(Color.lerp(Colors.white, const Color(0xFF6A70AE), span(night, 0.3, 1)), const Color(0xFFFFB79A), 0.75 * evening)!;
  }
}

class _WeaponPainter extends CustomPainter {
  _WeaponPainter(this.s, Listenable repaint) : super(repaint: repaint);
  final _HomeSkyState s;

  @override
  void paint(Canvas canvas, Size size) {
    final now = s._now;

    for (final sp in s._sparks) {
      final k = ((now - sp.born) / 0.5).clamp(0.0, 1.0).toDouble();
      final paint = Paint()..color = sp.color.withOpacity(1 - k);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        canvas.drawCircle(sp.at + Offset(math.cos(a), math.sin(a)) * 18 * k, 2.5 * (1 - k) + 0.6, paint);
      }
    }

    for (final shot in s._shots) {
      if (shot.kind == _Weapon.bow) {
        final t = shot.landed ? shot.flight : now - shot.born;
        final fade = shot.landed ? (1 - (now - shot.landedAt) / 2.5).clamp(0.0, 1.0).toDouble() : 1.0;
        canvas.save();
        canvas.translate(shot.pos(t).dx, shot.pos(t).dy);
        canvas.rotate(shot.angle(t));
        _drawArrow(canvas, 30, fade);
        canvas.restore();
      } else if (!shot.landed) {
        canvas.drawCircle(shot.pos(now - shot.born), 4, Paint()..color = const Color(0xFF6B6255));
      }
    }

    final w = s._weapon;
    if (w == null) return;
    final o = s._origin;

    if (s._aimValid) {
      final flight = s._flightFor((s._aim - o).distance);
      final v0 = s._v0For(s._aim, flight);
      final dot = Paint()..color = Pb.text.withOpacity(0.25);
      for (var i = 1; i <= 12; i++) {
        final t = flight * i / 12;
        canvas.drawCircle(Offset(o.dx + v0.dx * t, o.dy + v0.dy * t + 0.5 * _HomeSkyState.g * t * t), 1.6, dot);
      }
    }

    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate(math.atan2(s._aim.dy - o.dy, s._aim.dx - o.dx));
    canvas.scale(1.4);
    if (w == _Weapon.bow) {
      _drawBow(canvas, Pb.text);
    } else {
      _drawSling(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WeaponPainter old) => false;
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.kind, this.color);
  final _Weapon kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-math.pi / 4);
    canvas.scale(0.5);
    if (kind == _Weapon.bow) {
      _drawBow(canvas, color);
    } else {
      _drawSling(canvas);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _IconPainter old) => old.kind != kind || old.color != color;
}

// ============================================================================
// DRAGON
// ============================================================================
/// Where the fire comes out, in units of the 3D world (it is drawn flying left).
const Offset _mouth = Offset(-2.05, -1.35);

void _paintDragon(Canvas canvas, _Dragon d, double now, double night) {
  final k = 27 * d.scale;
  canvas.save();
  canvas.translate(d.x, d.y);
  canvas.scale(d.vx < 0 ? 1 : -1, 1);
  canvas.save();
  canvas.translate(0, 1.5 * k); // from the feet to the middle of the body
  // its wings beat twice in a round
  d.look.paint(canvas, Act.walk, now * (d.fleeing ? 1.05 : 0.55) + d.phase, k, _figure(night, 0.34));
  canvas.restore();
  if (d.fire > 0) {
    final reach = math.min(1.0, (1 - d.fire) * 3 + 0.2);
    for (var i = 0; i < 9; i++) {
      final q = i / 8;
      final col = q < 0.35
          ? Color.lerp(const Color(0xFFFFF0A8), const Color(0xFFF7B955), q / 0.35)!
          : Color.lerp(const Color(0xFFF7B955), const Color(0xFFD9573A), (q - 0.35) / 0.65)!;
      paintGlow(
        canvas,
        Offset(_mouth.dx * k - 74 * q * reach * d.scale, (_mouth.dy + 1.5) * k + (8 * q * q + math.sin(now * 20 + i) * 1.2) * d.scale),
        (7 + 17 * q) * d.scale,
        col.withOpacity(d.fire * (1 - q * 0.6)),
      );
    }
  }
  canvas.restore();
}

/// The figures are seen through the air of the landscape: [air] of its colours.
Paint _figure(double night, double air) => Paint()
  ..filterQuality = FilterQuality.medium
  ..colorFilter = hillAir(night, air);

// ============================================================================
// ARMIES
// ============================================================================
void _paintArmy(Canvas canvas, _HomeSkyState s, _Army a, double night) {
  final k = s._unit, size = s._size;
  final order = [...a.members]..sort((p, q) => p.lane.compareTo(q.lane));
  final paint = _figure(night, 0.26 + 0.24 * night);
  final flag = Cast.unit(_musters[a.company]!.flag);

  for (final m in order) {
    final wx = s._xOf(a, m);
    if (wx < -160 || wx > size.width + 160) continue;
    final wy = s._groundAt(wx) + m.lane * s._armyScale;
    final isDown = m.downLeft > 0;
    // down for a while, then up again
    final fall = isDown
        ? math.min(1.0, (m.downFor - m.downLeft) / (m.rides ? 0.22 : 0.45)) * math.min(1.0, m.downLeft / 0.45)
        : 0.0;

    _softOval(
      canvas,
      Rect.fromCenter(center: Offset(wx + (m.rides ? 0 : 0.8 * fall * k), wy + 1), width: (m.rides ? 2.7 : 1.3 + 0.9 * fall) * k, height: 0.30 * k),
      Color.lerp(const Color(0xFF1E3A22), Colors.black, night)!.withOpacity(0.24 + 0.08 * night),
      refW: 62,
      refH: 6,
      sigma: 3,
    );

    // each of them a moment before or after the others
    final cheers = a.cheer > 0.45 * m.seed && a.cheer < _HomeSkyState._cheerLen - 0.35 * m.seed;
    final act = m.react > 0 || cheers
        ? Act.cheer
        : m.guard > 0.3 * m.seed
            ? Act.guard
            : (m.lag == 0 && s._armyRaise > 0.15 + 0.7 * m.seed ? Act.point : Act.walk);
    final step = m.walk * _HomeSkyState._armySpeed / (m.look.stride * k) + m.seed;
    final hop = cheers ? math.sin(a.t * 13 + m.seed * 6).abs() * 0.16 * k : math.sin(m.react * math.pi) * 0.2 * k;

    canvas.save();
    canvas.translate(wx, wy);
    if (m.rides) {
      // the horse rears
      final rear = math.max(fall, cheers ? 0.35 * math.sin(a.t * 5 + m.seed * 6).abs() : 0.6 * math.sin(m.react * math.pi));
      if (rear > 0) {
        canvas.translate(0.95 * k, 0);
        canvas.rotate(0.42 * rear);
        canvas.translate(-0.95 * k, 0);
      }
    } else {
      canvas.translate(0, -hop);
    }
    if (m.banner && flag != null && fall < 0.5) {
      canvas.save();
      canvas.translate((m.rides ? 0.65 : 0.35) * k, (m.rides ? -1.35 : -0.1) * k);
      flag.paint(canvas, Act.walk, a.t * 0.8, k, paint);
      canvas.restore();
    }
    if (!m.rides && isDown) {
      m.look.paint(canvas, Act.fall, fall, k, paint, once: true);
    } else {
      m.look.paint(canvas, act, step, k, paint);
    }
    canvas.restore();
  }
}

// A blurred oval (a shadow on the ground, the mist under an army) is blurred
// once into an image and then only stretched and tinted: a blur on every frame,
// for every soldier, is what the scene spent most of its time on.
final Map<(double, double, double), ui.Image> _softOvals = {};

void _softOval(Canvas canvas, Rect oval, Color color, {required double refW, required double refH, required double sigma}) {
  final m = sigma * 3; // how far the blur reaches past the oval
  final img = _softOvals[(refW, refH, sigma)] ??= () {
    final rec = ui.PictureRecorder();
    Canvas(rec).drawOval(
      Rect.fromLTWH(m, m, refW, refH),
      Paint()
        ..color = Colors.white
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
    );
    return rec.endRecording().toImageSync((refW + 2 * m).ceil(), (refH + 2 * m).ceil());
  }();
  final kx = oval.width / refW, ky = oval.height / refH;
  canvas.drawImageRect(
    img,
    Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
    Rect.fromLTRB(oval.left - m * kx, oval.top - m * ky, oval.right + m * kx, oval.bottom + m * ky),
    Paint()
      ..filterQuality = FilterQuality.low
      ..colorFilter = ColorFilter.mode(color, BlendMode.srcIn),
  );
}

void _drawArrow(Canvas c, double len, double opacity) {
  final shaft = Paint()
    ..color = const Color(0xFF6E5A45).withOpacity(opacity)
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;
  c.drawLine(Offset(-len, 0), Offset.zero, shaft);
  final head = Path()
    ..moveTo(0, 0)
    ..lineTo(-8, -4)
    ..lineTo(-8, 4)
    ..close();
  c.drawPath(head, Paint()..color = const Color(0xFF4A4A4A).withOpacity(opacity));
  final fletch = Paint()
    ..color = const Color(0xFFC0564B).withOpacity(opacity)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  c.drawLine(Offset(-len, 0), Offset(-len - 5, -4), fletch);
  c.drawLine(Offset(-len, 0), Offset(-len - 5, 4), fletch);
  c.drawLine(Offset(-len + 4, 0), Offset(-len - 1, -4), fletch);
  c.drawLine(Offset(-len + 4, 0), Offset(-len - 1, 4), fletch);
}

void _drawBow(Canvas c, Color stringColor) {
  final wood = Paint()
    ..color = const Color(0xFF8B5E3C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.2
    ..strokeCap = StrokeCap.round;
  final string = Paint()
    ..color = stringColor.withOpacity(0.7)
    ..strokeWidth = 1.1;
  final bow = Path()
    ..moveTo(-4, -26)
    ..quadraticBezierTo(18, 0, -4, 26);
  c.drawPath(bow, wood);
  c.drawLine(const Offset(-4, -26), const Offset(-12, 0), string);
  c.drawLine(const Offset(-12, 0), const Offset(-4, 26), string);
  c.save();
  c.translate(26, 0);
  _drawArrow(c, 38, 1);
  c.restore();
}

void _drawSling(Canvas c) {
  final wood = Paint()
    ..color = const Color(0xFF8B5E3C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.4
    ..strokeCap = StrokeCap.round;
  c.drawLine(const Offset(-24, 0), Offset.zero, wood);
  c.drawLine(Offset.zero, const Offset(12, -11), wood);
  c.drawLine(Offset.zero, const Offset(12, 11), wood);
  final band = Paint()
    ..color = const Color(0xFFB04A3A)
    ..strokeWidth = 1.6
    ..style = PaintingStyle.stroke;
  final p = Path()
    ..moveTo(12, -11)
    ..lineTo(-6, 0)
    ..lineTo(12, 11);
  c.drawPath(p, band);
  c.drawCircle(const Offset(-6, 0), 3.5, Paint()..color = const Color(0xFF6B6255));
}