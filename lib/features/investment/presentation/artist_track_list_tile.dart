import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';

class ArtistTrackListTile extends StatelessWidget {
  const ArtistTrackListTile({
    super.key,
    required this.artistName,
    required this.trackName,
    this.imageUrl,
    this.trailing,
    this.contentPadding,
  });

  final String artistName;
  final String trackName;
  final String? imageUrl;
  final Widget? trailing;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: contentPadding,
      leading: ProfileAvatar(
        size: AvatarSize.small,
        imageUrl: imageUrl,
      ),
      title: Text(
        artistName.isNotEmpty ? artistName : 'Artist Name',
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Icon(Icons.music_note, size: 14),
          Text(
            trackName.isNotEmpty ? trackName : 'Track Name',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      trailing: trailing,
    );
  }
}
