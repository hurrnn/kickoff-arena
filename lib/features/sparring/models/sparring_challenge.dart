enum SparringChallengeStatus { waitingForOpponent, accepted }

class SparringChallengeDetails {
  const SparringChallengeDetails({
    required this.challengeId,
    required this.challengerName,
    required this.opponentName,
    required this.opponentCaptain,
    required this.venue,
    required this.floorType,
    required this.schedule,
    required this.durationHours,
    required this.totalCost,
    required this.challengerShare,
    required this.opponentShare,
    required this.status,
  });

  final String challengeId;
  final String challengerName;
  final String opponentName;
  final String opponentCaptain;
  final String venue;
  final String floorType;
  final String schedule;
  final int durationHours;
  final int totalCost;
  final int challengerShare;
  final int opponentShare;
  final SparringChallengeStatus status;
}
