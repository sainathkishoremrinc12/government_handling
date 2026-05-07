class ComplaintType {
  final String? complaintTypeId;
  final String? complaintTypeName;

  ComplaintType({this.complaintTypeId, this.complaintTypeName});

  factory ComplaintType.fromJon(Map<String, dynamic> json) {
    return ComplaintType(
      complaintTypeId: json['id'] as String?,
      complaintTypeName: json['type_name'] as String?,
    );
  }
}
