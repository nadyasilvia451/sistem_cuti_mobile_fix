import 'package:flutter/foundation.dart';
import 'package:sistem_cuti_mobile/models/dashboard.dart';
import 'package:sistem_cuti_mobile/models/leave_request.dart';
import 'package:sistem_cuti_mobile/services/api_service.dart';
import 'package:sistem_cuti_mobile/services/leave_request_service.dart';

enum LeaveRequestStatus { initial, loading, loaded, error, success }

class LeaveRequestProvider extends ChangeNotifier {
  final LeaveRequestService _leaveRequestService = LeaveRequestService();

  LeaveRequestStatus _status = LeaveRequestStatus.initial;
  List<LeaveRequest> _leaveRequests = [];
  List<LeaveRequest> _recentLeaveRequests = [];
  DashboardStatistics? _statistics;
  String? _errorMessage;

  LeaveRequestStatus get status => _status;
  List<LeaveRequest> get leaveRequests => _leaveRequests;
  List<LeaveRequest> get recentLeaveRequests => _recentLeaveRequests;
  DashboardStatistics? get statistics => _statistics;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == LeaveRequestStatus.loading;

  Future<void> fetchDashboard() async {
    _status = LeaveRequestStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _leaveRequestService.getDashboard();
      _statistics = data['statistics'] as DashboardStatistics;
      _recentLeaveRequests =
          data['recent_leave_requests'] as List<LeaveRequest>;
      _status = LeaveRequestStatus.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LeaveRequestStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LeaveRequestStatus.error;
    }

    notifyListeners();
  }

  Future<void> fetchLeaveRequests() async {
    _status = LeaveRequestStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _leaveRequests = await _leaveRequestService.getLeaveRequests();
      _status = LeaveRequestStatus.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LeaveRequestStatus.error;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LeaveRequestStatus.error;
    }

    notifyListeners();
  }

  Future<LeaveRequest?> getLeaveRequest(int id) async {
    try {
      return await _leaveRequestService.getLeaveRequest(id);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> createLeaveRequest(Map<String, dynamic> data) async {
    _status = LeaveRequestStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final leaveRequest =
          await _leaveRequestService.createLeaveRequest(data);

      _leaveRequests.insert(0, leaveRequest);

      _status = LeaveRequestStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;

      // tampilkan detail error di terminal
      debugPrint("==============================");
      debugPrint("API VALIDATION ERROR");
      debugPrint(e.message);
      debugPrint("==============================");

      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();

      debugPrint("==============================");
      debugPrint("ERROR");
      debugPrint(e.toString());
      debugPrint("==============================");

      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLeaveRequest(
      int id,
      Map<String, dynamic> data,
      ) async {
    _status = LeaveRequestStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated =
          await _leaveRequestService.updateLeaveRequest(id, data);

      final index = _leaveRequests.indexWhere((lr) => lr.id == id);

      if (index != -1) {
        _leaveRequests[index] = updated;
      }

      _status = LeaveRequestStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteLeaveRequest(int id) async {
    _status = LeaveRequestStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _leaveRequestService.deleteLeaveRequest(id);

      _leaveRequests.removeWhere((lr) => lr.id == id);

      _status = LeaveRequestStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _status = LeaveRequestStatus.error;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}