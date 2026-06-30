import 'package:sistem_cuti_mobile/models/dashboard.dart';
import 'package:sistem_cuti_mobile/models/leave_request.dart';
import 'package:sistem_cuti_mobile/services/api_service.dart';

class LeaveRequestService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getDashboard() async {
    final response = await _api.get('/dashboard');
    final data = response['data'] as Map<String, dynamic>;

    return {
      'statistics': DashboardStatistics.fromJson(
        data['statistics'] as Map<String, dynamic>,
      ),
      'recent_leave_requests': (data['recent_leave_requests'] as List)
          .map((json) => LeaveRequest.fromJson(json as Map<String, dynamic>))
          .toList(),
    };
  }

  Future<List<LeaveRequest>> getLeaveRequests() async {
    final response = await _api.get('/leave-requests');
    final data = response['data'] as List;
    return data
        .map((json) => LeaveRequest.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<LeaveRequest> getLeaveRequest(int id) async {
    final response = await _api.get('/leave-requests/$id');
    return LeaveRequest.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<LeaveRequest> createLeaveRequest(Map<String, dynamic> data) async {
    final response = await _api.post('/leave-requests', data);
    return LeaveRequest.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<LeaveRequest> updateLeaveRequest(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _api.put('/leave-requests/$id', data);
    return LeaveRequest.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteLeaveRequest(int id) async {
    await _api.delete('/leave-requests/$id');
  }
}
