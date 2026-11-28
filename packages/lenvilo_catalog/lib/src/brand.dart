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
}
