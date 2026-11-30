import 'package:flutter/material.dart';

enum SparringFilter { all, nearby, split, losingPays }

class SparringMatch {
  const SparringMatch({
    required this.teamName,
    required this.initials,
    required this.level,
    required this.rating,
    required this.matchCount,
    required this.venue,
    required this.schedule,
    required this.paymentLabel,
    required this.distanceKm,
    required this.accentColor,
    this.opponentName,
    this.isOutgoing = false,
    this.isVerified = false,
    this.isSplitPayment = false,
  });

  final String teamName;
  final String initials;
  final String level;
  final double rating;
  final int matchCount;
  final String venue;
  final String schedule;
  final String paymentLabel;
  final double distanceKm;
  final Color accentColor;
  final String? opponentName;
  final bool isOutgoing;
  final bool isVerified;
  final bool isSplitPayment;
}
