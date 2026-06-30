import 'package:sistem_cuti_mobile/models/employee.dart';
import 'package:sistem_cuti_mobile/services/api_service.dart';

class EmployeeService {
  final ApiService _api = ApiService();

  Future<List<Employee>> getEmployees({String? search}) async {
    final response = await _api.get(
      '/employees',
      queryParams: search != null && search.isNotEmpty
          ? {'search': search}
          : null,
    );

    final data = response['data'] as List;
    return data
        .map((json) => Employee.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Employee> getEmployee(int id) async {
    final response = await _api.get('/employees/$id');
    return Employee.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Employee> createEmployee(Map<String, dynamic> data) async {
    final response = await _api.post('/employees', data);
    return Employee.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<Employee> updateEmployee(int id, Map<String, dynamic> data) async {
    final response = await _api.put('/employees/$id', data);
    return Employee.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> deleteEmployee(int id) async {
    await _api.delete('/employees/$id');
  }
}
