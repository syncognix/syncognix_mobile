import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

double microphoneLevel(Uint8List frame) {
  final bytes = ByteData.sublistView(frame);
  var energy = 0.0;
  final n = frame.length ~/ 2;
  if (n == 0) return 0;
  for (var i = 0; i < n; i++) {
    final sample = bytes.getInt16(i * 2, Endian.little) / 32768;
    energy += sample * sample;
  }
  return math.min(1, math.sqrt(energy / n) * 8);
}

class VoiceFailure implements Exception {
  const VoiceFailure(this.message);
  final String message;
}

/// One user utterance. Never forward audio before permission or after cancellation.
class PulseTurn {
  final _recorder = AudioRecorder();
  final _opening = BytesBuilder();
  bool _connected = false;
  void _send(Uint8List frame) {
    _socket!.sink.add(jsonEncode({
      'message_type': 'input_audio_chunk',
      'audio_base_64': base64Encode(frame),
      'sample_rate': 16000
    }));
  }

  final _result = Completer<String>();
  WebSocketChannel? _socket;
  StreamSubscription<dynamic>? _events;
  StreamSubscription<Uint8List>? _audio;
  Timer? _timer, _limit;
  bool _closing = false, _live = false;
  String _partial = '';
  static const unavailable = VoiceFailure(
      'Live transcription is unavailable. Retry or continue in chat.');

  void _error([Object? error]) {
    if (!_result.isCompleted) {
      _result.completeError(error is VoiceFailure ? error : unavailable);
    }
  }

  void _done(String value) {
    if (!_result.isCompleted) _result.complete(value.trim());
  }

  void cancel() => _done('');

  void finish() {
    if (_result.isCompleted || _closing || !_live) return;
    _closing = true;
    if (_connected) _flush();
  }

  void _flush() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 1500), () => _done(_partial));
    try {
      _socket?.sink.add(jsonEncode({
        'message_type': 'input_audio_chunk',
        'audio_base_64': '',
        'commit': true,
        'sample_rate': 16000
      }));
    } catch (_) {
      _done(_partial);
    }
  }

  Future<String> listen({
    required Future<Map<String, dynamic>> Function() token,
    required void Function() ready,
    required void Function(double) level,
    required void Function(String) caption,
  }) async {
    final active = _result.future;
    Future<void> capture() async {
      try {
        final frames = await _recorder.startStream(const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          numChannels: 1,
          sampleRate: 16000,
          echoCancel: true,
          noiseSuppress: true,
          autoGain: true,
          streamBufferSize: 1920,
        ));
        if (_result.isCompleted) return;
        _audio = frames.listen((frame) {
          if (_result.isCompleted || _closing || frame.isEmpty) return;
          try {
            if (_connected) {
              _send(frame);
            } else if (_opening.length + frame.length <= 153600) {
              // Up to 4.8 seconds of speech while the authenticated socket opens.
              _opening.add(frame);
            } else {
              _error();
              return;
            }
            if (!_live) {
              _live = true;
              ready();
            }
            level(microphoneLevel(frame));
          } catch (_) {
            _error();
          }
        }, onError: _error, onDone: () => _error());
      } catch (_) {
        _error(const VoiceFailure(
            'Microphone unavailable. Check access or close other apps using it.'));
      }
    }

    Future<void> open() async {
      try {
        if (!await _recorder.hasPermission()) {
          _error(const VoiceFailure(
              'Allow Microphone in device settings for Syncognix, then try again.'));
          return;
        }
        if (_result.isCompleted) return;
        _timer = Timer(const Duration(seconds: 14), _error);
        unawaited(capture());
        final auth = await token();
        if (_result.isCompleted) return;
        final socket = WebSocketChannel.connect(
            Uri.https('api.elevenlabs.io', '/v1/speech-to-text/realtime', {
          'token': auth['token'] as String,
          'model_id': auth['model'] as String,
          'audio_format': 'pcm_16000',
          'commit_strategy': 'vad',
          'vad_silence_threshold_secs': '0.55',
        }).replace(scheme: 'wss'));
        _socket = socket;

        _events = socket.stream.listen((data) {
          if (_result.isCompleted) return;
          try {
            final event = jsonDecode(data as String) as Map<String, dynamic>;
            final type = event['message_type'] as String;
            final text = (event['text'] as String? ?? '').trim();
            if (type == 'session_started' && !_connected) {
              _connected = true;
              final pending = _opening.takeBytes();
              for (var offset = 0; offset < pending.length; offset += 1920) {
                _send(Uint8List.sublistView(
                    pending, offset, math.min(offset + 1920, pending.length)));
              }
              _timer?.cancel();
              _timer = Timer(const Duration(seconds: 16), cancel);
              _limit = Timer(const Duration(seconds: 45), finish);
              if (_closing) _flush();
            } else if (type == 'partial_transcript' && text.isNotEmpty) {
              _partial = text;
              caption(text);
              if (!_closing) {
                _timer?.cancel();
                _timer = Timer(const Duration(milliseconds: 3600), finish);
              }
            } else if (type == 'committed_transcript' && text.isNotEmpty) {
              _done(text);
            } else if (type.contains('error') || event.containsKey('error')) {
              _error();
            }
          } catch (_) {
            _error();
          }
        }, onDone: () => _error(), onError: _error);
        await socket.ready;
      } catch (_) {
        _error();
      }
    }

    unawaited(open());
    try {
      final result = await active;
      return result.length <= 800 ? result : result.substring(0, 800);
    } finally {
      _timer?.cancel();
      _limit?.cancel();
      _opening.clear();
      unawaited(_events?.cancel());
      unawaited(_socket?.sink.close().catchError((_) {}));
      await _audio?.cancel();
      await _recorder.dispose();
    }
  }
}

/// Let the platform decoder start on the first MP3 chunks. Never write replies
/// to a shared media file or include account credentials in a playback URL.
// The experimental streaming API is isolated to this adapter.
// ignore: experimental_member_use
class PulseReply extends StreamAudioSource {
  PulseReply(this.load);
  final Future<Stream<List<int>>> Function() load;
  @override
  // ignore: experimental_member_use
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    // ignore: experimental_member_use
    return StreamAudioResponse(
        rangeRequestsSupported: false,
        sourceLength: null,
        contentLength: null,
        offset: null,
        stream: await load(),
        contentType: 'audio/mpeg');
  }
}
