import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/datasources/shop_remote_data_source.dart';
import 'data/repositories/shop_repository.dart';
import 'logic/shop_bloc/shop_bloc.dart';
import 'logic/shop_bloc/shop_event.dart';
import 'presentation/screens/shop_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );
    final remoteDataSource = ShopRemoteDataSourceImpl(dio: dio);
    final repository = ShopRepositoryImpl(remoteDataSource: remoteDataSource);

    return RepositoryProvider<ShopRepository>(
      create: (_) => repository,
      child: BlocProvider(
        create:
            (context) =>
                ShopBloc(repository: context.read<ShopRepository>())
                  ..add(const LoadShops()),
        child: MaterialApp(
          title: 'Rightware Grocery',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
          home: const ShopListScreen(),
        ),
      ),
    );
  }
}
