// models/detection_history.dart
class HistoryItem {
  String id;
  String imagePath; // Added
  List<Map<String, dynamic>> messages;
  String date;
  String month;
  String time;
  int categoryId; // Added

  HistoryItem({
    required this.id,
    required this.imagePath,
    required this.messages,
    required this.date,
    required this.month,
    required this.time,
    required this.categoryId,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      imagePath: json['imagePath'] ?? '',
      messages: List<Map<String, dynamic>>.from(json['messages'] ?? []),
      date: json['date'] ?? '',
      month: json['month'] ?? '',
      time: json['time'] ?? '',
      categoryId: json['categoryId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'messages': messages,
      'date': date,
      'month': month,
      'time': time,
      'categoryId': categoryId,
    };
  }
}