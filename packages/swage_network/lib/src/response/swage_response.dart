import 'package:meta/meta.dart';

/// Represents a standard API response envelope.
///
/// Many APIs wrap their data in a common structure like:
/// ```json
/// { "data": { ... }, "message": "ok", "success": true }
/// ```
///
/// Use [SwageResponse.fromJson] to unwrap it and access [data] directly.
@immutable
class SwageResponse<T> {
  const SwageResponse({
    required this.data,
    this.message,
    this.success = true,
    this.meta,
  });

  final T data;
  final String? message;
  final bool success;

  /// Optional pagination or metadata from the server.
  final SwageResponseMeta? meta;

  /// Parse a standard `{ data, message, success }` envelope.
  factory SwageResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    return SwageResponse<T>(
      data: fromJsonT(json['data']),
      message: json['message'] as String?,
      success: json['success'] as bool? ?? true,
      meta: json['meta'] != null
          ? SwageResponseMeta.fromJson(json['meta'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// Pagination metadata returned alongside list responses.
@immutable
class SwageResponseMeta {
  const SwageResponseMeta({
    required this.total,
    required this.page,
    required this.perPage,
  });

  final int total;
  final int page;
  final int perPage;

  int get totalPages => (total / perPage).ceil();
  bool get hasNextPage => page < totalPages;

  factory SwageResponseMeta.fromJson(Map<String, dynamic> json) {
    return SwageResponseMeta(
      total: json['total'] as int,
      page: json['page'] as int,
      perPage: json['per_page'] as int,
    );
  }
}
