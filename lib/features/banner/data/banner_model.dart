class BannerModel {
  final int? id;
  final String? image;
  final String? type;
  final String? link;
  final bool? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BannerModel({
    this.id,
    this.image,
    this.type,
    this.link,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int?,
      image: json['image'] as String?,
      type: json['type'] as String?,
      link: json['link'] as String?,
      status: json['status'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image': image,
      'type': type,
      'link': link,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  BannerModel copyWith({
    int? id,
    String? image,
    String? type,
    String? link,
    bool? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BannerModel(
      id: id ?? this.id,
      image: image ?? this.image,
      type: type ?? this.type,
      link: link ?? this.link,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
