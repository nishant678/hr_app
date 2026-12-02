class AnnouncementModel {
  final int id;
  final int? companyId;
  final String companyName;
  final String title;
  final String content;
  final String imageUrl;
  final bool pinned;
  final bool active;
  final String createdByName;
  final String? createdAt;

  const AnnouncementModel({
    required this.id,
    this.companyId,
    required this.companyName,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.pinned,
    required this.active,
    required this.createdByName,
    this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      companyId: json['companyId'] is int
          ? json['companyId'] as int
          : int.tryParse(json['companyId']?.toString() ?? ''),
      companyName: json['companyName']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      pinned: json['pinned'] == true,
      active: json['active'] != false,
      createdByName: json['createdByName']?.toString() ?? 'Company Admin',
      createdAt: json['createdAt']?.toString(),
    );
  }
}
