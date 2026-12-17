import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode, FragmentShader;

import 'package:flutter/material.dart';

import 'pulse_membrane.dart';

enum PulseMotion { idle, listening, thinking, speaking }

/// Tracers ride three tilted currents. Keep the buffers alive across repaints.
class PulseParticles {
  final shell = PulseMembrane();
  static const _cells = 96, _groups = 9;
  final _grid = Float32List(_cells * 3 * 5);
  final _count = 480;
  late final _seeds = Float32List(_groups * _count * 5);
  late final _dots = Float32List(_count * 2);
  double _last = 0, _phase = 0, _speed = 1, _pressure = 0, _kick = 0;
  PulseParticles() {
    final random = math.Random(837);
    for (int i = 0; i < _seeds.length; i += 5) {
      _seeds[i] = random.nextDouble() * _cells;
      _seeds[i + 1] = (.64 + random.nextDouble() * .66) * (i % 3 == 1 ? -1 : 1);
      _seeds[i + 2] = (random.nextDouble() - .5) * (i % 7 == 0 ? 3.1 : 1);
      _seeds[i + 3] = random.nextDouble();
      _seeds[i + 4] = random.nextDouble() * math.pi * 2;
    }
  }
  void stir(Offset point, double size, double force) {
    _kick = math.min(1, _kick + force);
    shell.stir(2 * point.dx / size - 1, 2 * point.dy / size - 1, force);
  }

  double microphone = 0;
  void _advance(double clock, PulseMotion mode) {
    final dt = math.min(.05, (clock - _last + 1) % 1 * 2.4);
    _last = clock;
    final target = switch (mode) {
      PulseMotion.idle => 1.0,
      PulseMotion.listening => 1.08 + microphone * 1.8,
      PulseMotion.thinking => 2.5,
      PulseMotion.speaking => 1.96 + .39 * math.sin(_phase * 6),
    };
    _kick *= math.exp(-3.2 * dt);
    _speed += (target + _kick - _speed) * (1 - math.exp(-dt * 4));
    _pressure +=
        ((_speed - 1) * .48 + _kick - _pressure) * (1 - math.exp(-dt * 9));
    final step = dt * _speed;
    _phase += step;
    final energy = mode == PulseMotion.listening
        ? microphone
        : mode == PulseMotion.speaking
            ? 0.45 + .26 * math.sin(6 * _phase) + .14 * math.sin(11 * _phase)
            : 0.0;
    _energy = energy;
    shell.advance(dt, _speed, energy);
    _travel = step;
  }

  double _travel = 0, _energy = 0;
  void _draw(Canvas canvas, bool small) {
    final step = _travel;
    final grid = _grid;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .39
      ..blendMode = BlendMode.plus;
    final strand = Path();
    const colors = [Color(0x2a19ecc4), Color(0x2449e7ff), Color(0x213ff9a8)];
    for (int layer = 0; layer < 3; layer++) {
      final shift = _phase * (layer == 1 ? -.7 : .54) + layer * 2.25;
      final tilt = const [-.37, .33, -.97][layer] + .21 * math.sin(shift * .73);
      final c = math.cos(tilt), s = math.sin(tilt);
      final r = (84 + 1.8 * math.sin(_phase * 1.31) + _pressure * 2) *
          (1 - layer * .072);
      for (int i = 0; i < _cells; i++) {
        final k = (layer * _cells + i) * 5;
        final angle = math.pi * 2 * i / _cells;
        final wave = math.sin(2 * angle + shift) * .31 +
            .14 * math.sin(3 * angle - .77 * shift) +
            .066 * math.sin(5 * angle - _phase + layer);
        final latitude = wave * (.91 + _pressure * .52) +
            .17 * math.sin(shift * .61 + layer);
        final x = math.sin(angle) * math.cos(latitude), y = math.sin(latitude);
        final px = c * x - s * y, py = s * x + c * y;
        final distance = r * (1 + shell.displacement(px, py) * (x * x + y * y));
        grid[k] = px * distance;
        grid[k + 1] = py * distance;
        grid[k + 2] = math.cos(angle) * math.cos(latitude);
        final width = (.17 + .12 * math.sin(3 * angle + shift * 1.25)) *
            (1 + _pressure * .48) *
            r;
        final dx = -math.sin(angle) * y * width,
            dy = math.cos(latitude) * width;
        grid[k + 3] = c * dx - s * dy;
        grid[k + 4] = s * dx + c * dy;
      }
      line.color = colors[layer];
      for (int j = -5; j <= 5; j++) {
        strand.reset();
        for (int i = 0; i < _cells; i++) {
          final k = (layer * _cells + i) * 5;
          final x = grid[k] + grid[k + 3] * j / 10,
              y = grid[k + 1] + grid[k + 4] * j / 10;
          if (i == 0) {
            strand.moveTo(x, y);
          } else {
            strand.lineTo(x, y);
          }
        }
        strand.close();
        canvas.drawPath(strand, line);
      }
    }
    const palette = [
      Color(0x7823ffbc),
      Color(0x772ed8ff),
      Color(0x6230fba1),
      Color(0x68acfff2),
      Color(0x82d1ffff),
      Color(0x70bdfff3),
      Color(0x8629ffdf),
      Color(0x8338eaff),
      Color(0x7a2feaa8),
    ];
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus;
    final count = small ? 300 : _count;
    final p = _seeds;
    for (int group = 0; group < _groups; group++) {
      final layer = group % 3;
      for (int j = 0; j < count; j++) {
        final i = (group * _count + j) * 5;
        final a = (p[i] +
                step *
                    6.9 *
                    p[i + 1] *
                    (1 +
                        .19 *
                            math.cos(
                              math.pi * 2 * p[i] / _cells + _phase * .55,
                            )) +
                _cells) %
            _cells;
        p[i] = a;
        final idx = a.floor(), f = a - idx;
        final k = (layer * _cells + idx) * 5,
            next = (layer * _cells + (idx + 1) % _cells) * 5;
        final roll = p[i + 4] + _phase * .89;
        final off = p[i + 2] + .1 * math.sin(roll);
        final depth = grid[k + 2];
        final scatter =
            (i % 7 == 0 ? 17.3 : 2.4) * p[i + 3] * (1.0 + .35 * depth);
        _dots[2 * j] = grid[k] +
            f * (grid[next] - grid[k]) +
            grid[k + 3] * off +
            math.cos(roll) * scatter;
        _dots[2 * j + 1] = grid[k + 1] +
            f * (grid[next + 1] - grid[k + 1]) +
            grid[k + 4] * off +
            math.sin(roll) * scatter;
      }
      final points = count == _count
          ? _dots
          : Float32List.sublistView(_dots, 0, 2 * count);
      paint
        ..strokeWidth = group < 3
            ? 1.5
            : group < 6
                ? 1.08
                : .87
        ..color = palette[group];
      canvas.drawRawPoints(PointMode.points, points, paint);
      if (group < 3) {
        paint
          ..strokeWidth = 4
          ..color = palette[group].withAlpha(20);
        canvas.drawRawPoints(PointMode.points, points, paint);
      }
    }
  }
}

