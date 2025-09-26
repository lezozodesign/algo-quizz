
class UserStats {
  final int totalPoints;
  final List<PhaseStats> phases;

  UserStats({
    required this.totalPoints,
    required this.phases,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      totalPoints: json['total_points'] ?? 0,
      phases: (json['phases'] as List<dynamic>?)
              ?.map((p) => PhaseStats.fromJson(p))
              .toList() ??
          [],
    );
  }
}

class PhaseStats {
  final String phaseName;
  final int points;

  PhaseStats({
    required this.phaseName,
    required this.points,
  });

  factory PhaseStats.fromJson(Map<String, dynamic> json) {
    return PhaseStats(
      phaseName: json['phase_name'] ?? 'Inconnu',
      points: json['points'] ?? 0,
    );
  }
}