import 'package:equatable/equatable.dart';

abstract class ShopEvent extends Equatable {
  const ShopEvent();

  @override
  List<Object?> get props => [];
}

class LoadShops extends ShopEvent {
  const LoadShops();
}

class RefreshShops extends ShopEvent {
  const RefreshShops();
}

class ToggleFavorite extends ShopEvent {
  final String shopId;
  const ToggleFavorite(this.shopId);

  @override
  List<Object?> get props => [shopId];
}

class ChangeFilter extends ShopEvent {
  final bool showOnlyFavorites;
  const ChangeFilter(this.showOnlyFavorites);

  @override
  List<Object?> get props => [showOnlyFavorites];
}

