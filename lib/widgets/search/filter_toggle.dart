import 'package:flutter/material.dart';

typedef FilterToggleCallback = void Function(bool? value);

class FilterToggle extends StatelessWidget {
  final String title;
  final bool? filterState;
  final Iterable<dynamic> items;
  final bool enabled;
  final FilterToggleCallback onToggle;
  final FilterToggleCallback onLongPress;

  const FilterToggle({
    super.key,
    required this.title,
    required this.filterState,
    required this.items,
    required this.onToggle,
    required this.onLongPress,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: items.isNotEmpty && enabled,
      leading: _leadingIcon(),
      trailing: Text(items.length.toString()),
      title: Text(title),
      onTap: () => onToggle(_toggleTap()),
      onLongPress: () => onLongPress(_toggleLongPress()),
    );
  }

  Widget _leadingIcon() {
    return Icon(filterState != null
        ? filterState!
            ? Icons.visibility_rounded
            : Icons.visibility_off_outlined
        : Icons.visibility_outlined);
  }

  bool? _toggleLongPress() {
    return false;
  }

  bool? _toggleTap() {
    return filterState == null ? true : null;
  }
}
