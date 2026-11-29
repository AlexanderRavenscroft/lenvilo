class Brand {
  final int id;
  final String name;
  final String? logoUrl;
  final bool isVerified;

  const Brand({
    required this.id,
    required this.name,
    this.logoUrl,
    required this.isVerified,
  });

  factory Brand.fromJson(Map<String, dynamic> json) => Brand(
    id: json['id'] as int,
    name: json['name'] as String,
    logoUrl: json['logo_url'] as String?,
    isVerified: json['is_verified'] as bool,
  );
}
