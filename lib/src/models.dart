class Location {
  const Location(
      {required this.id,
      required this.name,
      required this.lat,
      required this.lng,
      this.within,
      this.tier1,
      this.tier2});
  final int id;
  final String name;
  final double lat;
  final double lng;
  final double? within;
  final double? tier1;
  final double? tier2;

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        within: (json['within'] as num?)?.toDouble(),
        tier1: (json['tier_1'] as num?)?.toDouble(),
        tier2: (json['tier_2'] as num?)?.toDouble(),
      );
}

class Stay {
  const Stay(
      {required this.id,
      required this.title,
      required this.address,
      required this.price,
      this.offerPrice,
      this.reviewsAverage,
      required this.images});
  final int id;
  final String title, address;
  final num price;
  final num? offerPrice, reviewsAverage;
  final List<String> images;

  factory Stay.fromJson(Map<String, dynamic> json) => Stay(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String? ?? 'Untitled stay',
        address: json['address'] as String? ?? 'Address unavailable',
        price: json['price'] as num? ?? 0,
        offerPrice: json['offer_price'] as num?,
        reviewsAverage: json['reviews_avg'] as num?,
        images: ((json['images'] as List?) ?? [])
            .map((e) => e['url'] as String?)
            .whereType<String>()
            .toList(),
      );
}

class SearchFilters {
  const SearchFilters(
      {required this.from,
      required this.to,
      required this.guests,
      required this.price});
  final DateTime from, to;
  final int guests;
  final String price;
}
