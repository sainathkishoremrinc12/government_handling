class PredefindComplaint {
  final String? preComplaintId;
  final String? preComplaintName;

  PredefindComplaint({this.preComplaintId, this.preComplaintName});

  factory PredefindComplaint.fromJon(Map<String, dynamic> json) {
    return PredefindComplaint(
      preComplaintId: json['id'] as String?,
      preComplaintName: json['complaint'] as String?,
    );
  }
}
