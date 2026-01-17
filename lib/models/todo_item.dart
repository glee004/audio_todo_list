class TodoItem {
  final String id;
  final String title;
  bool isDone;
  final bool hasAudio;
  final String? audioFileName;
  final String? audioPath; // Local path to audio file
  final DateTime createdAt;

  TodoItem({
    required this.id,
    required this.title,
    this.isDone = false,
    this.hasAudio = false,
    this.audioFileName,
    this.audioPath,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone,
      'hasAudio': hasAudio,
      'audioFileName': audioFileName,
      'audioPath': audioPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'],
      title: json['title'],
      isDone: json['isDone'],
      hasAudio: json['hasAudio'] ?? false,
      audioFileName: json['audioFileName'],
      audioPath: json['audioPath'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
