import 'package:flutter/material.dart';

/// A reusable search button widget that calls the provided [onSearch] callback when tapped.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key, required this.onSearch});

  /// The callback function to be executed when the button is pressed.
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.search, size: 32, color: Colors.grey[600]),
      onPressed: onSearch,
      tooltip: 'Search',
    );
  }
}