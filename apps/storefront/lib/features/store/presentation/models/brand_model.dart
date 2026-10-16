class BrandModel {
  final String name;
  final String logoUrl;
  final bool isVerified;

  const BrandModel({
    required this.name,
    required this.logoUrl,
    this.isVerified = false,
  });

  BrandModel copyWith({String? name, String? logoUrl, bool? isVerified}) {
    return BrandModel(
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
