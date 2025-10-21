import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../db/database_helper.dart';

class AddEditCardScreen extends StatefulWidget {
  final CardModel? card;
  final int? folderId;
  const AddEditCardScreen({Key? key, this.card, this.folderId}) : super(key: key);

  @override
  State<AddEditCardScreen> createState() => _AddEditCardScreenState();
}

class _AddEditCardScreenState extends State<AddEditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _suitCtrl;
  late TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.card?.name ?? '');
    _suitCtrl = TextEditingController(text: widget.card?.suit ?? 'Hearts');
    _urlCtrl = TextEditingController(text: widget.card?.imageUrl ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _suitCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final c = CardModel(
      id: widget.card?.id,
      name: _nameCtrl.text.trim(),
      suit: _suitCtrl.text.trim(),
      imageUrl: _urlCtrl.text.trim(),
      folderId: widget.folderId ?? widget.card?.folderId,
    );

    if (c.id == null) {
      await DatabaseHelper.instance.insertCard(c);
    } else {
      await DatabaseHelper.instance.updateCard(c);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.card == null ? 'Add Card' : 'Edit Card')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: _suitCtrl, decoration: const InputDecoration(labelText: 'Suit'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: _urlCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _save, child: const Text('Save'))
            ],
          ),
        ),
      ),
    );
  }
}
