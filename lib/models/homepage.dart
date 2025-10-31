// lib/model/hotel_model.dart

class Hotel {
  final String propertyName;
  final int propertyStar;
  final String propertyImage;
  final String propertyType;
  final double rating;
  final String address;
  final String city;
  final String state;
  final String country;
  final String price;
  final String propertyUrl;
  final bool freeWifi;
  final bool freeCancellation;
  final bool payAtHotel;
  final bool payNow;

  Hotel({
    required this.propertyName,
    required this.propertyStar,
    required this.propertyImage,
    required this.propertyType,
    required this.rating,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.price,
    required this.propertyUrl,
    required this.freeWifi,
    required this.freeCancellation,
    required this.payAtHotel,
    required this.payNow,
  });

  factory Hotel.fromJson(Map<String, dynamic> json) {
    final googleReview = json['googleReview']?['data'] ?? {};
    final address = json['propertyAddress'] ?? {};
    final amenities = json['propertyPoliciesAndAmmenities']?['data'] ?? {};
    final staticPrice = json['staticPrice'] ?? {};

    return Hotel(
      propertyName: json['propertyName'] ?? '',
      propertyStar: json['propertyStar'] ?? 0,
      propertyImage: json['propertyImage'] ?? '',
      propertyType: json['propertyType'] ?? '',
      rating: (googleReview['overallRating'] ?? 0).toDouble(),
      address: address['street'] ?? '',
      city: address['city'] ?? '',
      state: address['state'] ?? '',
      country: address['country'] ?? '',
      price: staticPrice['displayAmount']?.toString() ?? '',
      propertyUrl: json['propertyUrl'] ?? '',
      freeWifi: amenities['freeWifi'] ?? false,
      freeCancellation: amenities['freeCancellation'] ?? false,
      payAtHotel: amenities['payAtHotel'] ?? false,
      payNow: amenities['payNow'] ?? false,
    );
  }
}
