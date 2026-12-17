import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncognix_mobile/features/syncpulse/pulse_particles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('SyncPulse material loads and paints a translucent-edged orb', () async {
    final program =
        await ui.FragmentProgram.fromAsset('shaders/syncpulse.frag');
    final shader = program.fragmentShader();
    final clock = AnimationController(vsync: const TestVSync())..value = .3;
    final field = PulseParticles();
    field.stir(const Offset(153, 40), 200, 1.2);
    final recorder = ui.PictureRecorder();
    final painter =
        PulseParticlePainter(clock, PulseMotion.speaking, field, shader);
    painter.paint(Canvas(recorder), const Size.square(200));
    final picture = recorder.endRecording();
    final image = await picture.toImage(200, 200);
    final pixels = (await image.toByteData())!;
    expect(pixels.getUint8(3), lessThan(5));
    expect(pixels.getUint8((100 * 200 + 100) * 4 + 3), greaterThan(248));
    image.dispose();
    picture.dispose();
    shader.dispose();
    clock.dispose();
  });
}
