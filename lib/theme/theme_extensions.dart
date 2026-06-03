import 'dart:ui';

import 'package:flutter/material.dart';

class Shell extends ThemeExtension<Shell> {
  final Color color;

  const Shell({required this.color});

  @override
  Shell copyWith({
    Color? color,
  }) {
    return Shell(
      color: color ?? this.color,
    );
  }

  @override
  Shell lerp(Shell? other, double t) {
    if (other == null) return this;
    return Shell(
      color: Color.lerp(color, other.color, t) ?? color,
    );
  }
}

class Accent extends ThemeExtension<Accent> {
  final Color color;

  const Accent({required this.color});

  @override
  Accent copyWith({
    Color? color,
  }) {
    return Accent(
      color: color ?? this.color,
    );
  }

  @override
  Accent lerp(Accent? other, double t) {
    if (other == null) return this;
    return Accent(
      color: Color.lerp(color, other.color, t) ?? color,
    );
  }
}

class TitleBar extends ThemeExtension<TitleBar> {
  final double height;

  const TitleBar({required this.height});

  @override
  TitleBar copyWith({
    double? height,
  }) {
    return TitleBar(
      height: height ?? this.height,
    );
  }

  @override
  TitleBar lerp(TitleBar? other, double t) {
    if (other == null) return this;
    return TitleBar(
      height: lerpDouble(height, other.height, t) ?? height,
    );
  }
}

class SiloTables extends ThemeExtension<SiloTables> {
  final Color alternatingColor;
  const SiloTables({required this.alternatingColor});

  @override
  SiloTables copyWith({
    Color? alternatingColor,
  }) {
    return SiloTables(
      alternatingColor: alternatingColor ?? this.alternatingColor,
    );
  }

  @override
  SiloTables lerp(SiloTables? other, double t) {
    if (other == null) return this;
    return SiloTables(
      alternatingColor: Color.lerp(alternatingColor, other.alternatingColor, t) ?? alternatingColor,
    );
  }
}
