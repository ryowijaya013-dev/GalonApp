import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final bool withAction;

  const SectionTitle({super.key, required this.title, this.withAction = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          if (withAction)
            TextButton(onPressed: () {}, child: const Text("See more"))
        ],
      ),
    );
  }
}
