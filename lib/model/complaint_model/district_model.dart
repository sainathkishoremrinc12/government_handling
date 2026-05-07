class DistrictModel {
  final String? districtId;
  final String? districtName;

  DistrictModel({this.districtId, this.districtName});

  factory DistrictModel.fromJon(Map<String, dynamic> json) {
    return DistrictModel(
      districtId: json['id'] as String?,
      districtName: json['district'] as String?,
    );
  }
}
