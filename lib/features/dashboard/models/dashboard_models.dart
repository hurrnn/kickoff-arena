class DashboardPlayer {
  const DashboardPlayer({
    required this.number,
    required this.name,
    required this.position,
    this.isCaptain = false,
  });

  final String number;
  final String name;
  final String position;
  final bool isCaptain;
}

class DashboardBenchPlayer {
  const DashboardBenchPlayer({
    required this.number,
    required this.name,
    required this.position,
  });

  final String number;
  final String name;
  final String position;
}
