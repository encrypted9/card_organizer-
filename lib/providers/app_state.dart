import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/folder_model.dart';
import '../models/card_model.dart';

class AppState extends ChangeNotifier {
  List<FolderModel> folders = [];
  Map<int, List<CardModel>> folderCards = {};

  AppState() {
    _loadAll();
  }

  Future<void> _loadAll() async {
    folders = await DatabaseHelper.instance.getFolders();
    for (var f in folders) {
      folderCards[f.id!] = await DatabaseHelper.instance.getCards(folderId: f.id);
    }
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await _loadAll();
  }

  Future<void> refreshFolder(int folderId) async {
    folderCards[folderId] = await DatabaseHelper.instance.getCards(folderId: folderId);
    notifyListeners();
  }

  Future<void> addCardToFolder(CardModel c, int folderId) async {
    final count = await DatabaseHelper.instance.countCardsInFolder(folderId);
    if (count >= 6) throw Exception('FolderLimitExceeded');
    c.folderId = folderId;
    if (c.id == null) {
      await DatabaseHelper.instance.insertCard(c);
    } else {
      await DatabaseHelper.instance.updateCard(c);
    }
    await refreshFolder(folderId);
  }

  Future<void> removeCardFromFolder(int cardId, int folderId) async {
    var cardList = await DatabaseHelper.instance.getCards(folderId: folderId);
    var c = cardList.firstWhere((e) => e.id == cardId);
    c.folderId = null;
    await DatabaseHelper.instance.updateCard(c);
    await refreshFolder(folderId);
  }
}
