import 'package:flutter/material.dart';

import '../../model/category.dart';
import '../../model/wallet.dart';

class SimpleInput {
  const SimpleInput({
    required this.name,
    required this.amount,
    this.note,
    this.category,
    this.wallet,
  });

  final String name;
  final double amount;
  final String? note;
  final Category? category;
  final Wallet? wallet;
}


Future<SimpleInput?> showSimpleInputDialog(
  BuildContext context, {
  required String title,
  required String amountLabel,
  String? nameLabel,
  String? subtitle,
  String? noteLabel,
  bool allowZero = false,
  List<Category> categories = const [],
  String? defaultCategoryName,
  List<Wallet> wallets = const [],
}) {
  return showDialog<SimpleInput>(
    context: context,
    builder: (context) => _SimpleInputDialog(
      title: title,
      amountLabel: amountLabel,
      nameLabel: nameLabel,
      subtitle: subtitle,
      noteLabel: noteLabel,
      allowZero: allowZero,
      categories: categories,
      defaultCategoryName: defaultCategoryName,
      wallets: wallets,
    ),
  );
}

class _SimpleInputDialog extends StatefulWidget {
  const _SimpleInputDialog({
    required this.title,
    required this.amountLabel,
    required this.nameLabel,
    required this.subtitle,
    required this.noteLabel,
    required this.allowZero,
    required this.categories,
    required this.defaultCategoryName,
    required this.wallets,
  });

  final String title;
  final String amountLabel;
  final String? nameLabel;
  final String? subtitle;
  final String? noteLabel;
  final bool allowZero;
  final List<Category> categories;
  final String? defaultCategoryName;
  final List<Wallet> wallets;

  @override
  State<_SimpleInputDialog> createState() => _SimpleInputDialogState();
}

class _SimpleInputDialogState extends State<_SimpleInputDialog> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Wallet? _wallet;
  Category? _category;

  @override
  void initState() {
    super.initState();
    if (widget.wallets.isNotEmpty) {
      _wallet = widget.wallets.first;
    }

    for (final category in widget.categories) {
      if (category.name == widget.defaultCategoryName) {
        _category = category;
        break;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 8),
      contentPadding: const EdgeInsets.fromLTRB(28, 8, 28, 12),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              widget.subtitle!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.nameLabel != null) ...[
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: widget.nameLabel),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a name'
                    : null,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _amount,
              decoration: InputDecoration(
                labelText: widget.amountLabel,
                prefixText: '\$ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                final number = double.tryParse(value?.trim() ?? '');
                if (number == null ||
                    !number.isFinite ||
                    (widget.allowZero ? number < 0 : number <= 0)) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),
            if (widget.categories.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<Category>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: widget.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                validator: (value) =>
                    value == null ? 'Choose a category' : null,
                onChanged: (value) => setState(() => _category = value),
              ),
            ],
            if (widget.noteLabel != null) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                decoration: InputDecoration(labelText: widget.noteLabel),
                maxLines: 2,
              ),
            ],
            if (widget.wallets.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<Wallet>(
                initialValue: _wallet,
                decoration: const InputDecoration(labelText: 'From wallet'),
                items: widget.wallets
                    .map(
                      (wallet) => DropdownMenuItem(
                        value: wallet,
                        child: Text(wallet.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _wallet = value),
              ),
            ],
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: FilledButton(onPressed: _save, child: const Text('Save')),
            ),
          ],
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      SimpleInput(
        name: _name.text.trim(),
        amount: double.parse(_amount.text.trim()),
        note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        category: _category,
        wallet: _wallet,
      ),
    );
  }
}
