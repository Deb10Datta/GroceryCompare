import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../data/models/custom_platform.dart';

/// Stores the user's hand-added grocery platforms, persisted across
/// restarts alongside the rest of the app's local state.
class CustomPlatformsCubit extends HydratedCubit<List<CustomPlatform>> {
  CustomPlatformsCubit() : super(const []);

  /// Ignores a store whose name already exists (case-insensitively), so
  /// double-confirming the dialog can't create a duplicate row.
  void add(CustomPlatform platform) {
    final name = platform.name.trim().toLowerCase();
    if (name.isEmpty) return;
    if (state.any((p) => p.name.trim().toLowerCase() == name)) return;
    emit([...state, platform]);
  }

  void remove(String id) =>
      emit(state.where((p) => p.id != id).toList(growable: false));

  @override
  List<CustomPlatform> fromJson(Map<String, dynamic> json) {
    final raw = json['platforms'];
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is Map<String, dynamic>) CustomPlatform.fromJson(entry),
    ]..removeWhere((p) => p.id.isEmpty || p.name.isEmpty);
  }

  @override
  Map<String, dynamic>? toJson(List<CustomPlatform> state) => {
        'platforms': [for (final p in state) p.toJson()],
      };
}