class PulseParticlePainter extends CustomPainter {
  final Animation<double> clock;
  final PulseMotion motion;
  final PulseParticles field;
  final FragmentShader? glass;
  PulseParticlePainter(this.clock, this.motion, this.field, this.glass)
      : super(repaint: clock);
  static const rect = Rect.fromLTRB(-95, -95, 95, 95);
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    canvas.save();
    canvas.translate(r, r);
    canvas.scale(r / 100);
    field._advance(clock.value, motion);
    final surface = field.shell.outline(89);
    final paint = Paint()
      ..color = const Color(0x551fdbc2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11);
    final material = glass;
    if (material != null) {
      canvas.drawOval(const Rect.fromLTWH(-71, 79, 142, 17),
          paint..color = const Color(0x5a008f72));
      canvas.save();
      canvas.translate(-100, -100);
      material
        ..setFloat(0, 200)
        ..setFloat(1, field._phase)
        ..setFloat(2, field._energy)
        ..setFloat(3, .62);
      field.shell.writeOptics(material);
      canvas.drawRect(
          const Rect.fromLTWH(0, 0, 200, 200), Paint()..shader = material);
      canvas.restore();
      canvas.clipPath(surface);
      field.shell.drawBubbles(canvas);
      canvas.restore();
      return;
    }
    canvas.drawCircle(const Offset(0, 6), 89, paint);
    paint
      ..maskFilter = null
      ..shader = const RadialGradient(
        radius: .51,
        colors: [
          Color(0xff002329),
          Color(0xff024342),
          Color(0xff007066),
          Color(0xff9affed),
        ],
        stops: [0, .67, .93, 1],
      ).createShader(rect);
    canvas.drawPath(surface, paint);
    canvas.save();
    canvas.clipPath(surface);
    paint.shader = const RadialGradient(
      center: Alignment(-.3, -.88),
      radius: .53,
      colors: [Color(0xd397fff0), Color(0x6d10b69f), Color(0x000ab7ab)],
    ).createShader(rect);
    canvas.drawPath(surface, paint);
    paint.shader = const RadialGradient(
      center: Alignment(-.18, .98),
      radius: .44,
      colors: [Color(0xde50ffd6), Color(0x0000dd99)],
    ).createShader(rect);
    canvas.drawPath(surface, paint);
    field._draw(canvas, size.width < 140);
    field.shell.draw(canvas, 89);
    paint
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..color = const Color(0x594cffe1);
    canvas.drawPath(surface, paint);
    canvas.restore();
    paint
      ..shader = null
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white60;
    canvas.drawPath(surface, paint);
    canvas.scale(.934);
    paint.shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          Colors.transparent,
          Colors.transparent,
          Colors.white60
        ]).createShader(rect);
    canvas.drawPath(surface, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PulseParticlePainter old) =>
      clock != old.clock ||
      motion != old.motion ||
      field != old.field ||
      glass != old.glass;
}
