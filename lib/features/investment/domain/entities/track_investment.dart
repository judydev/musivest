import 'package:musivest/features/investment/domain/entities/track.dart';

class TrackInvestments {
  final String id;
  final Track track;
  final String userId;
  List<TrackInvestment> trackInvestments;

  TrackInvestments({
    required this.id,
    required this.track,
    required this.userId,
    required this.trackInvestments,
  });
}

class TrackInvestment {
  final String id;
  final double investmentAmount;
  final DateTime investmentDate;

  TrackInvestment({
    required this.id,
    required this.investmentAmount,
    required this.investmentDate,
  });
}