import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/shop_bloc/shop_bloc.dart';
import '../../logic/shop_bloc/shop_event.dart';
import '../../logic/shop_bloc/shop_state.dart';
import '../widgets/shop_card.dart';
import '../widgets/shop_details_sheet.dart';

class ShopListScreen extends StatelessWidget {
  const ShopListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shops'),
        centerTitle: false,
        actions: [
          BlocBuilder<ShopBloc, ShopState>(
            buildWhen:
                (prev, curr) =>
                    prev.isFilteredByFavorites != curr.isFilteredByFavorites,
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('All')),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.favorite, size: 14),
                      label: Text('Favorites'),
                    ),
                  ],
                  selected: {state.isFilteredByFavorites},
                  onSelectionChanged: (selection) {
                    context.read<ShopBloc>().add(ChangeFilter(selection.first));
                  },
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<ShopBloc, ShopState>(
        builder: (context, state) {
          return switch (state.status) {
            ShopStatus.initial || ShopStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            ShopStatus.failure => _ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => context.read<ShopBloc>().add(const LoadShops()),
            ),
            ShopStatus.success => _ShopList(state: state),
          };
        },
      ),
    );
  }
}

// ───────────────────────────────────────
class _ShopList extends StatelessWidget {
  final ShopState state;

  const _ShopList({required this.state});

  @override
  Widget build(BuildContext context) {
    final shops = state.displayedShops;

    if (shops.isEmpty) {
      return _EmptyView(
        isFiltered: state.isFilteredByFavorites,
        onClearFilter:
            () => context.read<ShopBloc>().add(const ChangeFilter(false)),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ShopBloc>().add(const LoadShops());
        await context.read<ShopBloc>().stream.firstWhere(
          (s) =>
              s.status == ShopStatus.success || s.status == ShopStatus.failure,
        );
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: shops.length,
        itemBuilder: (context, index) {
          final shop = shops[index];
          return ShopCard(
            shop: shop,
            isFavorite: state.favoriteIds.contains(shop.id),
            onFavoriteToggle: () {
              context.read<ShopBloc>().add(ToggleFavorite(shop.id));
            },
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (_) => ShopDetailsSheet(shop: shop),
              );
            },
          );
        },
      ),
    );
  }
}

// ───────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onClearFilter;

  const _EmptyView({required this.isFiltered, required this.onClearFilter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isFiltered ? Icons.favorite_border : Icons.store_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered
                  ? "You haven't added any favorites yet."
                  : "No shops available.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (isFiltered) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: onClearFilter,
                child: const Text('Browse all shops'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
