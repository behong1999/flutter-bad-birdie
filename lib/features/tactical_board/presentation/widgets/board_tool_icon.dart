import 'package:flutter/material.dart';

import '../../domain/models/board_tool.dart';

extension BoardToolIcon on BoardTool {
  Widget get icon => switch (this) {
    BoardTool.pencil => const Icon(Icons.edit_outlined),
    BoardTool.arrow => const Icon(Icons.trending_flat),
    BoardTool.shuttle => const ImageIcon(
      AssetImage('assets/images/shuttlecock.png'),
    ),
  };
}
