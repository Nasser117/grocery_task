import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../data/models/shop_model.dart';

class ShopCard extends StatelessWidget {
  final Shop shop;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;

  const ShopCard({
    super.key,
    required this.shop,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverPhoto(
              photoUrl: shop.coverPhoto,
              isOpen: shop.isOpen,
              isFavorite: isFavorite,
              onFavoriteToggle: onFavoriteToggle,
            ),
            _ShopInfo(shop: shop),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _CoverPhoto extends StatelessWidget {
  final String photoUrl;
  final bool isOpen;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const _CoverPhoto({
    required this.photoUrl,
    required this.isOpen,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: photoUrl,
          height: 160,
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder:
              (_, __) => Container(
                height: 160,
                color: const Color.fromARGB(255, 214, 226, 209),

                child: const Center(child: CircularProgressIndicator()),
              ),
          errorWidget:
              (_, __, ___) => Container(
                height: 160,
                color: const Color.fromARGB(255, 214, 226, 209),
                child: const Icon(Icons.store, size: 50),
              ),
        ),

        // Availability badge
        Positioned(
          top: 12,
          left: 12,
          child: _AvailabilityBadge(isOpen: isOpen),
        ),

        // Favorite icon
        Positioned(
          top: 4,
          right: 4,
          child: Material(
            color: Colors.transparent,
            child: IconButton(
              icon: CircleAvatar(
                backgroundColor: Colors.white,
                radius: 15,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder:
                      (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFavorite),
                    color: Colors.red,
                    shadows: const [
                      Shadow(blurRadius: 4, color: Colors.black26),
                    ],
                  ),
                ),
              ),
              tooltip:
                  isFavorite ? 'Remove from favorites' : 'Add to favorites',
              onPressed: onFavoriteToggle,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _AvailabilityBadge extends StatelessWidget {
  final bool isOpen;

  const _AvailabilityBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOpen ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(blurRadius: 4, color: Colors.black26, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _ShopInfo extends StatelessWidget {
  final Shop shop;

  const _ShopInfo({required this.shop});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                shop.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (shop.categoryType != null)
                Chip(
                  label: Text(
                    shop.categoryType!,
                    style: const TextStyle(fontSize: 11),
                  ),
                  padding: EdgeInsets.zero,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (shop.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              shop.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.access_time, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(shop.deliveryTime, style: const TextStyle(fontSize: 13)),
              const Spacer(),
              const Icon(
                Icons.shopping_bag_outlined,
                size: 14,
                color: Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                'Min: ${shop.minOrder.toStringAsFixed(0)} ${shop.currency}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
          if (shop.location.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    shop.location,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
