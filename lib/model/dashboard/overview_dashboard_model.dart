class OverViewDashboardModel {
  final String totalComplaints;
  final String solutionProvided;
  final String movedList;
  final String inProgressList;

  OverViewDashboardModel({
    required this.totalComplaints,
    required this.solutionProvided,
    required this.movedList,
    required this.inProgressList,
  });

  factory OverViewDashboardModel.fromJson(Map<String, dynamic> json) {
    return OverViewDashboardModel(
      totalComplaints: json['all_complaints']?.toString() ?? '',
      solutionProvided: json['completed_list']?.toString() ?? '',
      movedList: json['moved_list']?.toString() ?? '',
      inProgressList: json['inprogress_list']?.toString() ?? '',
    );
  }
}
