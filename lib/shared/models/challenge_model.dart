enum ChallengeStatus { pending, active, completed, failed }

class ChallengeModel {
  final String id, templateId, title, description, icon;
  final int targetMinutes, targetSessions, pointsReward;
  final ChallengeStatus status;
  final int progressMinutes, progressSessions;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ChallengeModel({
    required this.id,
    required this.templateId,
    required this.title,
    required this.description,
    required this.icon,
    this.targetMinutes = 25,
    this.targetSessions = 1,
    required this.pointsReward,
    this.status = ChallengeStatus.pending,
    this.progressMinutes = 0,
    this.progressSessions = 0,
    required this.createdAt,
    this.completedAt,
  });

  bool get isCompleted => status == ChallengeStatus.completed;
  bool get isSessionBased => targetSessions > 1;
  double get progress => isSessionBased
      ? (progressSessions / targetSessions).clamp(0.0, 1.0)
      : (progressMinutes / targetMinutes).clamp(0.0, 1.0);
  String get progressLabel => isSessionBased
      ? '\$progressSessions / \$targetSessions sessions'
      : '\$progressMinutes / \$targetMinutes min';

  ChallengeModel copyWith({
    ChallengeStatus? status,
    int? progressMinutes,
    int? progressSessions,
    DateTime? completedAt,
  }) => ChallengeModel(
    id: id,
    templateId: templateId,
    title: title,
    description: description,
    icon: icon,
    targetMinutes: targetMinutes,
    targetSessions: targetSessions,
    pointsReward: pointsReward,
    status: status ?? this.status,
    progressMinutes: progressMinutes ?? this.progressMinutes,
    progressSessions: progressSessions ?? this.progressSessions,
    createdAt: createdAt,
    completedAt: completedAt ?? this.completedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'templateId': templateId,
    'title': title,
    'description': description,
    'icon': icon,
    'targetMinutes': targetMinutes,
    'targetSessions': targetSessions,
    'pointsReward': pointsReward,
    'status': status.name,
    'progressMinutes': progressMinutes,
    'progressSessions': progressSessions,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory ChallengeModel.fromJson(Map<String, dynamic> j) => ChallengeModel(
    id: j['id'] as String,
    templateId: j['templateId'] as String,
    title: j['title'] as String,
    description: j['description'] as String,
    icon: j['icon'] as String,
    targetMinutes: j['targetMinutes'] as int? ?? 25,
    targetSessions: j['targetSessions'] as int? ?? 1,
    pointsReward: j['pointsReward'] as int? ?? 100,
    status: ChallengeStatus.values.firstWhere(
      (e) => e.name == j['status'],
      orElse: () => ChallengeStatus.pending,
    ),
    progressMinutes: j['progressMinutes'] as int? ?? 0,
    progressSessions: j['progressSessions'] as int? ?? 0,
    createdAt: DateTime.parse(j['createdAt'] as String),
    completedAt: j['completedAt'] != null
        ? DateTime.parse(j['completedAt'] as String)
        : null,
  );
}
