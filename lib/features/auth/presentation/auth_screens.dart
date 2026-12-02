import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _magicEmailCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _magicSent = false;

  @override
  void dispose() {
    _magicEmailCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const SyncognixWordmark(height: 20)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Client portal'),
          const SizedBox(height: 12),
          Text('Welcome back.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28)),
          const SizedBox(height: 6),
          Text(
            'Sign in to see delivery progress, weekly briefings, selected services, files, billing, and support.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14),
          ),
          if (!AppConfig.isSupabaseConfigured) ...[
            const SizedBox(height: 14),
            const BackendConfigBanner(featureName: 'Client Portal Authentication'),
          ],
          const SizedBox(height: 20),
          // Magic Link Card
          SyncognixCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Email me a password-free sign-in link',
                  style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _magicEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Account email',
                    hintText: 'you@company.com',
                  ),
                ),
                const SizedBox(height: 12),
                SyncognixOutlineButton(
                  label: _magicSent ? 'Sign-in link sent' : 'Send secure sign-in link',
                  icon: Icons.mark_email_read_outlined,
                  fullWidth: true,
                  onPressed: auth.loading
                      ? null
                      : () async {
                          final err = await ref
                              .read(authProvider.notifier)
                              .sendMagicLink(_magicEmailCtrl.text);
                          if (!context.mounted) return;
                          if (err == null) {
                            setState(() => _magicSent = true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Check your inbox for your secure sign-in link.')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                          }
                        },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or use email and password', style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12)),
                ),
                const Expanded(child: Divider()),
              ],
            ),
          ),
          SyncognixCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Work email',
                    hintText: 'you@company.com',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Your secure password',
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/auth/forgot-password'),
                    child: Text('Forgot password?', style: TextStyle(color: SyncognixColors.accentLabel(context))),
                  ),
                ),
                SyncognixPrimaryButton(
                  label: 'Sign in to your workspace',
                  loading: auth.loading,
                  fullWidth: true,
                  onPressed: () async {
                    final err = await ref.read(authProvider.notifier).signInWithPassword(
                          _emailCtrl.text,
                          _passwordCtrl.text,
                        );
                    if (!context.mounted) return;
                    if (err == null) {
                      context.go('/projects');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                ),
                if (auth.biometricEnabled) ...[
                  const SizedBox(height: 10),
                  SyncognixOutlineButton(
                    label: 'Unlock with Biometrics',
                    icon: Icons.fingerprint_rounded,
                    fullWidth: true,
                    onPressed: () async {
                      final ok = await AppServices.instance.authenticateWithBiometrics();
                      if (ok && context.mounted && ref.read(authProvider).isAuthenticated) {
                        context.go('/projects');
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('New to the portal? ', style: TextStyle(color: SyncognixColors.textSecondary(context))),
              TextButton(
                onPressed: () => context.push('/auth/sign-up'),
                child: Text('Create your account', style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstCtrl = TextEditingController();
  final _lastCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _companyCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Your Syncognix workspace'),
          const SizedBox(height: 12),
          Text('Let’s get you connected.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 27)),
          const SizedBox(height: 6),
          Text(
            'Create a secure account. Your team can connect your services and active work after you confirm your email.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14),
          ),
          if (!AppConfig.isSupabaseConfigured) ...[
            const SizedBox(height: 14),
            const BackendConfigBanner(featureName: 'Account Registration'),
          ],
          const SizedBox(height: 18),
          SyncognixCard(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _firstCtrl,
                    decoration: const InputDecoration(labelText: 'First name *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastCtrl,
                    decoration: const InputDecoration(labelText: 'Last name *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _companyCtrl,
                    decoration: const InputDecoration(labelText: 'Company *', hintText: 'Your organization'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Work email *', hintText: 'you@company.com'),
                    validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password *',
                      hintText: 'At least 8 characters',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 8) ? 'Minimum 8 characters' : null,
                  ),
                  const SizedBox(height: 18),
                  SyncognixPrimaryButton(
                    label: 'Create secure account',
                    loading: auth.loading,
                    fullWidth: true,
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final err = await ref.read(authProvider.notifier).signUp(
                            firstName: _firstCtrl.text,
                            lastName: _lastCtrl.text,
                            company: _companyCtrl.text,
                            email: _emailCtrl.text,
                            password: _passCtrl.text,
                          );
                      if (!context.mounted) return;
                      if (err == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Account created! Please check your email to confirm.')),
                        );
                        context.go('/auth/login');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Account recovery'),
          const SizedBox(height: 12),
          Text('Reset your password.', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 27)),
          const SizedBox(height: 8),
          Text(
            'Enter your account email and we’ll send a secure, time-limited recovery link.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14),
          ),
          const SizedBox(height: 18),
          SyncognixCard(
            child: Column(
              children: [
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Account email',
                    hintText: 'you@company.com',
                  ),
                ),
                const SizedBox(height: 16),
                SyncognixPrimaryButton(
                  label: _sent ? 'Recovery link sent' : 'Send reset link',
                  loading: auth.loading,
                  fullWidth: true,
                  onPressed: () async {
                    final err = await ref.read(authProvider.notifier).resetPassword(_emailCtrl.text);
                    if (!context.mounted) return;
                    if (err == null) {
                      setState(() => _sent = true);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password recovery link sent to your email.')),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
