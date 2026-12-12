class DataResponse<T> {
  final bool success;
  final String? message;
  final T? data;

  DataResponse({
    required this.success,
    this.message,
    this.data,
  });

  /// The data, or a [DataException] when the request failed: providers throw
  /// it so the error ends up in their [AsyncValue].
  T requireData() {
    if (!success) throw DataException(message);
    return data as T;
  }
}

/// A request that failed; [message] is shown to the user when there is one.
class DataException implements Exception {
  final String? message;

  const DataException([this.message]);

  @override
  String toString() => 'DataException: ${message ?? 'the request failed'}';
}
