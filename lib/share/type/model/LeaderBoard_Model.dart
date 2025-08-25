class LeaderboardItem {
  final int rank;
  final String userId;
  final String username;
  final String avatar;
  final String level;
  final int totalScore;

  LeaderboardItem({
    required this.rank,
    required this.userId,
    required this.username,
    required this.avatar,
    required this.level,
    required this.totalScore,
  });

  factory LeaderboardItem.fromJson(Map<String, dynamic> json) {
    return LeaderboardItem(
      rank: json['rank'],
      userId: json['userId'],
      username: json['username'],
      avatar: json['avatar'],
      level: json['level'],
      totalScore: json['totalScore'],
    );
  }
}
