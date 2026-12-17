import 'package:just_audio/just_audio.dart';
import 'pulse_voice.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/app_services.dart';
import '../../core/theme/syncognix_theme.dart';
import '../../core/config/app_config.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

import 'pulse_particles.dart';
import '../services/data/services_repository.dart';
import '../services/models/service_models.dart';

/// SyncPulse AI Agent Emblem — inspired by Syncognix's official S brand mark,
/// fused with a living emerald pulse ring & waveform beacon.
class SyncPulseLogo extends StatefulWidget {
  final double size;
  final bool animate;
  final PulseMotion motion;
  final double level;

  const SyncPulseLogo({
    super.key,
    this.size = 38,
    this.animate = true,
    this.motion = PulseMotion.idle,
    this.level = 0,
  });

  @override
  State<SyncPulseLogo> createState() => _SyncPulseLogoState();
}

class _SyncPulseLogoState extends State<SyncPulseLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final _particles = PulseParticles();
  int _lastStir = 0;
  ui.FragmentShader? _glass;
  static final _material =
      ui.FragmentProgram.fromAsset("shaders/syncpulse.frag");
  Future<void> _loadGlass() async {
    try {
      final program = await _material;
      if (mounted) setState(() => _glass = program.fragmentShader());
    } catch (_) {
      // Retain the canvas particle renderer on devices without runtime effects.
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadGlass());
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updatePulse();
  }

  @override
  void didUpdateWidget(covariant SyncPulseLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePulse();
  }

  void _updatePulse() {
    final run = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (run && !_pulseCtrl.isAnimating) _pulseCtrl.repeat();
    if (!run) _pulseCtrl.stop();
  }

  @override
  void dispose() {
    _glass?.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _particles.microphone = widget.level;
    final s = widget.size;
    if (s >= 100) {
      return RepaintBoundary(
        child: SizedBox.square(
          dimension: s,
          child: Listener(
            onPointerDown: (e) {
              if (_pulseCtrl.isAnimating) {
                _particles.stir(e.localPosition, s, 1.85);
              }
              _lastStir = e.timeStamp.inMilliseconds;
            },
            onPointerMove: (e) {
              if (!_pulseCtrl.isAnimating ||
                  e.timeStamp.inMilliseconds - _lastStir < 60) {
                return;
              }
              _lastStir = e.timeStamp.inMilliseconds;
              _particles.stir(e.localPosition, s, .62);
            },
            child: CustomPaint(
              painter: PulseParticlePainter(
                _pulseCtrl,
                widget.motion,
                _particles,
                _glass,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (_pulseCtrl.isAnimating)
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) {
                final t = _pulseCtrl.value;
                final ringScale = 0.92 + t * 0.42;
                final ringAlpha = (1.0 - t).clamp(0.0, 1.0) * 0.48;
                return Transform.scale(
                  scale: ringScale,
                  child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            SyncognixColors.mint.withValues(alpha: ringAlpha),
                        width: 1.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF3F7664),
                  Color(0xFF10251F),
                ],
              ),
              border: Border.all(
                color: SyncognixColors.mint.withValues(alpha: 0.65),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: SyncognixColors.primaryGreen.withValues(alpha: 0.34),
                  blurRadius: 12,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Subtle diagonal pulse arc behind Syncognix S mark
                CustomPaint(
                  size: Size(s, s),
                  painter: _PulseArcPainter(),
                ),
                Padding(
                  padding: EdgeInsets.all(s * 0.24),
                  child: SvgPicture.asset(
                    'assets/brand/s_mark_white.svg',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          // Live AI pulse indicator dot
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: math.max(9, s * 0.24),
              height: math.max(9, s * 0.24),
              decoration: BoxDecoration(
                color: const Color(0xFFC0FBE4),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF10251F), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF99D2BD).withValues(alpha: 0.35);

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width * 0.40,
    );
    canvas.drawArc(rect, -math.pi * 0.78, math.pi * 0.55, false, paint);
    canvas.drawArc(rect, math.pi * 0.22, math.pi * 0.45, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SyncPulseFloatingButton extends ConsumerWidget {
  const SyncPulseFloatingButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
        tooltip: 'Ask SyncPulse',
        onPressed: () => showSyncPulseDrawer(context, ref),
        icon: Icon(Icons.graphic_eq_rounded,
            color: SyncognixColors.brandAccent(context)),
      );
}

Future<void> showSyncPulseDrawer(
  BuildContext context,
  WidgetRef ref, {
  String? initialPrompt,
}) {
  if (GoRouter.maybeOf(context) == null) {
    return Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => SyncPulsePage(initialPrompt: initialPrompt)));
  }
  return context.push<void>('/syncpulse', extra: initialPrompt);
}

String _id() {
  final r = math.Random.secure();
  final hex = List.generate(32, (_) => r.nextInt(16).toRadixString(16));
  hex[12] = '4';
  hex[16] = '8';
  return [
    hex.take(8).join(),
    hex.sublist(8, 12).join(),
    hex.sublist(12, 16).join(),
    hex.sublist(16, 20).join(),
    hex.skip(20).join()
  ].join('-');
}

class _PulseMessage {
  final bool fromUser;
  final String text;
  final List<ServiceItem> matches;
  final String? quickRoute;
  final String? quickRouteLabel;

  const _PulseMessage({
    required this.fromUser,
    required this.text,
    this.matches = const [],
    this.quickRoute,
    this.quickRouteLabel,
  });
}

class SyncPulsePage extends ConsumerStatefulWidget {
  final String? initialPrompt;

  const SyncPulsePage({
    super.key,
    this.initialPrompt,
  });

  @override
  ConsumerState<SyncPulsePage> createState() => SyncPulsePageState();
}

class SyncPulsePageState extends ConsumerState<SyncPulsePage>
    with WidgetsBindingObserver {
  final _api = AppServices.instance.api;
  PulseTurn? _turn;
  AudioPlayer? _player;
  Completer<void>? _cancelSpeech;
  String _caption = '', _voiceError = '';
  double _level = 0;
  bool _connecting = false, _voiceStarted = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_voiceMode &&
        (state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden ||
            state == AppLifecycleState.detached)) {
      _stop();
      if (mounted) setState(() => _voiceMode = false);
    }
  }

  Timer? _timer;
  int _voiceRun = 0, _revision = 0, _sync = 0;
  bool _temporary = false, _voiceMode = false, _clear = false;
  final _private = <String>{};
  String _thread = _id();
  String? _lastOwner;
  Map<String, dynamic>? _profile;
  bool get _nativeVoice =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  PulseMotion _motion = PulseMotion.idle;
  void _stop() {
    _motion = PulseMotion.idle;
    _voiceRun++;
    _turn?.cancel();
    _turn = null;
    _cancelSpeech?.complete();
    _cancelSpeech = null;
    unawaited(_player?.dispose());
    _player = null;
    _connecting = false;
    _caption = '';
    _level = 0;
    _voiceError = '';
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _refresh({String? read}) async {
    final seq = ++_sync;
    try {
      final profile = await _api.pulse('/history', {'action': 'init'});
      if (!mounted || _sync != seq) return;
      if (_lastOwner != null && profile['owner'] != _lastOwner) {
        _newChat();
      }
      _lastOwner = profile['owner'];
      setState(() => _profile = profile);
      if (_sending) return;
      final row = (profile['chats'] as List)
          .where((c) => c['id'] == (read ?? _thread))
          .firstOrNull;
      if (row == null) {
        if (_revision > 0) _newChat();
        return;
      }
      if (read == null && row['revision'] == _revision) return;
      final result = await _api.pulse('/history',
          {'action': 'read', 'id': row['id'], 'owner': profile['owner']});
      if (!mounted || _sync != seq || _sending) return;
      _stop();
      setState(() {
        _temporary = false;
        _thread = row['id'];
        _revision = result['revision'];
        _inputCtrl.clear();
        _messages
          ..clear()
          ..addAll((result['messages'] as List).map((m) {
            final a = (m['actions'] as List?)?.firstOrNull;
            return _PulseMessage(
                fromUser: m['role'] == 'user',
                text: m['content'],
                quickRoute: a?['href'],
                quickRouteLabel: a?['label']);
          }));
      });
      _scrollToBottom();
    } catch (_) {
      if (mounted && seq == _sync) setState(() => _profile = null);
    }
  }

  void _newChat([bool temporary = false]) {
    _sync++;
    _stop();
    setState(() {
      _thread = _id();
      _revision = 0;
      _temporary = temporary;
      _messages.clear();
      _private.clear();
      _inputCtrl.clear();
      _voiceMode = false;
    });
  }

  Future<void> _history() async {
    await _refresh();
    if (!mounted) return;
    final chats = _profile?['chats'] as List? ?? [];
    String query = '';
    final result = await showModalBottomSheet<String>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        builder: (ctx) => StatefulBuilder(
            builder: (ctx, update) => Padding(
                padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(ctx).bottom),
                child: FractionallySizedBox(
                    heightFactor: .8,
                    child:
                        ListView(padding: const EdgeInsets.all(18), children: [
                      Text('Chat history',
                          style: Theme.of(ctx).textTheme.headlineSmall),
                      TextField(
                          decoration: const InputDecoration(
                              hintText: 'Search chats',
                              prefixIcon: Icon(Icons.search)),
                          onChanged: (s) =>
                              update(() => query = s.toLowerCase())),
                      ListTile(
                          leading: const Icon(Icons.add),
                          title: const Text("New chat"),
                          onTap: () => Navigator.pop(ctx, 'new')),
                      ListTile(
                          leading: const Icon(Icons.timer_outlined),
                          title: const Text("Temporary chat"),
                          onTap: () => Navigator.pop(ctx, 'temporary')),
                      ListTile(
                          leading: const Icon(Icons.tune),
                          title: const Text("Memory and email"),
                          onTap: () => Navigator.pop(ctx, 'profile')),
                      if (_profile == null)
                        const Text("History unavailable. You can still chat."),
                      for (final chat in chats)
                        if (chat['title']
                            .toString()
                            .toLowerCase()
                            .contains(query))
                          ListTile(
                              leading: Icon(chat['pinned'] == 1
                                  ? Icons.push_pin_rounded
                                  : Icons.chat_bubble_outline),
                              title: Text(chat['title'],
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              onTap: () => Navigator.pop(ctx, chat['id']),
                              trailing: IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => Navigator.pop(
                                      ctx, 'delete:${chat["id"]}')))
                    ])))));
    if (!mounted || result == null) return;
    if (result == 'profile') {
      await _preferences();
      return;
    }
    if (result == 'new' || result == 'temporary') {
      _newChat(result == 'temporary');
      return;
    }
    if (result.startsWith('delete:')) {
      final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: const Text('Permanently delete chat?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'))
                  ]));
      if (!mounted || confirm != true) return;
      try {
        await _api.pulse('/history', {
          'action': 'delete',
          'id': result.substring(7),
          'owner': _profile?['owner']
        });
        if (mounted) await _refresh();
      } catch (_) {
        _notice("Delete failed. Please retry.");
      }
      return;
    }
    await _refresh(read: result);
  }

  Future<void> _preferences() async {
    final profile = _profile;
    if (profile == null) {
      _notice('Connect to manage memory.');
      return;
    }
    String email = profile['email'], memory = profile['memory'];
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('Email and memory'),
                content: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (profile['signedIn'] != true)
                    TextFormField(
                        initialValue: email,
                        onChanged: (v) => email = v,
                        decoration: const InputDecoration(
                            labelText: 'Email for support (optional)'),
                        keyboardType: TextInputType.emailAddress),
                  TextFormField(
                      initialValue: memory,
                      maxLength: 800,
                      maxLines: 4,
                      onChanged: (v) => memory = v,
                      decoration: const InputDecoration(
                          labelText: 'Remember my preferences')),
                  const Text(
                      "Notes go to the assistant with regular chats. Keep secrets out. Guest history lasts up to 30 days on this device.")
                ])),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancel")),
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text("Save"))
                ]));
    if (!mounted || ok != true) return;
    try {
      await _api.pulse('/history', {
        'action': 'profile',
        'email': email,
        'memory': memory,
        'owner': profile['owner']
      });
      if (mounted) await _refresh();
    } catch (_) {
      _notice('Check your email and notes, then try again.');
    }
  }

  bool _current(int run) => mounted && _voiceMode && run == _voiceRun;

  Future<void> _listen() async {
    if (!_voiceMode || _sending || _connecting) return;
    if (_turn != null) {
      _turn!.finish();
      return;
    }
    _stop();
    final run = _voiceRun;
    _voiceStarted = true;
    final turn = PulseTurn();
    _turn = turn;
    setState(() => _connecting = true);
    try {
      final text = await turn.listen(
          token: () => _api.pulse('/voice', {'action': 'listen'}),
          ready: () {
            if (_current(run)) {
              setState(() {
                _connecting = false;
                _motion = PulseMotion.listening;
              });
            }
          },
          level: (value) {
            if (_current(run)) {
              setState(() => _level = .50 * _level + .50 * value);
            }
          },
          caption: (text) {
            if (_current(run)) setState(() => _caption = text);
          });
      if (!_current(run)) return;
      _turn = null;
      _level = 0;
      if (text.isEmpty) {
        _voiceError = 'I didn’t catch that. Tap the microphone to try again.';
        return;
      }
      _caption = text;
      await _sendPrompt(text);
    } catch (e) {
      if (_current(run)) {
        _voiceError = e is VoiceFailure
            ? e.message
            : 'Voice unavailable. Continue in chat.';
      }
    } finally {
      if (_current(run)) {
        setState(() {
          _connecting = false;
          _turn = null;
          _motion = PulseMotion.idle;
          _caption = '';
          _level = 0;
        });
      }
    }
  }

  Future<void> _speak(Map<String, dynamic> live) async {
    if (live['private'] == true || live['speech'] == null || !_voiceMode) {
      return;
    }
    final run = ++_voiceRun;
    final cancelled = Completer<void>();
    _cancelSpeech = cancelled;
    final player = AudioPlayer();
    _player = player;
    setState(() {
      _caption = '';
      _motion = PulseMotion.thinking;
    });
    var resume = false;
    try {
      final source = PulseReply(() => _api.pulseSpeech(live['answer'],
          live['speech'], _clear ? 'male' : 'female', cancelled.future));
      await player.setAudioSource(source).timeout(const Duration(seconds: 20));
      if (!_current(run) ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      setState(() => _motion = PulseMotion.speaking);
      await player.play().timeout(const Duration(seconds: 90));
      resume = player.processingState == ProcessingState.completed;
    } catch (_) {
      if (_current(run)) {
        _voiceError = 'Audio unavailable. Your reply is in chat.';
      }
    } finally {
      if (_current(run)) {
        _player = null;
        _cancelSpeech = null;
        cancelled.complete();
        await player.dispose();
        if (_current(run)) {
          setState(() => _motion = PulseMotion.idle);
          if (mounted &&
              resume &&
              WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed &&
              ModalRoute.of(context)?.isCurrent == true) {
            unawaited(_listen());
          }
        }
      }
    }
  }

  Widget _voiceView(BoxConstraints space) {
    final landscape = space.maxWidth >= 560 && space.maxWidth > space.maxHeight;
    final diameter = (landscape
            ? space.maxHeight * .74
            : (space.maxHeight * .40).clamp(0, space.maxWidth * .72))
        .clamp(90.0, 320.0)
        .toDouble();
    final orb = Semantics(
      button: true,
      label: _motion == PulseMotion.listening
          ? 'Finish speaking'
          : _motion == PulseMotion.speaking
              ? 'Interrupt'
              : 'Talk to SyncPulse',
      child: GestureDetector(
        onTap: _sending || _connecting ? null : _listen,
        child: SyncPulseLogo(
          level: _level,
          size: diameter,
          motion: _sending ? PulseMotion.thinking : _motion,
        ),
      ),
    );
    final controls = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 14,
      children: [
        IconButton.filled(
          tooltip: _motion == PulseMotion.listening
              ? 'Finish speaking'
              : _motion == PulseMotion.speaking
                  ? 'Interrupt'
                  : 'Speak',
          onPressed: _sending || _connecting ? null : _listen,
          icon: Icon(_motion == PulseMotion.listening
              ? Icons.check_rounded
              : Icons.mic_rounded),
        ),
        TextButton(
          onPressed: _sending || _connecting || _motion != PulseMotion.idle
              ? null
              : () {
                  _stop();
                  setState(() => _clear = !_clear);
                },
          child: Text(_clear ? 'Clear voice' : 'Warm voice'),
        ),
        IconButton.filledTonal(
          tooltip: 'End voice',
          onPressed: () {
            _stop();
            setState(() => _voiceMode = false);
          },
          icon: const Icon(Icons.call_end, color: Colors.red),
        ),
      ],
    );
    final conversation = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (!landscape) ...[orb, const SizedBox(height: 8)],
            SizedBox(
                height: 28,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final height in const [9, 18, 26, 12, 28, 19, 11, 23, 8])
                    AnimatedContainer(
                        duration: Duration(
                            milliseconds:
                                MediaQuery.disableAnimationsOf(context)
                                    ? 0
                                    : 90),
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        width: 4,
                        height: height *
                            (MediaQuery.disableAnimationsOf(context)
                                ? 0.5
                                : 0.24 + _level * .76),
                        decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: .55 + .45 * _level),
                            borderRadius: BorderRadius.circular(8)))
                ])),
            const SizedBox(height: 8),
            Text(
              _connecting
                  ? 'Connecting…'
                  : _sending || _motion == PulseMotion.thinking
                      ? 'Thinking…'
                      : _motion == PulseMotion.listening
                          ? 'Listening…'
                          : _motion == PulseMotion.speaking
                              ? 'Speaking…'
                              : 'Talk to SyncPulse',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 460, maxHeight: 120),
                child: SingleChildScrollView(
                    reverse: _caption.isNotEmpty,
                    child: Text(
                      _voiceError.isNotEmpty
                          ? _voiceError
                          : _caption.isNotEmpty
                              ? _caption
                              : _motion == PulseMotion.listening
                                  ? 'Speak naturally. Pause to send.'
                                  : _voiceStarted && _messages.length > 1
                                      ? _messages.last.text
                                      : 'Tap the mic to allow access. Audio streams for transcription. Listening resumes after each reply until you end the call.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ))),
          ]),
        )),
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: controls),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
          gradient: RadialGradient(
        center: const Alignment(0, -.3),
        radius: .74,
        colors: [
          Color.lerp(const Color(0x1961d9b3), const Color(0x4361d9b3), _level)!,
          Colors.transparent
        ],
      )),
      child: Center(
          child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: landscape
            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Flexible(
                    flex: 2,
                    child: FittedBox(fit: BoxFit.scaleDown, child: orb)),
                Flexible(flex: 3, child: conversation),
              ])
            : conversation,
      )),
    );
  }

  Future<void> _book(bool booking) async {
    try {
      final options = await _api.pulse('/support',
          {'action': 'options', 'kind': booking ? 'appointment' : 'ticket'});
      if (!mounted) return;
      final times = (options['slots'] as List);
      Map? selected;
      DateTime local(dynamic s) => DateTime.parse(s['start']).toLocal();
      if (booking && times.isEmpty) {
        _notice("No times available. Request a callback by ticket.");
        booking = false;
      }
      if (booking) {
        final day = await showDatePicker(
            context: context,
            helpText: 'Choose a callback date',
            initialDate: local(times.first),
            firstDate: local(times.first),
            lastDate: local(times.last),
            selectableDayPredicate: (day) =>
                times.any((s) => DateUtils.isSameDay(day, local(s))));
        if (!mounted || day == null) return;
        selected = await showModalBottomSheet<Map>(
            context: context,
            builder: (ctx) => SafeArea(
                    child: ListView(shrinkWrap: true, children: [
                  for (final s in times)
                    if (DateUtils.isSameDay(local(s), day))
                      ListTile(
                          title: Text(
                              '${TimeOfDay.fromDateTime(local(s)).format(ctx)} ${local(s).timeZoneName}'),
                          onTap: () => Navigator.pop(ctx, s))
                ])));
        if (!mounted || selected == null) return;
      }
      final form = GlobalKey<FormState>();
      final fields = <String, String>{
        'email': options['email'] ?? _profile?['email'] ?? ''
      };
      String? error;
      bool saving = false;
      final id = _id();
      if (!mounted) return;
      await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => StatefulBuilder(
              builder: (ctx, update) => PopScope(
                  canPop: !saving,
                  child: AlertDialog(
                      title: Text(
                          booking ? "Confirm support call" : "Support ticket"),
                      content: SingleChildScrollView(
                          child: Form(
                              key: form,
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (selected != null)
                                      Text(
                                          '${MaterialLocalizations.of(ctx).formatMediumDate(local(selected))} · ${TimeOfDay.fromDateTime(local(selected)).format(ctx)} · 30 minutes'),
                                    for (final name in [
                                      'name',
                                      'email',
                                      if (booking) 'phone',
                                      'subject',
                                      'details'
                                    ])
                                      TextFormField(
                                          decoration: InputDecoration(
                                              labelText: name == 'phone'
                                                  ? 'Phone with country code'
                                                  : name[0].toUpperCase() +
                                                      name.substring(1)),
                                          readOnly: name == 'email' &&
                                              options['email'] != null,
                                          initialValue: fields[name],
                                          maxLines: name == 'details' ? 3 : 1,
                                          validator: (v) =>
                                              (v?.trim().length ?? 0) <
                                                      (name == 'details'
                                                          ? 10
                                                          : name == 'subject'
                                                              ? 4
                                                              : 2)
                                                  ? 'Enter more detail'
                                                  : null,
                                          onChanged: (v) => fields[name] = v),
                                    const Text(
                                        'Keep passwords and payment details out of this request.'),
                                    if (error != null) Text(error!)
                                  ]))),
                      actions: [
                        TextButton(
                            onPressed: saving ? null : () => Navigator.pop(ctx),
                            child: const Text('Cancel')),
                        FilledButton(
                            onPressed: saving
                                ? null
                                : () async {
                                    if (form.currentState!.validate()) {
                                      update(() => saving = true);
                                      try {
                                        final receipt =
                                            await _api.pulse('/support', {
                                          ...fields,
                                          'id': id,
                                          'action': 'submit',
                                          'kind': booking
                                              ? 'appointment'
                                              : 'ticket',
                                          'category': 'general',
                                          'slot': selected?['id'],
                                          'account': options['account'],
                                          'confirmed': true
                                        });
                                        if (ctx.mounted) Navigator.pop(ctx);
                                        if (mounted) {
                                          await showDialog<void>(
                                              context: context,
                                              builder: (c) => AlertDialog(
                                                      title: Text(booking
                                                          ? 'Callback booked'
                                                          : 'Ticket created'),
                                                      content: SelectableText(
                                                          'Keep this reference for support.\n${receipt["reference"]}'),
                                                      actions: [
                                                        TextButton(
                                                            onPressed: () =>
                                                                Navigator.pop(
                                                                    c),
                                                            child: const Text(
                                                                'Done'))
                                                      ]));
                                        }
                                      } catch (e) {
                                        if (ctx.mounted) {
                                          update(() {
                                            error = e.toString();
                                            saving = false;
                                          });
                                        }
                                      }
                                    }
                                  },
                            child: Text(booking
                                ? 'Book and create ticket'
                                : 'Create ticket'))
                      ]))));
    } catch (_) {
      _notice('Contact support@syncognix.com for assistance.');
    }
  }

  bool _sending = false;
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_PulseMessage> _messages = [
    const _PulseMessage(
      fromUser: false,
      text:
          'What would you like to build or improve? Share your goal and budget, and I’ll suggest services that fit.',
    ),
  ];

  static const _starterPrompts = [
    'Shopify + AI workflow',
    'Launch a mobile app',
    'Brand & website under \$2k',
    'Cloud & DevOps',
    'Monthly retainer plans',
    'Talk to human support',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh().then((_) {
      if (mounted && widget.initialPrompt?.trim().isNotEmpty == true) {
        _sendPrompt(widget.initialPrompt!);
      }
    }));
    _timer = Timer.periodic(const Duration(seconds: 24), (_) {
      if (mounted &&
          !_voiceMode &&
          !_sending &&
          ModalRoute.of(context)?.isCurrent == true) {
        unawaited(_refresh());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _stop();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _navigateFromDrawer(String route) {
    final uri = Uri.tryParse(route);
    if (uri == null || uri.hasAuthority || uri.hasScheme) return;
    final path = uri.path;
    final mapped = {
          '/dashboard/projects': '/projects',
          '/dashboard/support': '/support',
          '/dashboard/documents': '/portal/documents',
          '/dashboard/billing': '/portal/billing',
          '/dashboard/services': '/account',
          '/dashboard': '/account'
        }[path] ??
        path;
    if (['/', '/services', '/projects', '/support', '/account']
        .contains(mapped)) {
      context.go(mapped);
    } else {
      context.push(mapped);
    }
  }

  Future<void> _sendPrompt(String raw) async {
    final voiceAtSend = _voiceMode ? _voiceRun : null;
    final text = raw.trim();
    if (!mounted || _sending || text.isEmpty) return;
    _inputCtrl.clear();

    final catalog = ref.read(servicesCatalogProvider).valueOrNull;
    final localReply = _buildReply(text, catalog);

    // Show user message immediately and try live SyncPulse LLM on syncognix.com;
    // fall back instantaneously to our grounded local matcher if offline.
    final history = _temporary
        ? _messages.reversed
            .where((m) => m.text.isNotEmpty && !_private.contains(m.text))
            .take(6)
            .toList()
            .reversed
            .map((m) => {
                  'role': m.fromUser ? 'user' : 'assistant',
                  'content': m.text,
                })
            .toList()
        : <Map<String, String>>[];

    setState(() {
      _sending = true;
      if (_messages.length == 1 && !_messages.first.fromUser) {
        _messages.clear();
      }
      _messages.add(_PulseMessage(fromUser: true, text: text));
    });
    _scrollToBottom();

    _PulseMessage finalReply = localReply;
    try {
      if (_profile == null && !_temporary) {
        _notice("History is unavailable. This turn won’t be saved.");
      }
      final live = await AppServices.instance.api.askSyncPulse(
        message: text,
        history: history,
        chat: _temporary || _profile == null
            ? null
            : {
                'owner': _profile!['owner'],
                'id': _thread,
                'revision': _revision
              },
      );
      if (!mounted) return;
      if (live['revision'] is int) _revision = live['revision'];
      if (live['private'] == true || live['source'] == 'support') {
        _private.add(text);
        _private.add(live['answer']);
      }
      if (_voiceMode && live['private'] == true) {
        setState(() => _voiceMode = false);
      }
      if (voiceAtSend == _voiceRun && _voiceMode) {
        if (live['speech'] == null) {
          _voiceError = 'Voice playback is unavailable. Your reply is in chat.';
        } else {
          unawaited(_speak(live));
        }
      }
      final answer = live['answer']?.toString().trim() ?? '';
      if (answer.isNotEmpty) {
        final rawActions = live['actions'];
        String? route;
        String? routeLabel;
        if (rawActions is List && rawActions.isNotEmpty) {
          final first = rawActions.first;
          if (first is Map) {
            final href = first['href']?.toString() ?? '';
            final label = first['label']?.toString() ?? '';
            if (href.startsWith('/') && label.isNotEmpty) {
              route = href;
              routeLabel = label;
            }
          }
        }
        finalReply = _PulseMessage(
          fromUser: false,
          text: answer,
          matches: live["source"] == "support" ? const [] : localReply.matches,
          quickRoute: route,
          quickRouteLabel: routeLabel,
        );
      }
    } catch (_) {
      _private.add(text);
      if (_profile != null) {
        _notice("Showing a local reply. This turn wasn’t synced.");
      }
    }

    if (!mounted) return;
    setState(() {
      _sending = false;
      _messages.add(finalReply);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollCtrl.hasClients) {
        final target = _scrollCtrl.position.maxScrollExtent;
        if (MediaQuery.disableAnimationsOf(context)) {
          _scrollCtrl.jumpTo(target);
          return;
        }
        _scrollCtrl.animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  _PulseMessage _buildReply(String query, ServicesCatalog? catalog) {
    final q = query.toLowerCase();

    // Direct intent handlers
    if (q.contains('human') ||
        q.contains('support') ||
        q.contains('ticket') ||
        q.contains('agent') && q.contains('talk')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'Our human studio team responds within one business day—and portal clients get 24/7 ticket routing. Tap below to open Support or message us directly.',
        quickRoute: '/contact',
        quickRouteLabel: 'Contact Human Support',
      );
    }

    if (q.contains('retainer') ||
        q.contains('monthly') ||
        q.contains('engagement plan') ||
        q.contains('plans')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'We offer three clear partnership paths—Launch (\$2,950 one-time), Growth (\$1,950/mo blended senior capacity), and Continuity (\$850/mo managed support)—all backed by Google Play Billing.',
        quickRoute: '/plans',
        quickRouteLabel: 'Compare Engagement Plans',
      );
    }

    if (q.contains('billing') ||
        q.contains('google play') ||
        q.contains('payment') ||
        q.contains('refund')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'All in-app packages and retainers use native Google Play Billing for instant confirmation and subscription management. You can also submit a custom Project Brief before purchasing.',
        quickRoute: '/start',
        quickRouteLabel: 'Start Custom Project Brief',
      );
    }

    if (catalog == null || catalog.services.isEmpty) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'I can scope that directly with our delivery leads. Start our 5-step guided brief and you’ll get a written scope within one business day.',
        quickRoute: '/start',
        quickRouteLabel: 'Start Guided Brief',
      );
    }

    // Extract optional budget ceiling (e.g. "under $2k", "under 1000")
    int? maxBudget;
    final kMatch = RegExp(r'under\s*\$?(\d+)\s*k').firstMatch(q);
    final numMatch = RegExp(r'under\s*\$?(\d{3,5})').firstMatch(q);
    if (kMatch != null) {
      maxBudget = int.tryParse(kMatch.group(1)!)! * 1000;
    } else if (numMatch != null) {
      maxBudget = int.tryParse(numMatch.group(1)!);
    }

    // Synonym expansion for intelligent local semantic matching
    final synonyms = <String, List<String>>{
      'shopify': ['shopify', 'ecommerce', 'store', 'woocommerce', 'web'],
      'ai': ['ai', 'automation', 'agent', 'workflow', 'chatbot', 'llm'],
      'app': ['app', 'mobile', 'flutter', 'ios', 'android', 'web-app'],
      'website': ['website', 'web', 'landing', 'webflow', 'wordpress', 'next'],
      'brand': ['brand', 'branding', 'logo', 'creative', 'identity', 'design'],
      'cloud': ['cloud', 'aws', 'devops', 'docker', 'kubernetes', 'server'],
      'seo': ['seo', 'marketing', 'growth', 'ads', 'social', 'gmb'],
      'crm': ['crm', 'hubspot', 'salesforce', 'zapier', 'workflow'],
      'security': ['security', 'cybersecurity', 'compliance', 'audit'],
    };

    final tokens = q
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2)
        .toSet();

    final expanded = <String>{...tokens};
    for (final t in tokens) {
      for (final entry in synonyms.entries) {
        if (t == entry.key || entry.value.contains(t)) {
          expanded.addAll(entry.value);
        }
      }
    }

    final scored = <(ServiceItem, int)>[];
    for (final s in catalog.services) {
      if (maxBudget != null &&
          s.startingPrice > 0 &&
          s.startingPrice > maxBudget) {
        continue;
      }
      var score = 0;
      final hayTitle = s.title.toLowerCase();
      final hayDesc = s.description.toLowerCase();
      final hayCat = s.categorySlug.toLowerCase();

      for (final word in expanded) {
        if (hayTitle.contains(word)) score += 5;
        if (hayCat.contains(word)) score += 3;
        if (hayDesc.contains(word)) score += 2;
      }
      if (score > 0) {
        scored.add((s, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final top = scored.take(3).map((e) => e.$1).toList();

    if (top.isNotEmpty) {
      final budgetNote = maxBudget != null ? ' under \$$maxBudget' : '';
      return _PulseMessage(
        fromUser: false,
        text:
            'Here are the strongest Syncognix Pro packages matching your goal$budgetNote. Tap any card to inspect tiers and deliverables, or launch a custom brief:',
        matches: top,
        quickRoute: '/start',
        quickRouteLabel: 'Customize in Project Brief',
      );
    }

    return const _PulseMessage(
      fromUser: false,
      text:
          'That sounds like a tailored cross-discipline build. Tell our senior leads the timeline and goals in a quick 5-step brief—we’ll return a fixed written scope within one business day.',
      quickRoute: '/start',
      quickRouteLabel: 'Start Guided Brief',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);

    return Scaffold(
        appBar: AppBar(
            leading: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).canPop()
                    ? Navigator.pop(context)
                    : context.go('/'),
                icon: const Icon(Icons.arrow_back)),
            title: Text(_temporary ? 'Temporary chat' : 'SyncPulse AI',
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            actions: [
              IconButton(
                  tooltip: 'Chat history',
                  onPressed: _sending || _voiceMode ? null : _history,
                  icon: const Icon(Icons.history)),
              PopupMenuButton<String>(
                  enabled: !_sending && !_voiceMode,
                  onSelected: (action) {
                    if (action == 'call' || action == 'ticket') {
                      _book(action == 'call');
                    } else if (action == 'memory') {
                      _preferences();
                    } else {
                      _newChat(action == 'temporary');
                    }
                  },
                  itemBuilder: (_) => [
                        for (final item in {
                          'new': 'New chat',
                          'temporary': 'Temporary chat',
                          'memory': 'Memory and email',
                          'call': 'Book a call',
                          'ticket': 'Open ticket'
                        }.entries)
                          PopupMenuItem(
                              value: item.key, child: Text(item.value))
                      ])
            ]),
        body: SafeArea(
            child: LayoutBuilder(
                builder: (context, space) => _voiceMode
                    ? _voiceView(space)
                    : Column(
                        children: [
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollCtrl,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 14, 16, 14),
                              itemCount: _messages.length,
                              itemBuilder: (context, i) => Column(children: [
                                if (i == 0 &&
                                    _messages.length == 1 &&
                                    !_messages.first.fromUser)
                                  const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 22),
                                      child: SyncPulseLogo(size: 104)),
                                _buildBubble(context, _messages[i], isDark),
                                if (i == _messages.length - 1 &&
                                    !_messages[i].fromUser)
                                  Wrap(
                                      alignment: WrapAlignment.center,
                                      children: [
                                        if (_profile != null &&
                                            _profile!['signedIn'] == false &&
                                            _profile!['email'] == '' &&
                                            !_temporary)
                                          TextButton(
                                              onPressed: _preferences,
                                              child: const Text(
                                                  'Add email for support')),
                                        TextButton(
                                            onPressed: () => _book(true),
                                            child: const Text('Book a call')),
                                        TextButton(
                                            onPressed: () => _book(false),
                                            child: const Text('Open ticket'))
                                      ])
                              ]),
                            ),
                          ),

                          if (space.maxHeight > 295)
                            SizedBox(
                              height: 50 +
                                  MediaQuery.textScalerOf(context).scale(12),
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 5),
                                itemCount: _starterPrompts.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, i) {
                                  final p = _starterPrompts[i];
                                  return InkWell(
                                    onTap: _sending
                                        ? null
                                        : () {
                                            HapticFeedback.selectionClick();
                                            _sendPrompt(p);
                                          },
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: SyncognixColors.surfaceSoftBg(
                                            context),
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        border: Border.all(
                                          color: SyncognixColors.brandAccent(
                                                  context)
                                              .withValues(alpha: 0.34),
                                        ),
                                      ),
                                      child: Text(
                                        p,
                                        style: TextStyle(
                                          color: SyncognixColors.textPrimary(
                                              context),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),

                          // Bottom Prompt Composer
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: space.maxHeight < 160 ? 0 : 10),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF101916)
                                  : SyncognixColors.lightSurfaceSoft,
                              border: Border(
                                top: BorderSide(
                                    color: SyncognixColors.border(context)),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _inputCtrl,
                                    inputFormatters: [
                                      LengthLimitingTextInputFormatter(800)
                                    ],
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: _sendPrompt,
                                    decoration: InputDecoration(
                                      hintText: 'Ask SyncPulse',
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        borderSide: BorderSide(
                                          color:
                                              SyncognixColors.border(context),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(999),
                                        borderSide: BorderSide(
                                          color: SyncognixColors.brandAccent(
                                              context),
                                          width: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                    tooltip: 'Voice',
                                    onPressed: _sending
                                        ? null
                                        : () {
                                            if (_nativeVoice) {
                                              FocusScope.of(context).unfocus();
                                              setState(() {
                                                _voiceMode = true;
                                                _voiceStarted = false;
                                                _voiceError = "";
                                              });
                                            } else {
                                              AppServices.instance.openWebPage(
                                                  '${AppConfig.siteBaseUrl}/syncpulse?voice=1');
                                            }
                                          },
                                    icon: const Icon(Icons.graphic_eq)),
                                IconButton.filled(
                                  tooltip: _sending
                                      ? 'Sending message'
                                      : 'Send message',
                                  constraints: const BoxConstraints.tightFor(
                                      width: 48, height: 48),
                                  onPressed: _sending
                                      ? null
                                      : () => _sendPrompt(_inputCtrl.text),
                                  icon: _sending
                                      ? const SizedBox.square(
                                          dimension: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2.5))
                                      : const Icon(Icons.arrow_upward_rounded),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ))));
  }

  Widget _buildBubble(BuildContext context, _PulseMessage msg, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            msg.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 310),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: msg.fromUser
                  ? SyncognixColors.brandAccent(context)
                  : (isDark
                      ? const Color(0xFF17221E)
                      : SyncognixColors.lightSurfaceSoft),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(msg.fromUser ? 18 : 4),
                bottomRight: Radius.circular(msg.fromUser ? 4 : 18),
              ),
              border: msg.fromUser
                  ? null
                  : Border.all(color: SyncognixColors.border(context)),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: msg.fromUser
                    ? SyncognixColors.onBrand(context)
                    : SyncognixColors.textPrimary(context),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),

          // Matched Service Cards
          if (msg.matches.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...msg.matches.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _navigateFromDrawer(
                      '/services/${s.categorySlug}/${s.slug}'),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SyncognixColors.cardBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: SyncognixColors.brandAccent(context)
                            .withValues(alpha: 0.38),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.formattedStartingPrice,
                                style: TextStyle(
                                  color: SyncognixColors.brandAccent(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: SyncognixColors.brandAccent(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          // Quick Action Button
          if (msg.quickRoute != null && msg.quickRouteLabel != null) ...[
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => _navigateFromDrawer(msg.quickRoute!),
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: Text(msg.quickRouteLabel!),
              style: OutlinedButton.styleFrom(
                foregroundColor: SyncognixColors.brandAccent(context),
                side: BorderSide(
                  color: SyncognixColors.brandAccent(context)
                      .withValues(alpha: 0.50),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
