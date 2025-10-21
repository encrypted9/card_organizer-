class FolderModel {
  int? id;
  String name;
  int timestamp;

  FolderModel({this.id, required this.name, required this.timestamp});

  factory FolderModel.fromMap(Map<String, dynamic> m) => FolderModel(
        id: m['id'] as int?,
        name: m['name'] as String,
        timestamp: m['timestamp'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'timestamp': timestamp,
      };
}
