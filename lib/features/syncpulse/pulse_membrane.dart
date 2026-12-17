import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Cross section of the liquid orb, in resting radii and seconds.
/// The shell and beads exchange impulses at a fixed 90 Hz.
class PulseMembrane {
  static const _n = 128, _mask = _n - 1, _tau = math.pi * 2, _dt = 1 / 90;
  static const _count = 480;
  final _height = Float32List(_n), _velocity = Float32List(_n);
  final _grid = Int32List(26 * 26), _next = Int32List(_count);
  final _beads = Float32List(_count * 5), _trails = Float32List(_count * 4);
  final _edge = List<Offset>.generate(
      _n, (i) => Offset(math.cos(i * _tau / _n), math.sin(i * _tau / _n)));
  double _time = 0, _lastEnergy = 0, _elapsed = 0;

  PulseMembrane() {
    for (int j = 0; j < _count; j++) {
      final i = j * 5,
          angle = j * 2.39996323,
          r = .98 * math.sqrt((j + .5) / _count);
      _beads[i] = math.cos(angle) * r;
      _beads[i + 1] = math.sin(angle) * r;
      _beads[i + 2] = .45 * math.cos(angle * 7) - .65 * _beads[i + 1];
      _beads[i + 3] = .45 * math.sin(angle * 7) + .65 * _beads[i];
    }
  }
  int _index(double x, double y) =>
      (math.atan2(y, x) * _n / _tau).round() & _mask;
  double displacement(double x, double y) => _height[_index(x, y)];
  double _bound(double v, double b) => v.clamp(-b, b).toDouble();
  void _kick(int k, double impulse, int width) {
    for (int j = -width; j <= width; j++) {
      final q = (k + j) & _mask;
      final weight = .5 + .5 * math.cos(math.pi * j / width);
      _velocity[q] = _bound(_velocity[q] + impulse * weight, 3.5);
    }
  }

  void stir(double x, double y, double force) {
    final r = math.sqrt(x * x + y * y);
    if (r > .28) {
      _kick(_index(x, y), -force * (.6 + math.min(1.0, r)), 13);
    } else {
      for (int j = 0; j < _n; j += 32) {
        _kick(j, force * .51, 17);
      }
    }
    final p = _beads;
    for (int i = 0; i < p.length; i += 5) {
      final dx = p[i] - x, dy = p[i + 1] - y, d2 = dx * dx + dy * dy;
      final strength = force * math.exp(-3.8 * d2) / math.sqrt(.018 + d2);
      p[i + 2] = _bound(p[i + 2] + strength * dx * 1.65, 4);
      p[i + 3] = _bound(p[i + 3] + strength * dy * 1.65, 4);
    }
  }

  void advance(double dt, double rate, double energy) {
    _elapsed += math.min(dt, .05);
    while (_elapsed >= _dt) {
      _tick(rate, energy);
      _elapsed -= _dt;
    }
  }

