import 'package:flutter/material.dart';
import 'package:musivest/core/theme.dart';
import 'package:musivest/features/auth/data/datasources/supabase_auth_provider.dart';
import '../data/repositories/follow_repository.dart';

class FollowButton extends StatefulWidget {
  const FollowButton({
    super.key,
    required this.userId,
    this.followRepository,
  });

  /// The user ID to follow/unfollow (must be a valid Supabase users.id).
  final String userId;

  final FollowRepository? followRepository;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late final FollowRepository _repo;
  bool _isFollowing = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _repo = widget.followRepository ?? FollowRepository();
    _loadFollowingState();
  }

  @override
  void didUpdateWidget(covariant FollowButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _loadFollowingState();
    }
  }

  Future<void> _loadFollowingState() async {
    try {
      final following = await _repo.isFollowing(widget.userId);
      if (mounted) setState(() => _isFollowing = following);
    } catch (_) {
      if (mounted) setState(() => _isFollowing = false);
    }
  }

  Future<void> _toggleFollow() async {
    if (!SupabaseAuthProvider.isNonAnonymousUser) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in with a non-anonymous account.'),
        ),
      );
      return;
    }

    if (_loading) return;
    setState(() => _loading = true);
    try {
      if (_isFollowing) {
        await _repo.unfollow(widget.userId);
        if (mounted) {
          setState(() => _isFollowing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unfollowed')),
          );
        }
      } else {
        await _repo.follow(widget.userId);
        if (mounted) {
          setState(() => _isFollowing = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Followed!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e is Exception ? e.toString() : 'Failed to update')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        foregroundColor: themeTeal,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
      ),
      onPressed: _loading ? null : _toggleFollow,
      child: _loading
          ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(_isFollowing ? 'Followed' : 'Follow'),
    );
  }
}
