import 'package:flutter/material.dart';
import 'package:musivest/features/auth/domain/repositories/auth_repository_interface.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({
    super.key,
    required this.authRepository,
  });

  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _LogoutButton(authRepository: authRepository),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.authRepository});

  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: OutlinedButton(
        onPressed: () async {
          await authRepository.signOut();
          if (!context.mounted) return;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
        ),
        child: const Text('Log out'),
      ),
    );
  }
}