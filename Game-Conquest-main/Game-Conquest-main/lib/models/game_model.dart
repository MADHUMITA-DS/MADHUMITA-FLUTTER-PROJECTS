class GameModel {
  final String id;
  final String title;
  final String description;
  final String difficulty;
  final String algorithm;
  final bool isAvailable;
  final GameColor color;
  final String category;
  final int playerCount;
  final double rating;

  const GameModel({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.algorithm,
    required this.isAvailable,
    required this.color,
    required this.category,
    required this.playerCount,
    required this.rating,
  });

  factory GameModel.fromJson(Map<String, dynamic> json) {
    return GameModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      difficulty: json['difficulty'],
      algorithm: json['algorithm'],
      isAvailable: json['isAvailable'],
      color: GameColor.values.firstWhere(
        (e) => e.name == json['color'],
        orElse: () => GameColor.blue,
      ),
      category: json['category'],
      playerCount: json['playerCount'],
      rating: json['rating']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'algorithm': algorithm,
      'isAvailable': isAvailable,
      'color': color.name,
      'category': category,
      'playerCount': playerCount,
      'rating': rating,
    };
  }
}

enum GameColor {
  green,
  blue,
  red,
  orange,
  purple,
}