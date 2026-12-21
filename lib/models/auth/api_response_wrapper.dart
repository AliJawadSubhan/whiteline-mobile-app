class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;

  ApiResponse({required this.success, this.data, this.message});

  // For single object responses
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      data: json['data'] != null
          ? fromJson(json['data'] as Map<String, dynamic>)
          : null,
      message: json['message'],
    );
  }

  // For list responses - Static method to avoid generic confusion
  static ApiResponse<List<T>> fromJsonList<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final dataList = json['data'] as List?;
    return ApiResponse<List<T>>(
      success: json['success'] ?? false,
      data: dataList != null
          ? dataList
                .map((item) => fromJson(item as Map<String, dynamic>))
                .toList()
          : null,
      message: json['message'],
    );
  }
}
