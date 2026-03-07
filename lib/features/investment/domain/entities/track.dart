class Track {
  final String id;
  final String artistId;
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
    this.artistId = '',
    this.artistImageUrl = '',
    this.youtubeUrl = '',
    this.videoAssetPath = '',
  });
}