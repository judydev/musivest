import 'package:flutter/material.dart';

enum TrackArtworkOrientation {
  portrait,
  landscape,
}

class TrackArtwork extends StatelessWidget {
  const TrackArtwork({
    super.key,
    this.imageUrl,
    this.size = TrackArtworkSize.medium,
    this.orientation = TrackArtworkOrientation.portrait,
  });

  final String? imageUrl;
  final TrackArtworkSize size;
  final TrackArtworkOrientation orientation;

  @override
  Widget build(BuildContext context) {
    final baseWidth = size.width;
    final baseHeight = size.height;

    // Portrait uses width x height (4:5). Landscape swaps them (5:4).
    final w = orientation == TrackArtworkOrientation.portrait ? baseWidth : baseHeight;
    final h = orientation == TrackArtworkOrientation.portrait ? baseHeight : baseWidth;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(context, w, h),
      );
    }
    return _placeholder(context, w, h);
  }

  Widget _placeholder(BuildContext context, double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.music_note,
        size: 40,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

enum TrackArtworkSize {
  large(200),
  medium(120);

  const TrackArtworkSize(this.width);

  final double width;

  /// 4:5 width to height ratio.
  double get height => width * 5 / 4;
}