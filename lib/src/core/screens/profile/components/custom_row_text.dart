import 'package:flutter/material.dart';

class CustomRowText extends StatelessWidget {
  final String text;
  const CustomRowText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () {},
      child: Row(
        children: [
          Text(
            text,
            style: theme.textTheme.headlineLarge,
          ),
          Expanded(
            child: Container(
              height: 15,
            ),
          ),
          Text(
            '>',
            style: theme.textTheme.headlineLarge,
          ),
        ],
      ),
    );
  }
}
