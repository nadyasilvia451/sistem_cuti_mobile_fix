import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/models/employee.dart';
import 'package:sistem_cuti_mobile/providers/employee_provider.dart';
import 'package:sistem_cuti_mobile/utils/validators.dart';
import 'package:sistem_cuti_mobile/widgets/app_button.dart';
import 'package:sistem_cuti_mobile/widgets/app_dialog.dart';
import 'package:sistem_cuti_mobile/widgets/app_text_field.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  bool get isEditing => widget.employee != null;

  String? _selectedPosition;
  String? _selectedDepartment;

  final List<String> _positions = [
    'Manager',
    'Supervisor',
    'Staff',
    'Admin',
    'HRD',
  ];

  final List<String> _departments = [
    'Teknologi Informasi',
    'Keuangan',
    'SDM',
    'Operasional',
    'Pemasaran',
  ];

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.employee?.name ?? '');

    _emailController =
        TextEditingController(text: widget.employee?.email ?? '');

    _phoneController =
        TextEditingController(text: widget.employee?.phone ?? '');

    _selectedPosition = widget.employee?.position;
    _selectedDepartment = widget.employee?.department;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'position': _selectedPosition,
      'department': _selectedDepartment,
    };

    final provider = context.read<EmployeeProvider>();

    bool success;

    if (isEditing) {
      success = await provider.updateEmployee(widget.employee!.id, data);
    } else {
      success = await provider.createEmployee(data);
    }

    if (!mounted) return;

    if (success) {
  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Berhasil"),
      content: Text(
        isEditing
            ? "Data karyawan berhasil diperbarui."
            : "Data karyawan berhasil ditambahkan.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("OK"),
        ),
      ],
    ),
  );

  if (mounted) {
    Navigator.pop(context);
  }
} else {
  AppDialog.showError(
    context: context,
    message: provider.errorMessage ?? "Operasi gagal",
  );
}
} // <-- PENUTUP METHOD _handleSubmit()

@override
Widget build(BuildContext context) {
    final provider = context.watch<EmployeeProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Karyawan' : 'Tambah Karyawan',
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  controller: _nameController,
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  prefixIcon: Icons.person_outline,
                  validator: (value) =>
                      Validators.required(value, 'Nama Lengkap'),
                ),

                const SizedBox(height: 20),

                AppTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Masukkan email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                ),

                const SizedBox(height: 20),

                AppTextField(
                  controller: _phoneController,
                  label: 'Nomor Telepon',
                  hint: 'Masukkan nomor telepon',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  validator: Validators.phone,
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<String>(
                  value: _selectedPosition,
                  decoration: InputDecoration(
                    labelText: 'Jabatan',
                    prefixIcon: const Icon(Icons.work_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _positions
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPosition = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Silakan pilih jabatan' : null,
                ),

                const SizedBox(height: 20),

                DropdownButtonFormField<String>(
                  value: _selectedDepartment,
                  decoration: InputDecoration(
                    labelText: 'Departemen',
                    prefixIcon: const Icon(Icons.business_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _departments
                      .map(
                        (item) => DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedDepartment = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Silakan pilih departemen' : null,
                ),

                const SizedBox(height: 32),

                AppButton(
                  text: isEditing
                      ? 'Perbarui Data'
                      : 'Tambah Karyawan',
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