  void _tick(double rate, double energy) {
    _time += _dt * rate;
    final t = _time, h = _height, v = _velocity, p = _beads;
    final attack = math.max(0.0, energy - _lastEnergy);
    _lastEnergy = energy;
    double area = 0;
    for (final d in h) {
      area += (1 + d) * (1 + d);
    }
    final pressure = (1 - area / _n) * 290;
    for (int i = 0; i < _n; i++) {
      final curvature = h[(i + 1) & _mask] + h[(i - 1) & _mask] - 2 * h[i];
      v[i] += _dt * (1890 * curvature - 36 * h[i] - 4.3 * v[i] + pressure);
    }
    for (int i = 0; i < _n; i++) {
      final next = h[i] + _dt * v[i];
      h[i] = _bound(next, .115);
      if (next.abs() > .115) {
        v[i] *= -.22;
      }
    }

    // Local pressure and viscosity. Scatter each pair's momentum once.
    _grid.fillRange(0, _grid.length, -1);
    for (int i = 0; i < p.length; i += 5) {
      final x = p[i], y = p[i + 1];
      final cell = (x * 10 + 12).floor() + 26 * (y * 10 + 12).floor();
      for (int row = cell - 26; row <= cell + 26; row += 26) {
        for (int col = row - 1; col <= row + 1; col++) {
          for (int j = _grid[col]; j >= 0; j = _next[j ~/ 5]) {
            final dx = x - p[j], dy = y - p[j + 1], d2 = dx * dx + dy * dy;
            if (d2 >= .009025 || d2 == 0) continue;
            final d = math.sqrt(d2), w = 1 - d / .095;
            final push = _dt * 56 * w * w / d, viscosity = .045 * w;
            final fx = dx * push + (p[j + 2] - p[i + 2]) * viscosity,
                fy = dy * push + (p[j + 3] - p[i + 3]) * viscosity;
            p[i + 2] += fx;
            p[i + 3] += fy;
            p[j + 2] -= fx;
            p[j + 3] -= fy;
          }
        }
      }
      _next[i ~/ 5] = _grid[cell];
      _grid[cell] = i;
    }
    final intensity = .86 + .28 * rate + energy * .68,
        a = math.cos(t * 1.42),
        b = math.sin(t * 1.42);
    for (int i = 0; i < p.length; i += 5) {
      double x = p[i], y = p[i + 1], vx = p[i + 2], vy = p[i + 3];
      final u = intensity *
          (-.64 * y + .87 * math.sin(3.7 * y + t) + .71 * (a * x + b * y));
      final w = intensity *
          (.64 * x + .87 * math.cos(3.7 * x - t * .79) + .71 * (b * x - a * y));
      final confinement = math.max(0.0, x * x + y * y - .77) * 24;
      vx = _bound(
          vx + _dt * (3.1 * (u - vx) - confinement * x) + attack * 1.9 * x, 4);
      vy = _bound(
          vy + _dt * (3.1 * (w - vy) - confinement * y) + attack * 1.9 * y, 4);
      x += _dt * vx;
      y += _dt * vy;
      final rr = x * x + y * y;
      if (rr > .64) {
        final k = _index(x, y), r = math.sqrt(rr), wall = 1 + h[k] - .012;
        if (r > wall) {
          final nx = x / r, ny = y / r;
          final slope = (h[(k + 1) & _mask] - h[(k - 1) & _mask]) *
              _n /
              (2 * _tau * wall);
          final normal = 1 / math.sqrt(1 + slope * slope);
          final ax = (nx + slope * ny) * normal,
              ay = (ny - slope * nx) * normal;
          final relative = vx * ax + vy * ay - v[k] * normal;
          if (relative > 0) {
            final impulse = 1.58 * relative / (1 + .034 * normal * normal);
            vx -= ax * impulse;
            vy -= ay * impulse;
            _kick(k, .034 * impulse * normal, 6);
          }
          x = nx * wall;
          y = ny * wall;
        }
      }
      p[i] = x;
      p[i + 1] = y;
      p[i + 2] = vx;
      p[i + 3] = vy;
    }
  }

  final _modes = Float32List(16);
  // Low-frequency contour components drive refraction and surface normals.
  void writeOptics(FragmentShader material) {
    _modes.fillRange(0, 16, 0);
    for (int i = 0; i < _n; i++) {
      final x = _edge[i].dx, y = _edge[i].dy, w = 2 * _height[i] / _n;
      double re = x, im = y;
      for (int j = 0; j < 8; j++) {
        final k = j + (j >= 4 ? 4 : 0);
        _modes[k] += w * re;
        _modes[k + 4] += w * im;
        final u = re * x - im * y;
        im = re * y + im * x;
        re = u;
      }
    }
    for (int i = 0; i < 16; i++) {
      material.setFloat(i + 4, _modes[i]);
    }
  }

  void drawBubbles(Canvas canvas) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .31;
    for (int j = 0; j < _count; j++) {
      final i = j * 5;
      final x = _beads[i], y = _beads[i + 1];
      final size = ((j * .718032) % 1);
      final center = Offset(x * 82, y * 82);
      final r = .17 + .98 * math.pow(size, 13).toDouble();
      paint.color = const Color(0x84bcfff3);
      canvas.drawCircle(center, r, paint);
      if (r > .54) {
        paint.color = const Color(0xdde5fffe);
        canvas.drawCircle(center - Offset(r * .37, r * .35), r * .2, paint);
      }
    }
  }

  Path outline(double radius) {
    final path = Path();
    for (int i = 0; i < _n; i++) {
      final point = _edge[i] * (radius * (1 + _height[i]));
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  void draw(Canvas canvas, double radius) {
    for (int j = 0; j < _count; j++) {
      final i = j * 5, k = j * 4, p = _beads;
      _trails[k] = radius * p[i];
      _trails[k + 1] = radius * p[i + 1];
      _trails[k + 2] = radius * (p[i] - .018 * p[i + 2]);
      _trails[k + 3] = radius * (p[i + 1] - .018 * p[i + 3]);
    }
    canvas.drawRawPoints(
        PointMode.lines,
        _trails,
        Paint()
          ..strokeWidth = .78
          ..strokeCap = StrokeCap.round
          ..color = const Color(0x8664ffef)
          ..blendMode = BlendMode.plus);
  }
}
