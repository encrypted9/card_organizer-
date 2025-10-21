class CardModel {
  int? id;
  String name; // Ace, 2, ... King
  String suit; // Hearts, Spades, Diamonds, Clubs
  String imageUrl;
  int? folderId;

  CardModel({
    this.id,
    required this.name,
    required this.suit,
    required this.imageUrl,
    this.folderId,
  });

  factory CardModel.fromMap(Map<String, dynamic> m) => CardModel(
        id: m['id'] as int?,
        name: m['name'] as String,
        suit: m['suit'] as String,
        imageUrl: m['image_url'] as String,
        folderId: m['folder_id'] as int?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'suit': suit,
        'image_url': imageUrl,
        'folder_id': folderId,
      };
}
