import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/folder_model.dart';
import '../providers/app_state.dart';
import '../db/database_helper.dart';
import 'add_edit_card_screen.dart';

class CardsScreen extends StatelessWidget {
  final FolderModel folder;
  const CardsScreen({Key? key, required this.folder}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final cards = state.folderCards[folder.id!] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(folder.name)),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final c = cards[index];
          return Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: c.imageUrl.isNotEmpty
                      ? Image.network(c.imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                      : const Icon(Icons.image),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('${c.name} of ${c.suit}'),
                ),
                ButtonBar(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () async {
                        // delete card permanently
                        await DatabaseHelper.instance.deleteCard(c.id!);
                        await state.refreshFolder(folder.id!);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditCardScreen(card: c)));
                        await state.refreshFolder(folder.id!);
                      },
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          // Add new card (or choose from deck): open add screen with folderId prefilled
          await Navigator.push(context, MaterialPageRoute(builder: (_) => AddEditCardScreen(folderId: folder.id)));
          await state.refreshFolder(folder.id!);
        },
      ),
    );
  }
}
