class ShoeModel {
  final String id;
  final String name;
  final String brand;
  final double price;
  final String category;
  final String description;
  final String imageUrl;
  final List<String> images;
  final bool isFavorite;
  final double rotation;

  ShoeModel({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.images,
    this.isFavorite = false,
    this.rotation = -0.45, // Default rotation approx -math.pi / 7
  });

  factory ShoeModel.fromJson(Map<String, dynamic> json) {
    return ShoeModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      images: (json['images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isFavorite: json['isFavorite'] ?? false,
      rotation: (json['rotation'] as num?)?.toDouble() ?? -0.45,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'price': price,
      'category': category,
      'description': description,
      'imageUrl': imageUrl,
      'images': images,
      'isFavorite': isFavorite,
      'rotation': rotation,
    };
  }

  ShoeModel copyWith({
    String? id,
    String? name,
    String? brand,
    double? price,
    String? category,
    String? description,
    String? imageUrl,
    List<String>? images,
    bool? isFavorite,
    double? rotation,
  }) {
    return ShoeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      price: price ?? this.price,
      category: category ?? this.category,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      isFavorite: isFavorite ?? this.isFavorite,
      rotation: rotation ?? this.rotation,
    );
  }
}

