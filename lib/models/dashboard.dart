class DashboardStatistics {
  final int totalEmployees;
  final int totalLeaveRequests;
  final int pendingRequests;
  final int approvedRequests;
  final int rejectedRequests;

  DashboardStatistics({
    required this.totalEmployees,
    required this.totalLeaveRequests,
    required this.pendingRequests,
    required this.approvedRequests,
    required this.rejectedRequests,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      totalEmployees: json['total_employees'] as int,
      totalLeaveRequests: json['total_leave_requests'] as int,
      pendingRequests: json['pending_requests'] as int,
      approvedRequests: json['approved_requests'] as int,
      rejectedRequests: json['rejected_requests'] as int,
    );
  }
}
