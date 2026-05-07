class ProfileModel {
  final String name;
  final String email;
  final String mobile;
  final String profileImage;

  ProfileModel({
    required this.name,
    required this.email,
    required this.mobile,
    required this.profileImage,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      profileImage: json['profile'] ?? '',
    );
  }
}
