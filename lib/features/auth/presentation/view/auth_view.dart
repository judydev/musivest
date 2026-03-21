import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:musivest/features/debug/presentation/debug_menu_page.dart';
import '../viewmodel/auth_view_model.dart';

class AuthView extends StatefulWidget {
  const AuthView({
    super.key,
    required this.viewModel,
    this.linkAccountMode = false,
    this.showAnonymousSignin = false,
  });

  final AuthViewModel viewModel;

  /// When true, show "Create account with email" and hide anonymous option.
  final bool linkAccountMode;
  final bool showAnonymousSignin;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
    _emailController.addListener(_onViewModelChanged);
    _usernameController.addListener(_onViewModelChanged);
  }

  @override
  void didUpdateWidget(covariant AuthView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_onViewModelChanged);
      widget.viewModel.addListener(_onViewModelChanged);
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    _emailController.removeListener(_onViewModelChanged);
    _usernameController.removeListener(_onViewModelChanged);
    _emailController.dispose();
    _otpController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _onViewModelChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Text(
              widget.linkAccountMode ? 'Create account with email' : 'Welcome',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              widget.linkAccountMode
                  ? 'Add an email to your account. We\'ll send you a one-time code.'
                  : 'Enter your email to get a one-time code, or continue anonymously.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (vm.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        vm.errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: vm.clearError,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (!vm.otpSent) ...[
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@gmail.com',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => vm.sendOtp(_emailController.text),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: (vm.loading || _emailController.text.trim().isEmpty)
                    ? null
                    : () => vm.sendOtp(_emailController.text),
                style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                child: vm.loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Send code'),
              ),
            ] else ...[
              Text(
                'Code sent to ${vm.email}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (!vm.isExistingUser) ...[
                TextField(
                  controller: _usernameController,
                  keyboardType: TextInputType.name,
                  autocorrect: false,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'Choose a username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Verification code',
                  hintText: 'Enter 8-digit code',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => vm.verifyOtp(_otpController.text, username: _usernameController.text),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: vm.loading
                    ? null
                    : () => vm.verifyOtp(_otpController.text, username: _usernameController.text),
                style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                child: vm.loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(vm.isExistingUser ? 'Verify and sign in' : 'Verify and create account'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: vm.loading ? null : vm.backToEmail,
                child: const Text('Use a different email'),
              ),
            ],
            if (!widget.linkAccountMode && widget.showAnonymousSignin) ...[
              const SizedBox(height: 24),
              Text(
                'or',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: vm.loading ? null : () => vm.signInAnonymously(),
                style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                icon: const Icon(Icons.person_outline, size: 20),
                label: const Text('Continue anonymously'),
              ),
            ],
            if (kDebugMode) ...[
              const SizedBox(height: 32),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const DebugMenuPage(),
                    ),
                  );
                },
                child: Text(
                  'Debug',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
