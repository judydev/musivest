import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:musivest/features/account/presentation/account_page.dart';
import 'package:musivest/features/feed/presentation/home_page.dart';
import 'package:musivest/features/investment/presentation/community_page.dart';
import 'package:musivest/features/investment/presentation/investment_main_page.dart';
import 'core/config/supabase_config.dart';
import 'features/auth/data/datasources/supabase_auth_provider.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/domain/repositories/auth_repository_interface.dart';
import 'features/auth/presentation/view/auth_view.dart';
import 'features/auth/presentation/viewmodel/auth_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = String.fromEnvironment('ENV', defaultValue: '');
  await dotenv.load(fileName: '.env${env.isNotEmpty ? '.$env' : ''}');
  loadSupabaseConfig();

  runApp(const MainApp());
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

  /// Logged in with email (not anonymous). Username is set when user verifies OTP.
  bool get _isLoggedInWithEmail =>
      _currentUser != null &&
      (_currentUser!.username != null && _currentUser!.username!.isNotEmpty);

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const HomePage();
      case 1:
        return _isLoggedInWithEmail
            ? const InvestmentMainPage()
            : AuthView(viewModel: widget.authViewModel);
      case 2:
        return const CommunityPage();
      case 3:
        return _isLoggedIn
            ? AccountPage(
                user: _currentUser!,
                authRepository: widget.authRepository,
              )
            : AuthView(viewModel: widget.authViewModel, showAnonymousSignin: true);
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
            icon: Icon(Icons.person),
            label: '',
          ),
        ],
      ),
    );
  }
}

