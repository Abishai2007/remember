import 'package:flutter/material.dart';

/// Dialog for editing the name of a label
class LabelSelectDialog extends StatelessWidget {
  LabelSelectDialog(this.selectedVerses);
  final List<int> selectedVerses;

  @override
  Widget build(BuildContext ctx) {
    return SimpleDialog(
      children: _optionList(),
    );
  }

  List<Widget> _optionList() {
    final items = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
    return items.map((item) => _option()).toList();
  }

  Widget _option() => CheckboxListTile(
        title: const Text('Animate Slowly'),
        value: true,
        onChanged: (bool value) {
//          setState(() {});

        },
        secondary: const Icon(Icons.label),
      );
}
