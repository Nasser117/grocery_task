import 'package:equatable/equatable.dart';
import '../../data/models/shop_model.dart';

enum ShopStatus { initial, loading, success, failure }

class ShopState extends Equatable {
  final ShopStatus status;
  final List<Shop> allShops;
  final List<String> favoriteIds; 
  final bool isFilteredByFavorites;
  final String? errorMessage;

  const ShopState({
    this.status = ShopStatus.initial,
    this.allShops = const [],
    this.favoriteIds = const [],
    this.isFilteredByFavorites = false,
    this.errorMessage,
  });

  List<Shop> get displayedShops {
    if (isFilteredByFavorites) {
      return allShops.where((s) => favoriteIds.contains(s.id)).toList();
    }
    return allShops;
  }

  ShopState copyWith({
    ShopStatus? status,
    List<Shop>? allShops,
    List<String>? favoriteIds,
    bool? isFilteredByFavorites,
    String? errorMessage,
  }) {
    return ShopState(
      status: status ?? this.status,
      allShops: allShops ?? this.allShops,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isFilteredByFavorites:
          isFilteredByFavorites ?? this.isFilteredByFavorites,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allShops,
        favoriteIds,
        isFilteredByFavorites,
        errorMessage,
      ];
}

