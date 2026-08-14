import 'package:dio/dio.dart';

class ApiConstants {
  static const String baseUrl = 'https://api.schoolerp.com/api/v1'; // Change to local IP during backend runs
  static const int connectTimeout = 5000;
  static const int receiveTimeout = 3000;

  // Endpoints
  static const String login = '/auth/login';
  static const String profile = '/auth/profile';
  
  static const String students = '/students';
  static const String teachers = '/teachers';
  static const String staff = '/staff';
  static const String classes = '/classes';
  static const String attendance = '/attendance';
  static const String homework = '/homework';
  static const String exams = '/exams';
  static const String marks = '/marks';
  static const String fees = '/fees';
  static const String notices = '/notices';
  static const String leaves = '/leaves';
}

class DioClient {
  final Dio _dio;

  DioClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
            receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
            responseType: ResponseType.json,
          ),
        ) {
    _dio.interceptors.add(LogInterceptor(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  Dio get dio => _dio;
}
