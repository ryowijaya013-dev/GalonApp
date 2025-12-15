import 'package:flutter/material.dart';

class EmptyStateBox extends StatelessWidget {
  final String message;
  const EmptyStateBox({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: Text(message, style: const TextStyle(color: Colors.grey)),
    );
  }
}
