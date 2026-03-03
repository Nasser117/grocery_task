import 'package:dio/dio.dart';
import '../../core/error/failures.dart';
import '../datasources/shop_remote_data_source.dart';
import '../models/shop_model.dart';



abstract class ShopRepository {
  Future<List<Shop>> fetchShops();
}

class ShopRepositoryImpl implements ShopRepository {
  final ShopRemoteDataSource remoteDataSource;

  ShopRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Shop>> fetchShops() async {
    try {
      return await remoteDataSource.fetchShops();
    } on DioException catch (e) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          throw const NetworkFailure('Request timed out. Please try again.');
        case DioExceptionType.connectionError:
          throw const NetworkFailure();
        case DioExceptionType.badResponse:
          final statusCode = e.response?.statusCode ?? 0;
          if (statusCode == 401 || statusCode == 403) {
            throw const UnauthorizedFailure();
          }
          throw ServerFailure(
            'Server returned error $statusCode.',
          );
        default:
          throw UnknownFailure(e.message ?? 'Unknown network error.');
      }
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    } on NetworkException catch (e) {
      throw NetworkFailure(e.message);
    } catch (e) {
      throw UnknownFailure(e.toString());
    }
  }
}

