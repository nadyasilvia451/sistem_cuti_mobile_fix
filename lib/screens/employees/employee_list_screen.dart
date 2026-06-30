import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/models/employee.dart';
import 'package:sistem_cuti_mobile/providers/employee_provider.dart';
import 'package:sistem_cuti_mobile/screens/employees/employee_form_screen.dart';
import 'package:sistem_cuti_mobile/utils/page_transitions.dart';
import 'package:sistem_cuti_mobile/widgets/app_dialog.dart';
import 'package:sistem_cuti_mobile/widgets/employee_card.dart';
import 'package:sistem_cuti_mobile/widgets/loading_widget.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmployeeProvider>().fetchEmployees();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    context.read<EmployeeProvider>().setSearchQuery(query);
    context.read<EmployeeProvider>().fetchEmployees(search: query);
  }

  Future<void> _deleteEmployee(Employee employee) async {
    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Karyawan',
      message: 'Apakah Anda yakin ingin menghapus ${employee.name}?',
      confirmText: 'Hapus',
      isDanger: true,
    );

    if (confirmed == true && mounted) {
      final success =
          await context.read<EmployeeProvider>().deleteEmployee(employee.id);
      if (success && mounted) {
        AppDialog.showSuccess(
          context: context,
          message: 'Data karyawan berhasil dihapu',
        );
      } else if (mounted) {
        AppDialog.showError(
          context: context,
          message: context.read<EmployeeProvider>().errorMessage ??
              'Gagal menghapus data karyawan',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EmployeeProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            SlidePageRoute(page: const EmployeeFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Cari karyawan...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderColor),
                ),
              ),
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.employees.isEmpty
                ? const LoadingWidget(message: 'Memuat data karyawan...')
                : RefreshIndicator(
                    onRefresh: () => provider.fetchEmployees(
                      search: provider.searchQuery,
                    ),
                    color: AppTheme.primaryColor,
                    child: provider.employees.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(
                                height:
                                    MediaQuery.of(context).size.height * 0.4,
                                child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.people_outline,
                                        size: 64,
                                        color: AppTheme.textSecondary
                                            .withOpacity(0.5),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        provider.searchQuery.isNotEmpty
                                            ? 'Tidak ada karyawan yang ditemukan'
                                            : 'Belum ada data karyawan',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                            itemCount: provider.employees.length,
                            itemBuilder: (context, index) {
                              final employee = provider.employees[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: EmployeeCard(
                                  employee: employee,
                                  onEdit: () {
                                    Navigator.of(context).push(
                                      SlidePageRoute(
                                        page: EmployeeFormScreen(
                                          employee: employee,
                                        ),
                                      ),
                                    );
                                  },
                                  onDelete: () => _deleteEmployee(employee),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
