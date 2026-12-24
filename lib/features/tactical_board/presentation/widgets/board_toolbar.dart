import 'package:flutter/material.dart';
import '../../../../core/extensions/l10n_extension.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/board_tool.dart';
import 'board_tool_icon.dart';

class BoardToolbar extends StatelessWidget {
  const BoardToolbar({
    required this.activeTool,
    required this.activeColor,
    required this.canUndo,
    required this.canRedo,
    required this.strokeColors,
    required this.onToolSelected,
    required this.onColorSelected,
    required this.onUndo,
    required this.onRedo,
    required this.onClear,
    super.key,
  });

  final BoardTool activeTool;
  final Color activeColor;
  final bool canUndo;
  final bool canRedo;
  final List<Color> strokeColors;
  final ValueChanged<BoardTool> onToolSelected;
  final ValueChanged<Color> onColorSelected;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onClear;

  static const _buttonConstraints = BoxConstraints(minWidth: 40, minHeight: 40);
  static const _buttonPadding = EdgeInsets.zero;
  static const _iconSize = 20.0;

  String _toolTooltip(BoardTool tool, AppLocalizations l10n) => switch (tool) {
    BoardTool.pencil => l10n.toolPencil,
    BoardTool.arrow => l10n.toolArrow,
    BoardTool.shuttle => l10n.toolShuttle,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ColoredBox(
      color: cs.surfaceContainerHighest,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              // Tool selection
              ...BoardTool.values.map((tool) {
                final active = tool == activeTool;
                return IconButton(
                  constraints: _buttonConstraints,
                  padding: _buttonPadding,
                  iconSize: _iconSize,
                  icon: tool.icon,
                  color: active ? cs.primary : cs.onSurfaceVariant,
                  style: active
                      ? IconButton.styleFrom(
                          backgroundColor: cs.primaryContainer,
                        )
                      : null,
                  tooltip: _toolTooltip(tool, l10n),
                  onPressed: () => onToolSelected(tool),
                );
              }),
              const SizedBox(width: 4),
              // Color palette
              Expanded(
                child: _ColorPalette(
                  colors: strokeColors,
                  activeColor: activeColor,
                  onColorSelected: onColorSelected,
                ),
              ),
              const SizedBox(width: 4),
              // Undo + Clear
              IconButton(
                constraints: _buttonConstraints,
                padding: _buttonPadding,
                iconSize: _iconSize,
                icon: const Icon(Icons.undo),
                tooltip: l10n.undoLabel,
                onPressed: canUndo ? onUndo : null,
              ),
              IconButton(
                constraints: _buttonConstraints,
                padding: _buttonPadding,
                iconSize: _iconSize,
                icon: const Icon(Icons.redo),
                tooltip: l10n.redoLabel,
                onPressed: canRedo ? onRedo : null,
              ),
              IconButton(
                constraints: _buttonConstraints,
                padding: _buttonPadding,
                iconSize: _iconSize,
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: l10n.clearBoard,
                onPressed: onClear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorPalette extends StatelessWidget {
  const _ColorPalette({
    required this.colors,
    required this.activeColor,
    required this.onColorSelected,
  });

  final List<Color> colors;
  final Color activeColor;
  final ValueChanged<Color> onColorSelected;

  static const _swatchSize = 16.0;
  static const _activeSwatchSize = 22.0;
  static const _swatchMargin = 4.0;

  bool _isActive(Color color) => color.toARGB32() == activeColor.toARGB32();

  @override
  Widget build(BuildContext context) {
    final inlineWidth =
        colors.length * (_swatchSize + 2 * _swatchMargin) +
        (_activeSwatchSize - _swatchSize);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= inlineWidth
          ? _buildInline()
          : _buildMenu(context),
    );
  }

  Widget _buildInline() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final color in colors)
          GestureDetector(
            onTap: () => onColorSelected(color),
            child: _Swatch(
              color: color,
              active: _isActive(color),
              margin: _swatchMargin,
            ),
          ),
      ],
    );
  }

  // Narrow toolbars cannot fit every swatch, so show the active one as a menu.
  Widget _buildMenu(BuildContext context) {
    return Center(
      child: MenuAnchor(
        menuChildren: [
          for (final color in colors)
            MenuItemButton(
              onPressed: () => onColorSelected(color),
              child: _Swatch(color: color, active: _isActive(color)),
            ),
        ],
        builder: (context, controller, _) => IconButton(
          constraints: BoardToolbar._buttonConstraints,
          padding: BoardToolbar._buttonPadding,
          tooltip: context.l10n.tacticalBoardHelpColorsTitle,
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          icon: _Swatch(color: activeColor, active: true),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.active, this.margin = 0});

  final Color color;
  final bool active;
  final double margin;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = active
        ? _ColorPalette._activeSwatchSize
        : _ColorPalette._swatchSize;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: EdgeInsets.symmetric(horizontal: margin),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: active
            ? Border.all(color: cs.primary, width: 2.5)
            : Border.all(color: cs.outline.withValues(alpha: 0.4)),
      ),
    );
  }
}
