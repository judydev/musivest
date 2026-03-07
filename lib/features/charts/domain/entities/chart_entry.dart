/// A ranked track from a charts/popularity API (e.g. Last.fm).
class ChartEntry {
  final int rank;
  final String trackName;
  final String artistName;
  final String artworkUrl;
  final int playCount;
  final int listeners;

  const ChartEntry({
    required this.rank,
    required this.trackName,
    required this.artistName,
    this.artworkUrl = '',
    this.playCount = 0,
    this.listeners = 0,
  });
}
