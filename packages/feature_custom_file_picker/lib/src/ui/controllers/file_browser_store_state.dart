import '../../domain/entities/file_entry_entity.dart';

sealed class FileBrowserStoreState {
  const FileBrowserStoreState();

  const factory FileBrowserStoreState.initial() = FileBrowserStoreInitialState;

  const factory FileBrowserStoreState.loading() = FileBrowserStoreLoadingState;

  const factory FileBrowserStoreState.failure(Object error) =
      FileBrowserStoreFailureState;

  const factory FileBrowserStoreState.empty({
    required List<FileEntryEntity> entries,
  }) = FileBrowserStoreEmptyState;

  const factory FileBrowserStoreState.success({
    required List<FileEntryEntity> entries,
    required List<FileEntryEntity> shown,
  }) = FileBrowserStoreSuccessState;
}

final class FileBrowserStoreInitialState extends FileBrowserStoreState {
  const FileBrowserStoreInitialState();
}

final class FileBrowserStoreLoadingState extends FileBrowserStoreState {
  const FileBrowserStoreLoadingState();
}

final class FileBrowserStoreFailureState extends FileBrowserStoreState {
  const FileBrowserStoreFailureState(this.error);

  final Object error;
}

/// A state with all the folder's [entries], whatever the filters leave out.
sealed class FileBrowserStoreListedState extends FileBrowserStoreState {
  const FileBrowserStoreListedState({required this.entries});

  final List<FileEntryEntity> entries;
}

final class FileBrowserStoreEmptyState extends FileBrowserStoreListedState {
  const FileBrowserStoreEmptyState({required super.entries});
}

final class FileBrowserStoreSuccessState extends FileBrowserStoreListedState {
  const FileBrowserStoreSuccessState({
    required super.entries,
    required this.shown,
  });

  final List<FileEntryEntity> shown;
}
