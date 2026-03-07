import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final AvatarSize size;
  final String? imageUrl;

  const ProfileAvatar({
    super.key,
    this.size = AvatarSize.medium,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasUrl = imageUrl != null && imageUrl!.isNotEmpty;

    return CircleAvatar(
      radius: size.radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      backgroundImage: hasUrl ? NetworkImage(imageUrl!) : null,
      child: !hasUrl
          ? Icon(
              Icons.person,
              size: size.radius,
              color: theme.colorScheme.onPrimaryContainer,
            )
          : null,
    );
  }
}

enum AvatarSize {
  small(24), medium(48), large(96);

  final double radius;

  const AvatarSize(this.radius);
}