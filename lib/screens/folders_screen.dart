import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'cards_screen.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      body: RefreshIndicator(
        onRefresh: () async => await state.refreshAll(),
        child: ListView.builder(
          itemCount: state.folders.length,
          itemBuilder: (context, index) {
            final f = state.folders[index];
            final count = state.folderCards[f.id!]?.length ?? 0;
            final previewUrl = state.folderCards[f.id!]?.isNotEmpty == true
                ? state.folderCards[f.id!]![0].imageUrl
                : null;
            return ListTile(
              leading: previewUrl != null
                  ? Image.network(previewUrl, width: 48, height: 48, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                  : const Icon(Icons.folder),
              title: Text(f.name),
              subtitle: Text('$count cards'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CardsScreen(folder: f))),
            );
          },
        ),
      ),
    );
  }
}
