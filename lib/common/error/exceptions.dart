class StorageException implements Exception {
  const StorageException([this.message = 'Could not write to device storage']);

  final String message;
}
