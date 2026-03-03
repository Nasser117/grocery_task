import 'package:equatable/equatable.dart';

class Shop extends Equatable {
  final String id;
  final String name;
  final String nameAr;
  final String description;
  final String descriptionAr;
  final String coverPhoto;
  final String profilePhoto;
  final String deliveryTime;
  final double minOrder;
  final String currency;
  final String location;
  final String city;
  final String street;
  final String country;
  final bool isOpen;     
  final bool isAvailable;  
  final List<String> contactInfo;
  final String? categoryType;
  final String? badgeTag;
  final List<String> deliveryRegions;
  final List<String> paymentMethods;
  final String? ownerFullName;

  const Shop({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.description,
    required this.descriptionAr,
    required this.coverPhoto,
    required this.profilePhoto,
    required this.deliveryTime,
    required this.minOrder,
    required this.currency,
    required this.location,
    required this.city,
    required this.street,
    required this.country,
    required this.isOpen,
    required this.isAvailable,
    required this.contactInfo,
    this.categoryType,
    this.badgeTag,
    required this.deliveryRegions,
    required this.paymentMethods,
    this.ownerFullName,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    // ── Name ──────────────────────────────────────────────────────────────────
    final shopName = json['shopName'] as Map<String, dynamic>?;
    final name = shopName?['en']?.toString() ?? 'Unknown Shop';
    final nameAr = shopName?['ar']?.toString() ?? '';

    // ── Description ───────────────────────────────────────────────────────────
    final desc = json['description'] as Map<String, dynamic>?;
    final description = desc?['en']?.toString() ?? '';
    final descriptionAr = desc?['ar']?.toString() ?? '';

    // ── Address ───────────────────────────────────────────────────────────────
    final address = json['address'] as Map<String, dynamic>?;
    final city = address?['city']?.toString() ?? '';
    final street = address?['street']?.toString() ?? '';
    final country = address?['country']?.toString() ?? '';
    final location = [city, street].where((s) => s.isNotEmpty).join(', ');

    // ── Minimum order ─────────────────────────────────────────────────────────
    final minOrderMap = json['minimumOrder'] as Map<String, dynamic>?;
    final minOrderAmount = (minOrderMap?['amount'] ?? 0).toDouble();
    final currency = minOrderMap?['currency']?.toString() ?? 'S.P';

    // ── Contact info (array of strings) ───────────────────────────────────────
    final rawContact = json['contactInfo'];
    final contactInfo = rawContact is List
        ? rawContact.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    // ── Delivery regions ──────────────────────────────────────────────────────
    final rawRegions = json['deliveryRegions'];
    final deliveryRegions = rawRegions is List
        ? rawRegions.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    // ── Payment methods ───────────────────────────────────────────────────────
    final rawPayment = json['paymentMethod'];
    final paymentMethods = rawPayment is List
        ? rawPayment.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    return Shop(
      id: json['_id']?.toString() ?? '',
      name: name,
      nameAr: nameAr,
      description: description,
      descriptionAr: descriptionAr,
      coverPhoto: json['coverPhoto']?.toString() ?? '',
      profilePhoto: json['profilePhoto']?.toString() ?? '',
      deliveryTime: json['estimatedDeliveryTime']?.toString() ?? '',
      minOrder: minOrderAmount,
      currency: currency,
      location: location,
      city: city,
      street: street,
      country: country,
      isOpen: json['enable'] == true,
      isAvailable: json['availability'] == true,
      contactInfo: contactInfo,
      categoryType: json['categoryType']?.toString(),
      badgeTag: json['badgeTag']?.toString(),
      deliveryRegions: deliveryRegions,
      paymentMethods: paymentMethods,
      ownerFullName: json['ownerFullName']?.toString(),
    );
  }

  @override
  String toString() => '''
Shop {
  id           : $id
  name         : $name  ($nameAr)
  description  : $description
  coverPhoto   : $coverPhoto
  profilePhoto : $profilePhoto
  deliveryTime : $deliveryTime
  minOrder     : $minOrder $currency
  location     : $location  |  country: $country
  isOpen       : $isOpen
  isAvailable  : $isAvailable
  contactInfo  : $contactInfo
  categoryType : $categoryType
  badgeTag     : $badgeTag
  regions      : $deliveryRegions
  payment      : $paymentMethods
  owner        : $ownerFullName
}''';

  @override
  List<Object?> get props => [id];
}

