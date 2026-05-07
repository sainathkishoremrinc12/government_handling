class BannerModel {
  final String? bannerId;
  final String? bannerImage;

  BannerModel({this.bannerId, this.bannerImage});

  factory BannerModel.fromJon(Map<String, dynamic> json) {
    return BannerModel(
      bannerId: json['id'] as String?,
      bannerImage: json['banner'] as String?,
    );
  }
}
