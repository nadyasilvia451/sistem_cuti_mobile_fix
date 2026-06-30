import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sistem_cuti_mobile/config/theme.dart';
import 'package:sistem_cuti_mobile/models/leave_request.dart';
import 'package:sistem_cuti_mobile/providers/leave_request_provider.dart';
import 'package:sistem_cuti_mobile/screens/leave_requests/leave_request_form_screen.dart';
import 'package:sistem_cuti_mobile/utils/page_transitions.dart';
import 'package:sistem_cuti_mobile/widgets/app_button.dart';
import 'package:sistem_cuti_mobile/widgets/app_card.dart';
import 'package:sistem_cuti_mobile/widgets/app_dialog.dart';
import 'package:sistem_cuti_mobile/widgets/loading_widget.dart';
import 'package:sistem_cuti_mobile/widgets/status_badge.dart';

class LeaveRequestDetailScreen extends StatefulWidget {
  final int leaveRequestId;

  const LeaveRequestDetailScreen({
    super.key,
    required this.leaveRequestId,
  });

  @override
  State<LeaveRequestDetailScreen> createState() =>
      _LeaveRequestDetailScreenState();
}

class _LeaveRequestDetailScreenState extends State<LeaveRequestDetailScreen> {
  LeaveRequest? _leaveRequest;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final result = await context
        .read<LeaveRequestProvider>()
        .getLeaveRequest(widget.leaveRequestId);
    if (mounted) {
      setState(() {
        _leaveRequest = result;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteLeaveRequest() async {
    final confirmed = await AppDialog.showConfirm(
      context: context,
      title: 'Delete Leave Request',
      message: 'Are you sure you want to delete this leave request?',
      confirmText: 'Delete',
      isDanger: true,
    );

    if (confirmed == true && mounted) {
      final success = await context
          .read<LeaveRequestProvider>()
          .deleteLeaveRequest(widget.leaveRequestId);
      if (success && mounted) {
        Navigator.pop(context);
      } else if (mounted) {
        AppDialog.showError(
          context: context,
          message: 'Failed to delete leave request',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Leave Request Detail'),
        actions: [
          if (_leaveRequest != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  SlidePageRoute(
                    page: LeaveRequestFormScreen(
                      leaveRequest: _leaveRequest,
                    ),
                  ),
                ).then((_) => _loadDetail());
              },
            ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading details...')
          : _leaveRequest == null
              ? Center(
                  child: Text(
                    'Leave request not found',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Status',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                StatusBadge(status: _leaveRequest!.status),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DetailRow(
                              icon: Icons.person_outline,
                              label: 'Employee',
                              value: _leaveRequest!.employee?.name ??
                                  'Employee #${_leaveRequest!.employeeId}',
                            ),
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.category_outlined,
                              label: 'Leave Type',
                              value: _leaveRequest!.leaveType,
                            ),
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.calendar_today_outlined,
                              label: 'Start Date',
                              value: _leaveRequest!.startDate,
                            ),
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.event_outlined,
                              label: 'End Date',
                              value: _leaveRequest!.endDate,
                            ),
                            const Divider(height: 24),
                            _DetailRow(
                              icon: Icons.notes_outlined,
                              label: 'Reason',
                              value: _leaveRequest!.reason,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppButton(
                        text: 'Delete Leave Request',
                        backgroundColor: AppTheme.dangerColor,
                        onPressed: _deleteLeaveRequest,
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
