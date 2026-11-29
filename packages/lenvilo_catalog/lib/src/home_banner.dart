class HomeBanner {
  final int id;
  final String title;
  final String description;
  final String imageUrl;

  const HomeBanner({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });

  factory HomeBanner.fromJson(Map<String, dynamic> json) => HomeBanner(
    id: json['id'] as int,
    title: json['title'] as String,
    description: json['description'] as String,
    imageUrl: json['image_url'] as String,
  );
}
