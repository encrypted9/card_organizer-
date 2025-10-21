import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/folder_model.dart';
import '../models/card_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    _db ??= await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'cards.db');
    var database = await openDatabase(path, version: 1, onCreate: _onCreate);
    return database;
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE folders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        suit TEXT NOT NULL,
        image_url TEXT,
        folder_id INTEGER,
        FOREIGN KEY(folder_id) REFERENCES folders(id) ON DELETE SET NULL
      )
    ''');

    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('folders', {'name': 'Hearts', 'timestamp': now});
    await db.insert('folders', {'name': 'Spades', 'timestamp': now});
    await db.insert('folders', {'name': 'Diamonds', 'timestamp': now});
    await db.insert('folders', {'name': 'Clubs', 'timestamp': now});

    // Small sample deck. Expand to 1-13 per suit later as needed.
    List<Map<String, String>> sampleCards = [
      {'name': 'Ace', 'suit': 'Hearts', 'image_url': 'https://example.com/ace_hearts.png'},
      {'name': 'King', 'suit': 'Spades', 'image_url': 'https://example.com/king_spades.png'},
      {'name': 'Queen', 'suit': 'Diamonds', 'image_url': 'https://example.com/queen_diamonds.png'},
      {'name': 'Jack', 'suit': 'Clubs', 'image_url': 'https://example.com/jack_clubs.png'},
    ];

    for (var c in sampleCards) {
      await db.insert('cards', {
        'name': c['name'],
        'suit': c['suit'],
        'image_url': c['image_url'],
        'folder_id': null,
      });
    }
  }

  // Folder CRUD
  Future<List<FolderModel>> getFolders() async {
    final database = await db;
    final res = await database.query('folders', orderBy: 'id');
    return res.map((m) => FolderModel.fromMap(m)).toList();
  }

  Future<int> insertFolder(FolderModel f) async {
    final database = await db;
    return await database.insert('folders', f.toMap());
  }

  Future<int> updateFolder(FolderModel f) async {
    final database = await db;
    return await database.update('folders', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  }

  Future<int> deleteFolder(int id) async {
    final database = await db;
    await database.update('cards', {'folder_id': null}, where: 'folder_id = ?', whereArgs: [id]);
    return await database.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  // Card CRUD
  Future<List<CardModel>> getCards({int? folderId}) async {
    final database = await db;
    final res = folderId == null
        ? await database.query('cards')
        : await database.query('cards', where: 'folder_id = ?', whereArgs: [folderId]);
    return res.map((m) => CardModel.fromMap(m)).toList();
  }

  Future<int> insertCard(CardModel c) async {
    final database = await db;
    return await database.insert('cards', c.toMap());
  }

  Future<int> updateCard(CardModel c) async {
    final database = await db;
    return await database.update('cards', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCard(int id) async {
    final database = await db;
    return await database.delete('cards', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countCardsInFolder(int folderId) async {
    final database = await db;
    final res = Sqflite.firstIntValue(await database.rawQuery(
      'SELECT COUNT(*) FROM cards WHERE folder_id = ?',
      [folderId],
    ));
    return res ?? 0;
  }
}
