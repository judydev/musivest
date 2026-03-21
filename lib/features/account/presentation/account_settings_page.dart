import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/auth/domain/entities/app_user.dart';
import 'package:musivest/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:musivest/features/debug/presentation/debug_menu_page.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({
    super.key,
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final IAuthRepository authRepository;

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  late TextEditingController _usernameController;
  late List<String> _selectedGenres;
  late AppUser _user;
  bool _isSaving = false;
  String? _saveError;
  String? _usernameError;

  static const List<String> _commonGenres = [
    'Rock', 'Pop', 'Hip Hop', 'R&B', 'Jazz', 'Classical',
    'Electronic', 'Country', 'Indie', 'Metal', 'Folk', 'Soul',
  ];

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _usernameController = TextEditingController(text: _user.username ?? '');
    _selectedGenres = List.from(_user.favoriteGenres ?? []);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (xFile == null || !mounted) return;
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      final bytes = await xFile.readAsBytes();
      final url = await widget.authRepository.uploadAvatar(bytes);
      final updated = await widget.authRepository.updateProfile(avatarUrl: url);
      if (mounted) {
        setState(() {
          _user = updated;
          _isSaving = false;
          _saveError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = 'Failed to upload photo: $e';
        });
      }
    }
  }

  Future<void> _removeAvatar() async {
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      final updated = await widget.authRepository.removeAvatar();
      if (mounted) {
        setState(() {
          _user = updated;
          _isSaving = false;
          _saveError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = 'Failed to remove photo: $e';
        });
      }
    }
  }

  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9_-]+$');

  String? _validateUsername(String value) {
    final username = value.trim();
    if (username.isEmpty) return null;
    if (username.length < 5) return 'Username must be at least 5 characters';
    if (username.length > 30) return 'Username must be at most 30 characters';
    if (!_usernameRegex.hasMatch(username)) {
      return 'Username can only contain letters, numbers, - and _';
    }
    return null;
  }

  Future<void> _saveUsername() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) return;
    final error = _validateUsername(username);
    if (error != null) {
      setState(() => _usernameError = error);
      return;
    }
    setState(() {
      _isSaving = true;
      _usernameError = null;
      _saveError = null;
    });
    try {
      final updated = await widget.authRepository.updateProfile(username: username);
      if (mounted) {
        setState(() {
          _user = updated;
          _isSaving = false;
          _usernameError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _usernameError = 'Failed to update username: $e';
        });
      }
    }
  }

  Future<void> _saveGenres() async {
    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      final updated = await widget.authRepository.updateProfile(
        favoriteGenres: List.from(_selectedGenres),
      );
      if (mounted) {
        setState(() {
          _user = updated;
          _isSaving = false;
          _saveError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _saveError = 'Failed to update genres: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile picture
            Center(
              child: GestureDetector(
                onTap: _isSaving ? null : _pickAndUploadAvatar,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ProfileAvatar(
                      size: AvatarSize.large,
                      imageUrl: _user.avatarUrl,
                    ),
                    if (_isSaving)
                      Container(
                        width: AvatarSize.large.radius * 2,
                        height: AvatarSize.large.radius * 2,
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            size: 20,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to change photo',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (_user.avatarUrl != null &&
                _user.avatarUrl!.isNotEmpty) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: _isSaving ? null : _removeAvatar,
                child: Text(
                  'Remove photo',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),

            // Username
            Text(
              'Username',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(
                hintText: 'Letters, numbers, - and _ only (5–30 characters)',
                border: const OutlineInputBorder(),
                errorText: _usernameError,
              ),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_-]')),
              ],
              maxLength: 30,
              onChanged: (_) => setState(() => _usernameError = null),
              onSubmitted: (_) => _saveUsername(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveUsername,
                child: const Text('Save username'),
              ),
            ),
            const SizedBox(height: 32),

            // Favorite genres (optional)
            Text(
              'Favorite music genres (optional)',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _commonGenres.map((genre) {
                final selected = _selectedGenres.contains(genre);
                return FilterChip(
                  label: Text(genre),
                  selected: selected,
                  onSelected: (_) => _toggleGenre(genre),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveGenres,
                child: const Text('Save genres'),
              ),
            ),

            if (_saveError != null) ...[
              const SizedBox(height: 16),
              Text(
                _saveError!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],

            if (kDebugMode) ...[
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.bug_report),
                title: const Text('Debug menu'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const DebugMenuPage(),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 48),
            _LogoutButton(authRepository: widget.authRepository),
            
          ],
        ),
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
