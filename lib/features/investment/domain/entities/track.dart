class Track {
  final String id;
  final String artworkUrl;
  final String artistName;
  final String trackName;
  final String artistImageUrl;
  final String youtubeUrl;
  final String videoAssetPath;

  Track({
    required this.id,
    required this.artworkUrl,
    required this.artistName,
    required this.trackName,
    this.artistImageUrl = '',
    this.youtubeUrl = '',
    this.videoAssetPath = '',
  });
}