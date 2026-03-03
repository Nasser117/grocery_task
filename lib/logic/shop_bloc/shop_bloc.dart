import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/error/failures.dart';
import '../../data/repositories/shop_repository.dart';
import 'shop_event.dart';
import 'shop_state.dart';

class ShopBloc extends Bloc<ShopEvent, ShopState> {
  final ShopRepository repository;

  static const String _favoritesKey = 'favorites';

  ShopBloc({required this.repository}) : super(const ShopState()) {
    on<LoadShops>(_onLoadShops);
    on<RefreshShops>(_onRefreshShops);
    on<ToggleFavorite>(_onToggleFavorite);
    on<ChangeFilter>(_onChangeFilter);
  }

  Future<void> _onLoadShops(LoadShops event, Emitter<ShopState> emit) async {
    emit(state.copyWith(status: ShopStatus.loading));
    await _fetchAndEmit(emit);
  }

  Future<void> _onRefreshShops(
    RefreshShops event,
    Emitter<ShopState> emit,
  ) async {
    await _fetchAndEmit(emit, keepExisting: true);
  }

  Future<void> _fetchAndEmit(
    Emitter<ShopState> emit, {
    bool keepExisting = false,
  }) async {
    try {
      final shops = await repository.fetchShops();
      final prefs = await SharedPreferences.getInstance();
      final savedFavs = prefs.getStringList(_favoritesKey) ?? [];

      emit(
        state.copyWith(
          status: ShopStatus.success,
          allShops: shops,
          favoriteIds: savedFavs,
        ),
      );
    } on Failure catch (e) {
      emit(
        state.copyWith(
          status: ShopStatus.failure,
          errorMessage: e.message,
          allShops: keepExisting ? state.allShops : [],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ShopStatus.failure,
          errorMessage: 'An unexpected error occurred.',
          allShops: keepExisting ? state.allShops : [],
        ),
      );
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<ShopState> emit,
  ) async {
    final updatedFavs = List<String>.from(state.favoriteIds);

    if (updatedFavs.contains(event.shopId)) {
      updatedFavs.remove(event.shopId);
    } else {
      updatedFavs.add(event.shopId);
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, updatedFavs);
    } catch (_) {
      // Storage failure is non-critical — UI update proceeds regardless
    }

    emit(state.copyWith(favoriteIds: updatedFavs));
  }

  void _onChangeFilter(ChangeFilter event, Emitter<ShopState> emit) {
    emit(state.copyWith(isFilteredByFavorites: event.showOnlyFavorites));
  }
}
