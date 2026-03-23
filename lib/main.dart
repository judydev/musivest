import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:musivest/core/app_open_count.dart';
import 'package:musivest/features/account/presentation/account_page.dart';
import 'package:musivest/features/onboarding/presentation/tally_questionnaire_dialog.dart';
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

class _MainScreenState extends State<MainScreen>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  AppUser? _currentUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentUser = widget.authRepository.currentUser;
    widget.authRepository.authStateChanges.listen((user) {
      if (mounted) setState(() => _currentUser = user);
    });
    _checkTallyQuestionnaire();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkTallyQuestionnaire();
    }
  }

  Future<void> _checkTallyQuestionnaire() async {
    final count = await AppOpenCount.incrementAndGet();
    if (!await AppOpenCount.shouldShowQuestionnaire()) return;
    if (!mounted) return;
    await AppOpenCount.markQuestionnaireDisplayed(count);
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await TallyQuestionnaireDialog.show(context);
    });
  }

  bool get _isLoggedIn => _currentUser != null;

  /// Logged in with email (not anonymous). Username is set when user verifies OTP.
  bool get _isLoggedInWithEmail =>
      _currentUser != null &&
      (_currentUser!.username != null && _currentUser!.username!.isNotEmpty);

  /// Builds all tab pages. IndexedStack keeps them mounted so state is preserved
  /// when switching tabs (e.g. scroll position, form state). Bounded to 4 pages.
  List<Widget> get _pages => [
        HomePage(currentUser: _currentUser),
        _isLoggedInWithEmail
            ? InvestmentMainPage(currentUser: _currentUser!)
            : AuthView(viewModel: widget.authViewModel),
        const CommunityPage(),
        _isLoggedIn
            ? AccountPage(
                key: ValueKey(_currentUser!.id),
                user: _currentUser!,
                authRepository: widget.authRepository,
              )
            : AuthView(viewModel: widget.authViewModel, showAnonymousSignin: true),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (int index) => setState(() => _selectedIndex = index),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: '',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: '',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(_isLoggedIn ? Icons.person : Icons.person_2_outlined),
            label: '',
          ),
        ],
      ),
    );
  }
}

