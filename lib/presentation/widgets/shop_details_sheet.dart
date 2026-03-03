import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/shop_model.dart';

class ShopDetailsSheet extends StatelessWidget {
  final Shop shop;

  const ShopDetailsSheet({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, controller) {
        return Column(
          children: [
            const _DragHandle(),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cover image
                    if (shop.coverPhoto.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: shop.coverPhoto,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => const SizedBox.shrink(),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header row: name + badge + status
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Profile photo
                              if (shop.profilePhoto.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(40),
                                    child: CachedNetworkImage(
                                      imageUrl: shop.profilePhoto,
                                      width: 52,
                                      height: 52,
                                      fit: BoxFit.cover,
                                      errorWidget:
                                          (_, __, ___) =>
                                              const Icon(Icons.store, size: 52),
                                    ),
                                  ),
                                ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shop.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (shop.nameAr.isNotEmpty)
                                      Text(
                                        shop.nameAr,
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                        textDirection: TextDirection.rtl,
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Chips row: status + badge + category
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _StatusChip(isOpen: shop.isOpen),
                              if (shop.badgeTag != null &&
                                  shop.badgeTag!.isNotEmpty)
                                _BadgeChip(tag: shop.badgeTag!),
                              if (shop.categoryType != null)
                                _CategoryChip(category: shop.categoryType!),
                            ],
                          ),

                          const Divider(height: 28),

                          // Description
                          if (shop.description.isNotEmpty) ...[
                            _SectionTitle('About'),
                            const SizedBox(height: 6),
                            Text(shop.description),
                            if (shop.descriptionAr.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  shop.descriptionAr,
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                          ],

                          // Order details 
                          _SectionTitle('Order Details'),
                          const SizedBox(height: 10),
                          _DetailRow(
                            icon: Icons.access_time_outlined,
                            label: 'Estimated Delivery',
                            value: shop.deliveryTime,
                          ),
                          _DetailRow(
                            icon: Icons.shopping_bag_outlined,
                            label: 'Minimum Order',
                            value:
                                '${shop.minOrder.toStringAsFixed(0)} ${shop.currency}',
                          ),

                          // Payment methods 
                          if (shop.paymentMethods.isNotEmpty)
                            _DetailRow(
                              icon: Icons.payment_outlined,
                              label: 'Payment Methods',
                              value: shop.paymentMethods.join(' · '),
                            ),

                          const SizedBox(height: 8),

                          // Location 
                          _SectionTitle('Location'),
                          const SizedBox(height: 10),
                          _DetailRow(
                            icon: Icons.location_city_outlined,
                            label: 'City',
                            value: shop.city,
                          ),
                          if (shop.street.isNotEmpty)
                            _DetailRow(
                              icon: Icons.map_outlined,
                              label: 'Street',
                              value: shop.street,
                            ),
                          if (shop.country.isNotEmpty)
                            _DetailRow(
                              icon: Icons.public_outlined,
                              label: 'Country',
                              value: shop.country,
                            ),

                          // Delivery regions 
                          if (shop.deliveryRegions.isNotEmpty)
                            _DetailRow(
                              icon: Icons.delivery_dining_outlined,
                              label: 'Delivers To',
                              value: shop.deliveryRegions.join(' · '),
                            ),

                          const SizedBox(height: 8),

                          // Contact 
                          if (shop.contactInfo.isNotEmpty) ...[
                            _SectionTitle('Contact'),
                            const SizedBox(height: 10),
                            ...shop.contactInfo.map(
                              (phone) => _DetailRow(
                                icon: Icons.phone_outlined,
                                label: 'Phone',
                                value: phone,
                              ),
                            ),
                          ],

                          if (shop.ownerFullName != null &&
                              shop.ownerFullName!.isNotEmpty)
                            _DetailRow(
                              icon: Icons.person_outline,
                              label: 'Owner',
                              value: shop.ownerFullName!,
                            ),

                          const SizedBox(height: 24),

                          // Share button 
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _shareShop,
                              icon: const Icon(Icons.share),
                              label: const Text('Share Shop'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _shareShop() {
    final buffer =
        StringBuffer()
          ..writeln('- ${shop.name}')
          ..writeln('- ${shop.location}');
    for (final phone in shop.contactInfo) {
      buffer.writeln('- $phone');
    }
    Share.share(buffer.toString().trim());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade400,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isOpen;
  const _StatusChip({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (isOpen ? Colors.green : Colors.red).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isOpen ? Colors.green : Colors.red),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOpen ? Icons.check_circle : Icons.cancel,
            size: 13,
            color: isOpen ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 4),
          Text(
            isOpen ? 'Open' : 'Closed',
            style: TextStyle(
              color: isOpen ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String tag;
  const _BadgeChip({required this.tag});

  Color get _color {
    switch (tag.toLowerCase()) {
      case 'gold':
        return const Color.fromARGB(255, 255, 200, 0);
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'bronze':
        return const Color(0xFFCD7F32);
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium, size: 13, color: _color),
          const SizedBox(width: 4),
          Text(
            tag,
            style: TextStyle(
              color: _color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey.shade500,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: Colors.grey.shade500),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: [
                  TextSpan(
                    text: '$label\n',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  TextSpan(text: value, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
