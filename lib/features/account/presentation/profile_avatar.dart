import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final AvatarSize size;
  const ProfileAvatar({super.key, this.size = AvatarSize.medium});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size.radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.person,
        size: size.radius,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}

enum AvatarSize {
  small(24), medium(48), large(96);

  final double radius;

  const AvatarSize(this.radius);
}