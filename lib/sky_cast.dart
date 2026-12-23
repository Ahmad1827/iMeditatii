import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

// =============================================================================
// THE CAST OF THE LANDSCAPE
//   Knights, vikings, rangers, wizards, their flags and the dragons: 3D models
//   rendered frame by frame (tool/characters), one small atlas for each, loaded
//   when it is about to come on the scene. A figure costs one image copy.
// =============================================================================

/// The rows of an atlas: what a figure does. All but the last go on walking.
enum Act { walk, point, cheer, guard, fall }

class CastUnit {
  CastUnit._(this.name, this.px, this.stride, this.rows);

  final String name;

  /// Pixels of the atlas in a unit of the 3D world (a figure is about 2.5 tall).
  final double px;

  /// How far a whole walking cycle goes, in the same units.
  final double stride;
  final List<List<List<double>>> rows;
  ui.Image? _image;

  bool get ready => _image != null;

  /// Draws a frame with the feet at the origin, a unit [k] pixels long. [t] is how
  /// far the movement is (its whole part doesn't count, unless [once]).
  void paint(Canvas canvas, Act act, double t, double k, Paint paint, {bool once = false}) {
    final image = _image;
    if (image == null) return;
    final row = rows[math.min(act.index, rows.length - 1)];
    final i = once ? (t.clamp(0.0, 1.0) * (row.length - 1)).round() : ((t - t.floorToDouble()) * row.length).floor() % row.length;
    final f = row[i], s = k / px;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(f[0], f[1], f[2], f[3]),
      Rect.fromLTWH(f[4] * s, f[5] * s, f[2] * s, f[3] * s),
      paint,
    );
  }
}

class Cast {
  static const String _folder = 'assets/images/cast';

  static Map<String, CastUnit>? _units;
  static Future<void>? _listing;
  static final Set<String> _asked = {};

  static CastUnit? unit(String name) => _units?[name];

  /// Whether all of these can be drawn; the ones that can't are sent for.
  static bool ready(Iterable<String> names) {
    if (_units == null) {
      _listing ??= _list();
      return false;
    }
    var all = true;
    for (final n in names) {
      final u = _units![n];
      if (u == null || u.ready) continue;
      all = false;
      if (_asked.add(n)) _load(u);
    }
    return all;
  }

  static Future<void> _list() async {
    try {
      final all = jsonDecode(await rootBundle.loadString('$_folder/cast.json')) as Map<String, dynamic>;
      _units = {
        for (final e in all.entries)
          e.key: CastUnit._(
            e.key,
            (e.value['px'] as num).toDouble(),
            (e.value['stride'] as num).toDouble(),
            [
              for (final row in e.value['rows'] as List)
                [
                  for (final f in row as List) [for (final v in f as List) (v as num).toDouble()],
                ],
            ],
          ),
      };
    } catch (e) {
      debugPrint('iMeditatii: nu găsesc $_folder/cast.json (verifică pubspec.yaml): $e');
    }
  }

  static void _load(CastUnit u) {
    final stream = AssetImage('$_folder/${u.name}.webp').resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      u._image = info.image.clone();
      info.dispose();
      stream.removeListener(listener);
    }, onError: (e, _) {
      stream.removeListener(listener);
      debugPrint('iMeditatii: nu găsesc ${u.name}.webp: $e');
    });
    stream.addListener(listener);
  }
}
