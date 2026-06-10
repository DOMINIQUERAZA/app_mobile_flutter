import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ViewMode {
  grid,    // 2 colonnes
  list,    // Liste verticale
}

class ViewModeNotifier extends StateNotifier<ViewMode> {
  ViewModeNotifier() : super(ViewMode.grid);

  void toggle() {
    state = state == ViewMode.grid ? ViewMode.list : ViewMode.grid;
  }

  void setGrid() {
    state = ViewMode.grid;
  }

  void setList() {
    state = ViewMode.list;
  }
}

final viewModeProvider = StateNotifierProvider<ViewModeNotifier, ViewMode>((ref) {
  return ViewModeNotifier();
});