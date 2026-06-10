import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/view_mode_provider.dart';

class ViewModeSwitch extends ConsumerWidget {
  const ViewModeSwitch({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewMode = ref.watch(viewModeProvider);
    final notifier = ref.read(viewModeProvider.notifier);

    return SegmentedButton<ViewMode>(
      segments: const [
        ButtonSegment(
          value: ViewMode.grid,
          label: Text('Grille'),
          icon: Icon(Icons.grid_view),
        ),
        ButtonSegment(
          value: ViewMode.list,
          label: Text('Liste'),
          icon: Icon(Icons.list),
        ),
      ],
      selected: {viewMode},
      onSelectionChanged: (Set<ViewMode> selection) {
        final newMode = selection.first;
        if (newMode == ViewMode.grid) {
          notifier.setGrid();
        } else {
          notifier.setList();
        }
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.blue;
          }
          return Colors.grey[200];
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return Colors.black87;
        }),
      ),
    );
  }
}