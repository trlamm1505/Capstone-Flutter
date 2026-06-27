import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

class ApiService {
  
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;
  String? userToken; 
  String? userName;  
  String? userEmail; 
  int? userId;       

  static const String apiToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0ZW5Mb3AiOiJGbHV0dGVyIDA1IiwiSGV0SGFuU3RyaW5nIjoiMjYvMTEvMjAyNiIsIkhldEhhblRpbWUiOiIxNzk1NjUxMjAwMDAwIiwibmJmIjoxNzcxNzc5NjAwLCJleHAiOjE3OTU3OTg4MDB9.jx73_1gVD7uAb2uK0o_c98OpSrLzBN3ad_EyNnG7RJI';

  static const String baseUrl = 'https://fiverrnew.cybersoft.edu.vn/api/';

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'tokenCybersoft': apiToken,
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        },
      ),
    );

    if (dio.httpClientAdapter is IOHttpClientAdapter) {
      (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = (X509Certificate cert, String host, int port) => true;
        return client;
      };
    }

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          
          if (userToken != null && userToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $userToken';
            options.headers['token'] = userToken;
          }

          print('--> ${options.method} ${options.uri}');
          print('Headers: ${options.headers}');
          if (options.data != null) {
            print('Body: ${options.data}');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          
          print('<-- ${response.statusCode} ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          
          print('<-- ERROR ${e.response?.statusCode} ${e.requestOptions.uri}');
          print('Message: ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }
}
