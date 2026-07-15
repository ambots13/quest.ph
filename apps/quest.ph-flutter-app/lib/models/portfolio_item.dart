class PortfolioItem {
  final String id;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? link;
  final DateTime? createdAt;

  PortfolioItem({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
    this.link,
    this.createdAt,
  });

  factory PortfolioItem.fromJson(Map<String, dynamic> json) {
    return PortfolioItem(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      link: json['link'],
      createdAt: json['createdAt'] != null && json['createdAt']['_seconds'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt']['_seconds'] * 1000)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'link': link,
      // createdAt is handled by backend
    };
  }
}
