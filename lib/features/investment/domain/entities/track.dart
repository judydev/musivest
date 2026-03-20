class Track {
  final String id;
  final String artistId;
  final String artworkUrl;
  final String artistName;
  final String trackName;
  final String artistImageUrl;
  final String youtubeUrl;
  final String videoAssetPath;
  /// Path to local audio asset (e.g. assets/media/audios/foo.wav) for preview playback.
  final String autoAssetPath;
  /// Spotify popularity (0-100) for this track. Used as base for % growth when history unavailable.
  final int? popularity;
  final int? investorCount;

  Track({
    required this.id,
    required this.artworkUrl,
    required this.artistName,
    required this.trackName,
    this.artistId = '',
    this.artistImageUrl = '',
    this.youtubeUrl = '',
    this.videoAssetPath = '',
    this.autoAssetPath = '',
    this.popularity,
    this.investorCount,
  });
}