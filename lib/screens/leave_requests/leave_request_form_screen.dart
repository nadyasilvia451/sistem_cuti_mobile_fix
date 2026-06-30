import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/models/employee.dart';
import 'package:sistem_cuti_mobile/models/leave_request.dart';
import 'package:sistem_cuti_mobile/providers/employee_provider.dart';
import 'package:sistem_cuti_mobile/providers/leave_request_provider.dart';
import 'package:sistem_cuti_mobile/utils/validators.dart';
import 'package:sistem_cuti_mobile/widgets/app_button.dart';
import 'package:sistem_cuti_mobile/widgets/app_dialog.dart';
import 'package:sistem_cuti_mobile/widgets/app_text_field.dart';

class LeaveRequestFormScreen extends StatefulWidget {
  final LeaveRequest? leaveRequest;

  const LeaveRequestFormScreen({super.key, this.leaveRequest});

  @override
  State<LeaveRequestFormScreen> createState() => _LeaveRequestFormScreenState();
}

class _LeaveRequestFormScreenState extends State<LeaveRequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _leaveTypeController;
  late final TextEditingController _reasonController;

  int? _selectedEmployeeId;
  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedStatus = 'pending';
  List<Employee> _employees = [];

  bool get isEditing => widget.leaveRequest != null;

  final List<String> _leaveTypes = [
  'Cuti Tahunan',
  'Cuti Sakit',
  'Cuti Pribadi',
  'Cuti Melahirkan',
  'Cuti Darurat',
];

  final List<String> _statuses = ['Menunggu', 'Disetujui', 'Ditolak'];

  @override
  void initState() {
    super.initState();
    _leaveTypeController =
        TextEditingController(text: widget.leaveRequest?.leaveType ?? '');
    _reasonController =
        TextEditingController(text: widget.leaveRequest?.reason ?? '');

    if (isEditing) {
      _selectedEmployeeId = widget.leaveRequest!.employeeId;
      _startDate = DateTime.parse(widget.leaveRequest!.startDate);
      _endDate = DateTime.parse(widget.leaveRequest!.endDate);
      _selectedStatus = widget.leaveRequest!.status;
    }

    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    final provider = context.read<EmployeeProvider>();
    await provider.fetchEmployees();
    if (mounted) {
      setState(() => _employees = provider.employees);
    }
  }

  @override
  void dispose() {
    _leaveTypeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? _startDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEmployeeId == null) {
      AppDialog.showError(context: context, message: 'Silakan pilih karyawan');
      return;
    }

    if (_startDate == null || _endDate == null) {
      AppDialog.showError(context: context, message: 'Silakan pilih tanggal mulai dan tanggal selesai');
      return;
    }

    final data = {
      'employee_id': _selectedEmployeeId,
      'leave_type': _leaveTypeController.text.trim(),
      'start_date': _formatDate(_startDate),
      'end_date': _formatDate(_endDate),
      'reason': _reasonController.text.trim(),
      'status': _selectedStatus,
    };

    final provider = context.read<LeaveRequestProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateLeaveRequest(widget.leaveRequest!.id, data);
    } else {
      success = await provider.createLeaveRequest(data);
    }

    if (!mounted) return;

    if (success) {
      await AppDialog.showSuccess(
        context: context,
        message: isEditing
            ? 'Pengajuan cuti berhasil diperbarui'
            : 'Pengajuan cuti berhasil ditambahkan',
      );
      if (mounted) {
      Navigator.pop(context, true);
    } 
    }else {
      AppDialog.showError(
        context: context,
        message: provider.errorMessage ?? 'Operasi gagal',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeaveRequestProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(isEditing ? 'Ubah Pengajuan Cuti' : 'Tambah Pengajuan Cuti'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Karyawan',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
  isExpanded: true,
  value: _selectedEmployeeId,
  decoration: InputDecoration(
    hintText: 'Pilih karyawan',
    filled: true,
    fillColor: AppTheme.cardColor,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 16,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppTheme.borderColor),
    ),
  ),
  items: _employees.map((employee) {
    return DropdownMenuItem<int>(
      value: employee.id,
      child: Text(
        employee.name,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }).toList(),
  onChanged: (value) {
    setState(() {
      _selectedEmployeeId = value;
    });
  },
  validator: (value) =>
      value == null ? 'Silakan pilih karyawan' : null,
),
                const SizedBox(height: 20),
                Text(
                  'Jenis Cuti',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _leaveTypeController.text.isNotEmpty &&
                          _leaveTypes.contains(_leaveTypeController.text)
                      ? _leaveTypeController.text
                      : null,
                  decoration: InputDecoration(
                    hintText: 'Pilih jenis cuti',
                    filled: true,
                    fillColor: AppTheme.cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppTheme.borderColor),
                    ),
                  ),
                  items: _leaveTypes.map((type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
                  onChanged: (value) {
                    _leaveTypeController.text = value ?? '';
                  },
                  validator: (value) =>
                      value == null ? 'Silakan pilih jenis cuti' : null,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanggal Mulai',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(true),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.borderColor),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 20,
                                      color: AppTheme.textSecondary),
                                  const SizedBox(width: 8),
                                  Text(
                                    _startDate != null
                                        ? _formatDate(_startDate)
                                        : 'Pilih tanggal',
                                    style: TextStyle(
                                      color: _startDate != null
                                          ? AppTheme.textPrimary
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tanggal Selesai',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectDate(false),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.borderColor),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 20,
                                      color: AppTheme.textSecondary),
                                  const SizedBox(width: 8),
                                  Text(
                                    _endDate != null
                                        ? _formatDate(_endDate)
                                        : 'Pilih tanggal',
                                    style: TextStyle(
                                      color: _endDate != null
                                          ? AppTheme.textPrimary
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  controller: _reasonController,
                  label: 'Alasan',
                  hint: 'Masukkan alasan cuti',
                  validator: (value) => Validators.required(value, 'Alasan'),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Status',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppTheme.cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: AppTheme.borderColor),
                      ),
                    ),
                    items: _statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedStatus = value ?? 'pending');
                    },
                  ),
                ],
                const SizedBox(height: 32),
                AppButton(
                  text: isEditing ? 'Perbarui Pengajuan' : 'Ajukan Cuti',
                  isLoading: provider.isLoading,
                  onPressed: _handleSubmit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
