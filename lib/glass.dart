import 'package:flutter/material.dart';

import 'home_kit.dart';

/// A card over the sky, the same as the home cards ([HomeDeco]), with what is
/// inside cut to its corners. [dense] and [frost] are kept so the screens that
/// pass them still compile; they no longer change anything.
class GlassBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final bool dense;
  final bool frost;

  const GlassBox({super.key, required this.child, this.radius = HomeCard.radius, this.padding, this.dense = false, this.frost = true});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: HomeDeco(radius: radius),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: padding == null ? child : Padding(padding: padding!, child: child),
        ),
      );
}
