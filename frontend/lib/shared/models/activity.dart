class Activity {
  final String id;
  final String title;
  final String description;
  final String timestamp;
  final String type;
  final String? link;

  Activity({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
    this.link, // Make link optional
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      timestamp: json['timestamp'] as String,
      type: json['type'] as String,
      link: json['link'] as String?, // Safely cast to nullable String
    );
  }
}
