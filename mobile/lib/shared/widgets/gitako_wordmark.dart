import 'package:flutter/material.dart';

import '../../core/theme.dart';

class GitakoWordmark extends StatelessWidget {
  const GitakoWordmark({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Gitako',
      style: TextStyle(
        color: GitakoColors.brand,
        fontWeight: FontWeight.w700,
        fontSize: size,
      ),
    );
  }
}
