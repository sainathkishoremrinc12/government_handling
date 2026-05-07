class ComplaintReviews {
  final String complaintId;
  final String complaintReview;

  ComplaintReviews({required this.complaintId, required this.complaintReview});

  factory ComplaintReviews.fromJson(Map<String, dynamic> json) {
    return ComplaintReviews(
      complaintId: json['complaint_id'] ?? '',
      complaintReview: json['description'] ?? '',
    );
  }
}
