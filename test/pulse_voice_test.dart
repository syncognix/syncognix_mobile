import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:syncognix_mobile/features/syncpulse/pulse_voice.dart';

void main() {
  test('the microphone envelope uses mono PCM16 with bounded gain', () {
    expect(microphoneLevel(Uint8List(1920)), 0);
    expect(microphoneLevel(Uint8List(1)), 0);
    expect(microphoneLevel(Uint8List.fromList([0, 8, 0, 248])), .5);
    expect(microphoneLevel(Uint8List.fromList([0, 128, 255, 127])), 1);
  });
  test('voice playback can start before the last MP3 chunk arrives', () async {
    final response = await PulseReply(() async => Stream.fromIterable([
          [1, 2],
          [3]
        ])).request();
    expect(response.contentType, 'audio/mpeg');
    expect(response.rangeRequestsSupported, false);
    expect(await response.stream.first, [1, 2]);
  });
}
