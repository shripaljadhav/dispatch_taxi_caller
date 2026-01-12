/// Generic API response wrapper
class ApiResponseModel<T> {
  final bool success;
  final T? data;
  final String message;
  final Map<String, dynamic>? errors;

  ApiResponseModel({
    required this.success,
    this.data,
    required this.message,
    this.errors,
  });

  factory ApiResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? parser,
  ) {
    return ApiResponseModel<T>(
      success: json['success'] ?? false,
      data: parser != null && json['data'] != null
          ? parser(json['data'])
          : json['data'] as T?,
      message: json['message'] ?? '',
      errors: json['errors'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'data': data,
      'message': message,
      'errors': errors,
    };
  }
}










