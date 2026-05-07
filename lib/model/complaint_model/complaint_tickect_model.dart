class ComplaintTicketModel {
  final String id;
  final String username;
  final String mobile;
  final String email;
  final String gender;
  final String aadharFront;
  final String aadharBack;
  final String businessName;
  final String address;
  final String taluk;
  final String district;
  final String pincode;
  final String type;
  final String complaint;
  final String description;
  final List<AttachmentModel> attachments;
  final String dateTime;
  final String status;
  final String tokenId;

  ComplaintTicketModel({
    required this.id,
    required this.username,
    required this.mobile,
    required this.email,
    required this.gender,
    required this.aadharFront,
    required this.aadharBack,
    required this.businessName,
    required this.address,
    required this.taluk,
    required this.district,
    required this.pincode,
    required this.type,
    required this.complaint,
    required this.description,
    required this.attachments,
    required this.dateTime,
    required this.status,
    required this.tokenId,
  });

  factory ComplaintTicketModel.fromJson(Map<String, dynamic> json) {
    return ComplaintTicketModel(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      gender: json['gender'] ?? '',
      aadharFront: json['aadhar_front'] ?? '',
      aadharBack: json['aadhar_back'] ?? '',
      businessName: json['business_name'] ?? '',
      address: json['address'] ?? '',
      taluk: json['taluk'] ?? '',
      district: json['district'] ?? '',
      pincode: json['pincode'] ?? '',
      type: json['type'] ?? '',
      complaint: json['complaint'] ?? '',
      description: json['description'] ?? '',
      attachments: (json['attachments'] as List<dynamic>? ?? [])
          .map((e) => AttachmentModel.fromJson(e))
          .toList(),
      dateTime: json['date_time'] ?? '',
      status: json['status'] ?? '',
      tokenId: json['token_id'] ?? "",
    );
  }
}

class AttachmentModel {
  final String filePath;

  AttachmentModel({required this.filePath});

  factory AttachmentModel.fromJson(Map<String, dynamic> json) {
    return AttachmentModel(filePath: json['file'] ?? '');
  }
}
