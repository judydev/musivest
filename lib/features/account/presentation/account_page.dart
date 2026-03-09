import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/account_settings_page.dart';
import 'package:musivest/features/account/presentation/profile_header.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:musivest/features/auth/presentation/view/auth_view.dart';
import 'package:musivest/features/auth/presentation/viewmodel/auth_view_model.dart';
import 'package:musivest/features/feed/presentation/feed_card.dart';
import 'package:musivest/features/investment/data/fakedata.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    final isAnonymous = user.username == null || (user.username?.isEmpty ?? true);
    return isAnonymous
        ? _AnonymousAccountPrompt(authRepository: authRepository)
        : _SignedInAccountView(
            user: user,
            authRepository: authRepository,
          );
  }
}

class _AnonymousAccountPrompt extends StatelessWidget {
  const _AnonymousAccountPrompt({required this.authRepository});

  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _AccountAvatar(),
            const SizedBox(height: 16),
            Text(
              'Anonymous user',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in with email to save your data.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => _openCreateAccount(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              icon: const Icon(Icons.email_outlined, size: 20),
              label: const Text('Create account with email'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async => authRepository.signOut(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCreateAccount(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Create account')),
          body: AuthView(
            linkAccountMode: true,
            viewModel: AuthViewModel(
              authRepository: authRepository,
              isLinkingAccount: true,
              onLinkSuccess: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInAccountView extends StatelessWidget {
  const _SignedInAccountView({
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final IAuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<FakeDataBundle>(
      future: loadFakeDataBundle(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('My Account')),
            body: const Center(child: LinearProgressIndicator()),
          );
        }
        final bundle = snapshot.data;
        final items = bundle?.myTrackInvestments ?? [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Account'),
            actions: [
              IconButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AccountSettingsPage(
                      authRepository: authRepository,
                    ),
                  ),
                ),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileHeader(user: user),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: FeedCard(
                        trackInvestments: items[index],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CircleAvatar(
      radius: 48,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: Icon(
        Icons.person,
        size: 48,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}
