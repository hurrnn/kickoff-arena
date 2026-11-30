import 'sparring_challenge.dart';

abstract final class SparringChallengeSampleData {
  static const pending = SparringChallengeDetails(
    challengeId: 'SPAR-2510-09',
    challengerName: 'Garuda Muda',
    opponentName: 'Spartan FC',
    opponentCaptain: 'Kapten Bagas (Spartan FC)',
    venue: 'GOR Futsal 35',
    floorType: 'Vinyl Pro',
    schedule: 'Jumat, 25 Okt 2024 • 19:00 - 21:00 WIB',
    durationHours: 2,
    totalCost: 200000,
    challengerShare: 100000,
    opponentShare: 100000,
    status: SparringChallengeStatus.waitingForOpponent,
  );

  static const accepted = SparringChallengeDetails(
    challengeId: 'SPAR-2510-09',
    challengerName: 'Garuda Muda',
    opponentName: 'Spartan FC',
    opponentCaptain: 'Kapten Bagas (Spartan FC)',
    venue: 'GOR Futsal 35',
    floorType: 'Vinyl Pro',
    schedule: 'Jumat, 25 Okt 2024 • 19:00 - 21:00 WIB',
    durationHours: 2,
    totalCost: 200000,
    challengerShare: 100000,
    opponentShare: 100000,
    status: SparringChallengeStatus.accepted,
  );
}
