import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'features/auth/data/datasources/supabase_auth_provider.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/domain/repositories/auth_repository_interface.dart';
import 'features/auth/presentation/view/auth_view.dart';
import 'features/auth/presentation/viewmodel/auth_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = String.fromEnvironment('ENV', defaultValue: 'dev');
  await dotenv.load(fileName: '.env.$env');
  loadSupabaseConfig();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('MusiVest')),
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository(
      authProvider: SupabaseAuthProvider(),
    );
    final authViewModel = AuthViewModel(authRepository: authRepository);

    return MaterialApp(
      home: MainScreen(
        authRepository: authRepository,
        authViewModel: authViewModel,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    required this.authRepository,
    required this.authViewModel,
  });

  final IAuthRepository authRepository;
  final AuthViewModel authViewModel;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.authRepository.currentUser;
    widget.authRepository.authStateChanges.listen((user) {
      if (mounted) setState(() => _currentUser = user);
    });
  }

  bool get _isLoggedIn => _currentUser != null;

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const Center(child: Text('Home'));
      case 1:
        return const Center(child: Text('Investment'));
      case 2:
        return const Center(child: Text('Leaderboard'));
      case 3:
        return const Center(child: Text('Studio'));
      case 4:
        return _isLoggedIn
            ? AccountDetailsPage(
                user: _currentUser!,
                authRepository: widget.authRepository,
                onLogout: () => widget.authRepository.signOut(),
              )
            : AuthView(viewModel: widget.authViewModel);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildPage(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) => setState(() => _selectedIndex = index),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tune),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '',
          ),
        ],
      ),
    );
  }
}

class AccountDetailsPage extends StatelessWidget {
  const AccountDetailsPage({
    super.key,
    required this.user,
    required this.authRepository,
    required this.onLogout,
  });

  final AppUser user;
  final IAuthRepository authRepository;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final displayLabel = user.email.isEmpty ? 'Anonymous user' : user.email;
    final isAnonymous = user.email.isEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                size: 48,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Account',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              displayLabel,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            if (isAnonymous)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilledButton.icon(
                  onPressed: () {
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
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  icon: const Icon(Icons.email_outlined, size: 20),
                  label: const Text('Create account with email'),
                ),
              ),
            OutlinedButton(
              onPressed: onLogout,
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
}
