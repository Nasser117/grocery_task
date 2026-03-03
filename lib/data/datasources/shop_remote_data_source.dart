import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/error/failures.dart';
import '../models/shop_model.dart';

abstract class ShopRemoteDataSource {
  Future<List<Shop>> fetchShops();
}

class ShopRemoteDataSourceImpl implements ShopRemoteDataSource {
  final Dio dio;

  ShopRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<Shop>> fetchShops() async {
    if (ApiConstants.secretKey.isEmpty) {
      throw const ServerException(
        message:
            'SECRET_KEY is not configured. '
            'Run with --dart-define=SECRET_KEY=<your_key>',
        statusCode: null,
      );
    }

    final response = await dio.get(
      ApiConstants.baseUrl,
      queryParameters: {'deviceKind': 'mobile'},
      options: Options(
        headers: {'secretkey': ApiConstants.secretKey},
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 10),
      ),
    );

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const ServerException(message: 'Unexpected response format');
    }

    final result = data['result'];

    if (result == null) {
      throw const ServerException(
        message: '"result" key missing from response',
      );
    }

    if (result is! List) {
      throw ServerException(
        message: '"result" is not a list — got ${result.runtimeType}',
      );
    }

    return result
        .map((json) => Shop.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
