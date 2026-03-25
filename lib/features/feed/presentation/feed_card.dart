import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:musivest/features/account/presentation/profile_avatar.dart';
import 'package:musivest/features/investment/data/cache/track_popularity_cache.dart';
import 'package:musivest/features/investment/domain/entities/track.dart';
import 'package:musivest/features/investment/presentation/line_chart.dart';
import 'package:musivest/features/investment/domain/services/investment_service.dart';
import 'package:musivest/features/investment/domain/entities/track_investment.dart';
import 'package:musivest/features/investment/presentation/invest_button.dart';
import 'package:video_player/video_player.dart';

const _kInvestmentCountIcon = 'assets/icons/investment_count_icon.png';
const _kInvestmentGrowthIcon = 'assets/icons/investment_growth_icon.png';

class FeedCard extends StatelessWidget {
  const FeedCard({
    super.key,
    required this.trackInvestments,
    this.investorCount,
  });

  final TrackInvestments trackInvestments;

  /// When provided, shows this as the "Investments" count (number of users who
  /// invested in this track). Otherwise falls back to a placeholder.
  final int? investorCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final track = trackInvestments.track;

    final investments = investorCount ??
        trackInvestments.trackInvestments.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                ProfileAvatar(
                  size: AvatarSize.small,
                  imageUrl: track.artistImageUrl.isNotEmpty ? track.artistImageUrl : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        track.artistName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        track.trackName,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                InvestButton(track: track),
              ],
            ),
          ),
          // Track media: tap preview to start playback.
          _TrackMedia(track: track),
          // Bottom stats row: icon + investments | icon + growth %.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      _kInvestmentCountIcon,
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$investments',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                FutureBuilder<List<ChartPoint>>(
                  future: TrackPopularityCache.instance.getOrFetch(track.id),
                  builder: (context, snapshot) {
                    double? data;
                    if (snapshot.hasData && snapshot.data!.length >= 2) {
                      final points = snapshot.data!;
                      final first = points.first.amount;
                      final last = points.last.amount;
                      if (first != 0) {
                        data = InvestmentService()
                            .calculateTrackPopularityChangePercentage(
                          currentPopularity: last,
                          entryPopularity: first,
                        );
                      }
                    }
                    final value = data == null
                        ? '—'
                        : '${data >= 0 ? '+' : ''}${data.toStringAsFixed(2)}%';
                    final isPositive = data != null && data >= 0;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          _kInvestmentGrowthIcon,
                          width: 20,
                          height: 20,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          value,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: data == null
                                ? theme.colorScheme.onSurfaceVariant
                                : (isPositive
                                    ? const Color(0xFF0D9488)
                                    : Colors.red),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackMedia extends StatefulWidget {
  const _TrackMedia({required this.track});

  final Track track;

  @override
  State<_TrackMedia> createState() => _TrackMediaState();
}

class _TrackMediaState extends State<_TrackMedia> {
  VideoPlayerController? _controller;
  AudioPlayer? _audioPlayer;
  PlayerState _audioState = PlayerState.stopped;

  @override
  void initState() {
    super.initState();
    if (widget.track.videoAssetPath.isNotEmpty) {
      _controller = VideoPlayerController.asset(widget.track.videoAssetPath)
        ..initialize().then((_) => setState(() {}));
    } else if (widget.track.autoAssetPath.isNotEmpty) {
      _audioPlayer = AudioPlayer()
        ..onPlayerStateChanged.listen((state) {
          if (mounted) setState(() => _audioState = state);
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    if (_audioPlayer == null || widget.track.autoAssetPath.isEmpty) return;
    final path = widget.track.autoAssetPath.startsWith('assets/')
        ? widget.track.autoAssetPath.substring(7)
        : widget.track.autoAssetPath;
    if (_audioState == PlayerState.playing) {
      await _audioPlayer!.pause();
    } else {
      await _audioPlayer!.play(AssetSource(path));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.track.videoAssetPath.isNotEmpty && _controller != null) {
      if (!_controller!.value.isInitialized) {
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: Container(
            color: theme.colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          ),
        );
      }
      return AspectRatio(
        aspectRatio: _controller!.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller!),
            Center(
              child: IconButton(
                icon: Icon(
                  _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                  size: 48,
                ),
                onPressed: () {
                  setState(() {
                    _controller!.value.isPlaying
                        ? _controller!.pause()
                        : _controller!.play();
                  });
                },
              ),
            ),
          ],
        ),
      );
    }

    // When no video, show cover art (artworkUrl or artist image as fallback)
    final imageUrl = widget.track.artworkUrl.isNotEmpty
        ? widget.track.artworkUrl
        : (widget.track.artistImageUrl.isNotEmpty
            ? widget.track.artistImageUrl
            : null);
    final hasAudio = widget.track.autoAssetPath.isNotEmpty;

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          imageUrl != null
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _mediaFallback(theme),
                )
              : _mediaFallback(theme),
          if (hasAudio)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _toggleAudio,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _audioState == PlayerState.playing
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mediaFallback(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.music_note,
        color: theme.colorScheme.onSurfaceVariant,
        size: 40,
      ),
    );
  }
}

