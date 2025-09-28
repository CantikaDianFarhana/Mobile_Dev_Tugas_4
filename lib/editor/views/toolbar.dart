import 'package:flutter/material.dart';

import '../painter.dart';
import '../widgets/color_dot.dart';
import '../widgets/editor_mode_button.dart';

class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.mode,
    required this.penColor,
    required this.penWidth,
    required this.canUndo,
    required this.onModeChange,
    required this.onUndo,
    required this.onResetView,
    required this.onColorSelected,
    required this.onWidthChanged,
  });

  final AnnotMode mode;
  final Color penColor;
  final double penWidth;
  final bool canUndo;

  final ValueChanged<AnnotMode> onModeChange;
  final VoidCallback onUndo;
  final VoidCallback onResetView;
  final ValueChanged<Color> onColorSelected;
  final ValueChanged<double> onWidthChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black54,
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 12,
            children: [
              EditorModeButton(
                icon: Icons.pan_tool_alt_rounded,
                label: 'View',
                selected: mode == AnnotMode.view,
                onTap: () => onModeChange(AnnotMode.view),
              ),
              EditorModeButton(
                icon: Icons.edit_rounded,
                label: 'Draw',
                selected: mode == AnnotMode.draw,
                onTap: () => onModeChange(AnnotMode.draw),
              ),
              EditorModeButton(
                icon: Icons.auto_fix_normal_rounded,
                label: 'Erase',
                selected: mode == AnnotMode.erase,
                onTap: () => onModeChange(AnnotMode.erase),
              ),
            ],
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: InkWell(
                  onTap: canUndo ? onUndo : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: canUndo ? Colors.white : Colors.grey,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(
                          Icons.undo_rounded,
                          size: 18,
                          color: canUndo ? Colors.white : Colors.grey,
                        ),
                        Text(
                          'Undo',
                          style: TextStyle(
                            color: canUndo ? Colors.white : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: onResetView,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        Text(
                          'Reset View',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            spacing: 16,
            children: [
              const Text(
                'Colors:',
                style: TextStyle(color: Colors.white),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final c in [
                    Colors.red,
                    Colors.green,
                    Colors.blue,
                    Colors.yellow,
                    Colors.white,
                    Colors.black,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ColorDot(
                        color: c,
                        selected: penColor == c,
                        onTap: () => onColorSelected(c),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            children: [
              const Text(
                'Thickness:',
                style: TextStyle(color: Colors.white),
              ),
              Slider(
                value: penWidth,
                min: 1,
                max: 24,
                label: penWidth.toStringAsFixed(0),
                activeColor: Colors.deepPurpleAccent,
                onChanged: onWidthChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
