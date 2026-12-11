import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../services/token_storage_service.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required TokenStorageService tokenStorage,
    void Function()? onUnauthorized,
    Dio? dio,
  })  : _tokenStorage = tokenStorage,
        _onUnauthorized = onUnauthorized,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.apiBaseUrl,
                connectTimeout: AppConfig.connectTimeout,
                receiveTimeout: AppConfig.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _tokenStorage.clearToken();
            _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorageService _tokenStorage;
  final void Function()? _onUnauthorized;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response =
          await _dio.get<dynamic>(path, queryParameters: queryParameters);
      return _normalizeBody(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return _normalizeBody(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? data,
  }) async {
    try {
      final response = await _dio.patch<dynamic>(path, data: data);
      return _normalizeBody(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> delete(String path, {Object? data}) async {
    await deleteWithResponse(path, data: data);
  }

  Future<Map<String, dynamic>> deleteWithResponse(String path,
      {Object? data}) async {
    try {
      final response = await _dio.delete<dynamic>(path, data: data);
      return _normalizeBody(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String fieldName,
    required String filePath,
  }) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return _normalizeBody(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Map<String, dynamic> _normalizeBody(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    return {'data': data};
  }

  ApiException _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const ApiException(
        message:
            'Sem ligação à internet. Verifica a tua rede e tenta novamente.',
        errorCode: 'NETWORK_ERROR',
      );
    }

    final statusCode = e.response?.statusCode;
    final body = e.response?.data;
    if (body is Map<String, dynamic>) {
      final rawErrors = body['errors'];
      final fieldErrors = <String, List<String>>{};
      if (rawErrors is Map) {
        rawErrors.forEach((key, value) {
          if (value is List) {
            fieldErrors[key.toString()] =
                value.map((v) => v.toString()).toList();
          }
        });
      }
      return ApiException(
        message: body['message']?.toString() ??
            'Ocorreu um erro inesperado. Tenta novamente.',
        statusCode: statusCode,
        errorCode: body['error_code']?.toString(),
        fieldErrors: fieldErrors,
      );
    }

    return ApiException(
      message: 'Não foi possível concluir o pedido. Tenta novamente.',
      statusCode: statusCode,
    );
  }
}
