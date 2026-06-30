import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/models/leave_request.dart';
import 'package:sistem_cuti_mobile/providers/leave_request_provider.dart';
import 'package:sistem_cuti_mobile/screens/leave_requests/leave_request_detail_screen.dart';
import 'package:sistem_cuti_mobile/screens/leave_requests/leave_request_form_screen.dart';
import 'package:sistem_cuti_mobile/utils/page_transitions.dart';
import 'package:sistem_cuti_mobile/widgets/app_dialog.dart';
import 'package:sistem_cuti_mobile/widgets/leave_request_card.dart';
import 'package:sistem_cuti_mobile/widgets/loading_widget.dart';

class LeaveRequestListScreen extends StatefulWidget {
  const LeaveRequestListScreen({super.key});

  @override
  State<LeaveRequestListScreen> createState() => _LeaveRequestListScreenState();
}

class _LeaveRequestListScreenState extends State<LeaveRequestListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeaveRequestProvider>().fetchLeaveRequests();
    });
  }

  Future<void> _deleteLeaveRequest(LeaveRequest leaveRequest) async {
    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Pengajuan Cuti',
      message: 'Apakah Anda yakin ingin menghapus pengajuan cuti ini?',
      confirmText: 'Hapus',
      isDanger: true,
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<LeaveRequestProvider>()
          .deleteLeaveRequest(leaveRequest.id);
      if (success && mounted) {
        AppDialog.showSuccess(
          context: context,
          message: 'Pengajuan cuti berhasil dihapus',
        );
      } else if (mounted) {
        AppDialog.showError(
          context: context,
          message: context.read<LeaveRequestProvider>().errorMessage ??
              'Gagal menghapus pengajuan cuti',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LeaveRequestProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Pengajuan Cuti'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            SlidePageRoute(page: const LeaveRequestFormScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: provider.isLoading && provider.leaveRequests.isEmpty
          ? const LoadingWidget(message: 'Memuat pengajuan cuti...')
          : RefreshIndicator(
              onRefresh: () => provider.fetchLeaveRequests(),
              color: AppTheme.primaryColor,
              child: provider.leaveRequests.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.event_busy_outlined,
                                  size: 64,
                                  color: AppTheme.textSecondary
                                      .withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum ada pengajuan cuti',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16).copyWith(bottom: 80),
                      itemCount: provider.leaveRequests.length,
                      itemBuilder: (context, index) {
                        final leaveRequest = provider.leaveRequests[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LeaveRequestCard(
                            leaveRequest: leaveRequest,
                            onTap: () {
                              Navigator.of(context).push(
                                SlidePageRoute(
                                  page: LeaveRequestDetailScreen(
                                    leaveRequestId: leaveRequest.id,
                                  ),
                                ),
                              );
                            },
                            onEdit: () {
                              Navigator.of(context).push(
                                SlidePageRoute(
                                  page: LeaveRequestFormScreen(
                                    leaveRequest: leaveRequest,
                                  ),
                                ),
                              );
                            },
                            onDelete: () => _deleteLeaveRequest(leaveRequest),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
