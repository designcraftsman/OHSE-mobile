class Alert {
  final String id;
  final String title;
  final String description;
  final String date;
  final String severity;
  final String link;

  Alert({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.severity,
    required this.link,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      date: json['date'] as String,
      severity: json['severity'] as String,
      link: json['link'] as String,
    );
  }
}
