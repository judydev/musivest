import 'package:flutter/material.dart';

class Dropdown extends StatefulWidget {
  const Dropdown({
    super.key,
    required this.items,
    this.value,
    this.hintText,
    required this.onChanged,
    this.width = 90,
  });

  /// Available options.
  final List<String> items;

  /// Currently selected value (must be in [items] or null).
  final String? value;

  /// Optional hint when no value is selected.
  final String? hintText;

  /// Called when the user selects a new value.
  final ValueChanged<String?> onChanged;

  /// Optional fixed width constraint, defaults to 200.
  final double width;

  @override
  State<Dropdown> createState() => _DropdownState();
}

class _DropdownState extends State<Dropdown> {
  late String? _selected = widget.value;

  @override
  void didUpdateWidget(covariant Dropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _selected = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: DropdownButton<String>(
        value: _selected ?? (widget.items.contains(widget.value) ? widget.value : null),
        icon: const Icon(Icons.keyboard_arrow_down),
        // Dropdown menu items: left-aligned
        items: widget.items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: const TextStyle(color: Colors.black),
                  textAlign: TextAlign.left,
                ),
              ),
            )
            .toList(),
        // Selected text: right-aligned
        selectedItemBuilder: (context) {
          return widget.items.map<Widget>((item) {
            return Align(
              alignment: Alignment.centerRight,
              child: Text(
                item,
                style: const TextStyle(color: Colors.black),
                textAlign: TextAlign.right,
              ),
            );
          }).toList();
        },
        hint: widget.hintText != null
            ? Text(
                widget.hintText!,
                style: const TextStyle(color: Colors.black),
                textAlign: TextAlign.left,
              )
            : null,
        style: const TextStyle(
          color: Colors.black,
        ),
        underline: const SizedBox(),
        onChanged: (value) {
          setState(() => _selected = value);
          widget.onChanged(value);
        },
        isExpanded: true,
      ),
    );
  }
}