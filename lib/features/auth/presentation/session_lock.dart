import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/app_services.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../providers/auth_provider.dart';

/// A modal above the router protects deep links, drawers and restored tabs too.
class SessionLock extends ConsumerStatefulWidget {
  const SessionLock({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<SessionLock> createState() => _SessionLockState();
}

class _SessionLockState extends ConsumerState<SessionLock>
    with WidgetsBindingObserver {
  String? _unlockedUser;
  bool _prompting = false;
  String? _message;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        !_prompting &&
        _unlockedUser != null) {
      setState(() {
        _unlockedUser = null;
        _message = null;
      });
    }
  }

  Future<void> _unlock(String id) async {
    if (_prompting) return;
    setState(() => _prompting = true);
    final ok = await AppServices.instance.authenticateWithBiometrics();
    if (!mounted) return;
    setState(() {
      _prompting = false;
      if (ok && ref.read(authProvider).user?.id == id) _unlockedUser = id;
      _message = ok ? null : 'Unlock cancelled. Try again or sign out.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final id = auth.user?.id;
    ref.listen(authProvider, (before, after) {
      if (!after.biometricEnabled || after.user == null) _unlockedUser = null;
      // Enabling the lock in Settings already required device authentication.
      if (before?.user?.id == after.user?.id &&
          before?.biometricEnabled == false &&
          after.biometricEnabled) {
        _unlockedUser = after.user?.id;
      }
    });
    final locked = id != null && auth.biometricEnabled && _unlockedUser != id;
    return Stack(fit: StackFit.expand, children: [
      Offstage(
          offstage: locked,
          child: TickerMode(
              enabled: !locked,
              child: ExcludeFocus(excluding: locked, child: widget.child))),
      if (locked)
        Scaffold(
            body: SafeArea(
                child: Center(
                    child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const SyncognixMark(size: 68),
            const SizedBox(height: 20),
            Text('Workspace locked',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(_message ?? 'Use your device lock to continue.',
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SyncognixPrimaryButton(
                label: 'Unlock',
                icon: Icons.lock_open_rounded,
                loading: _prompting,
                onPressed: () => _unlock(id)),
            TextButton(
                onPressed: _prompting
                    ? null
                    : () async {
                        await ref.read(authProvider.notifier).signOut();
                      },
                child: const Text('Sign out')),
          ]),
        )))),
    ]);
  }
}
