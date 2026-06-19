import 'package:flutter/foundation.dart';

/// Bridge between the Flame canvas and the Flutter/Riverpod widget tree.
/// Uses ValueNotifiers so both sides can observe changes reactively
/// without coupling Flame directly to Riverpod.
final class GameBridge {
  /// Currently selected cell index (row * 9 + col), or null if nothing selected.
  final ValueNotifier<int?> selectedIndex = ValueNotifier<int?>(null);

  /// Notifier for when a cell is tapped in the Flame canvas.
  /// The Riverpod provider observes this to update game state.
  final ValueNotifier<int?> tappedCell = ValueNotifier<int?>(null);

  /// Called by [CellComponent] when a tappable cell is tapped.
  void onCellTapped(int index) {
    selectedIndex.value = (selectedIndex.value == index) ? null : index;
    tappedCell.value = index;
  }

  /// Called by the Riverpod provider to move selection programmatically.
  void setSelection(int? index) {
    selectedIndex.value = index;
  }

  /// Releases all notifier resources. Call when the game screen is disposed.
  void dispose() {
    selectedIndex.dispose();
    tappedCell.dispose();
  }
}
