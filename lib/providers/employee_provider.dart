import 'package:flutter/foundation.dart';
import 'package:sistem_cuti_mobile/models/employee.dart';
import 'package:sistem_cuti_mobile/services/api_service.dart';
import 'package:sistem_cuti_mobile/services/employee_service.dart';

enum EmployeeStatus { initial, loading, loaded, error, success }

class EmployeeProvider extends ChangeNotifier {
  final EmployeeService _employeeService = EmployeeService();

  EmployeeStatus _status = EmployeeStatus.initial;
  List<Employee> _employees = [];
  String? _errorMessage;
  String _searchQuery = '';

  EmployeeStatus get status => _status;
  List<Employee> get employees => _employees;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isLoading => _status == EmployeeStatus.loading;

  Future<void> fetchEmployees({String? search}) async {
    _status = EmployeeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _employees = await _employeeService.getEmployees(search: search);
      _status = EmployeeStatus.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = EmployeeStatus.error;
    } catch (e) {
      _errorMessage = 'Failed to load employees';
      _status = EmployeeStatus.error;
    }

    notifyListeners();
  }

  Future<bool> createEmployee(Map<String, dynamic> data) async {
    _status = EmployeeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final employee = await _employeeService.createEmployee(data);
      _employees.insert(0, employee);
      _status = EmployeeStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to create employee';
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEmployee(int id, Map<String, dynamic> data) async {
    _status = EmployeeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _employeeService.updateEmployee(id, data);
      final index = _employees.indexWhere((e) => e.id == id);
      if (index != -1) {
        _employees[index] = updated;
      }
      _status = EmployeeStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update employee';
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEmployee(int id) async {
    _status = EmployeeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await _employeeService.deleteEmployee(id);
      _employees.removeWhere((e) => e.id == id);
      _status = EmployeeStatus.success;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Failed to delete employee';
      _status = EmployeeStatus.error;
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
