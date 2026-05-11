import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/models/call_model.dart';
import '../../../data/services/export_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _isLoading = true;

  // Stats
  int _totalContacts = 0;
  int _totalCalls = 0;
  int _interestedCount = 0;
  double _conversionRate = 0;

  Map<String, int> _statusDistribution = {};
  Map<String, int> _loanTypeDistribution = {};
  List<Map<String, dynamic>> _employeeStats = [];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    try {
      // Load contacts
      final contactsSnapshot =
          await FirebaseFirestore.instance.collection('contacts').get();

      _totalContacts = contactsSnapshot.docs.length;

      // Calculate status distribution
      _statusDistribution = {};
      _loanTypeDistribution = {};
      _interestedCount = 0;

      for (var doc in contactsSnapshot.docs) {
        final contact = ContactModel.fromFirestore(doc);

        // Status distribution
        _statusDistribution[contact.status] =
            (_statusDistribution[contact.status] ?? 0) + 1;

        // Interested count
        if (contact.status == 'interested') {
          _interestedCount++;
        }

        // Loan type distribution
        if (contact.loanType != null) {
          _loanTypeDistribution[contact.loanType!] =
              (_loanTypeDistribution[contact.loanType!] ?? 0) + 1;
        }
      }

      // Load calls
      final callsSnapshot =
          await FirebaseFirestore.instance.collection('calls').get();

      _totalCalls = callsSnapshot.docs.length;

      // Calculate conversion rate
      if (_totalCalls > 0) {
        _conversionRate = (_interestedCount / _totalCalls) * 100;
      }

      // Calculate employee stats
      final employeesSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'employee')
          .get();

      _employeeStats = [];
      for (var employeeDoc in employeesSnapshot.docs) {
        final employeeId = employeeDoc.id;
        final employeeName = employeeDoc.data()['name'];

        // Count assigned contacts
        final assignedContacts = contactsSnapshot.docs
            .where((doc) => doc.data()['assignedTo'] == employeeId)
            .length;

        // Count calls made
        final callsMade = callsSnapshot.docs
            .where((doc) => doc.data()['employeeId'] == employeeId)
            .length;

        // Count interested leads
        final interestedLeads = contactsSnapshot.docs.where((doc) {
          final data = doc.data();
          return data['assignedTo'] == employeeId &&
              data['status'] == 'interested';
        }).length;

        _employeeStats.add({
          'name': employeeName,
          'assignedContacts': assignedContacts,
          'callsMade': callsMade,
          'interestedLeads': interestedLeads,
          'conversionRate':
              callsMade > 0 ? (interestedLeads / callsMade * 100) : 0,
        });
      }

      // Sort by calls made
      _employeeStats.sort((a, b) => b['callsMade'].compareTo(a['callsMade']));

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading analytics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Reports'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _exportReport,
            icon: const Icon(Icons.download),
            tooltip: 'Export Report',
          ),
          IconButton(
            onPressed: _loadAnalytics,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Key Metrics
            FadeInDown(
              child: _buildKeyMetrics(),
            ),
            const SizedBox(height: 24),

            // Status Distribution Chart
            FadeInUp(
              delay: const Duration(milliseconds: 100),
              child: _buildStatusChart(),
            ),
            const SizedBox(height: 24),

            // Loan Type Distribution
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: _buildLoanTypeChart(),
            ),
            const SizedBox(height: 24),

            // Employee Performance
            FadeInUp(
              delay: const Duration(milliseconds: 300),
              child: _buildEmployeePerformance(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyMetrics() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildMetricCard(
          'Total Contacts',
          _totalContacts.toString(),
          Icons.people_outline,
          AppColors.primary,
        ),
        _buildMetricCard(
          'Total Calls',
          _totalCalls.toString(),
          Icons.phone_outlined,
          AppColors.interested,
        ),
        _buildMetricCard(
          'Interested',
          _interestedCount.toString(),
          Icons.thumb_up_outlined,
          AppColors.success,
        ),
        _buildMetricCard(
          'Conversion',
          '${_conversionRate.toStringAsFixed(1)}%',
          Icons.trending_up,
          AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Status Distribution',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: _statusDistribution.entries.map((entry) {
                  return PieChartSectionData(
                    value: entry.value.toDouble(),
                    title: '${entry.value}',
                    color: _getStatusColor(entry.key),
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: _statusDistribution.entries.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getStatusColor(entry.key),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatStatus(entry.key),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLoanTypeChart() {
    if (_loanTypeDistribution.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Loan Type Distribution',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          ..._loanTypeDistribution.entries.map((entry) {
            final percentage =
                (entry.value / _totalContacts * 100).toStringAsFixed(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatLoanType(entry.key),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${entry.value} ($percentage%)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: entry.value / _totalContacts,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation(
                      _getLoanTypeColor(entry.key),
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEmployeePerformance() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Employee Performance',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          if (_employeeStats.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No employee data available',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _employeeStats.length,
              itemBuilder: (context, index) {
                final employee = _employeeStats[index];
                return _buildEmployeeCard(employee, index + 1);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(Map<String, dynamic> employee, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Rank Badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: rank <= 3
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [Colors.grey[400]!, Colors.grey[500]!],
                        ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$rank',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Employee Name
              Expanded(
                child: Text(
                  employee['name'],
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              // Conversion Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getConversionColor(employee['conversionRate'])
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${employee['conversionRate'].toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getConversionColor(employee['conversionRate']),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildEmployeeStat(
                'Assigned',
                employee['assignedContacts'].toString(),
                Icons.assignment_outlined,
                AppColors.primary,
              ),
              _buildEmployeeStat(
                'Calls',
                employee['callsMade'].toString(),
                Icons.phone_outlined,
                AppColors.info,
              ),
              _buildEmployeeStat(
                'Interested',
                employee['interestedLeads'].toString(),
                Icons.thumb_up_outlined,
                AppColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'interested':
        return AppColors.interested;
      case 'not_interested':
        return AppColors.notInterested;
      case 'no_answer':
        return AppColors.noAnswer;
      case 'callback_requested':
        return AppColors.callbackRequested;
      case 'wrong_number':
        return AppColors.wrongNumber;
      case 'rejected':
        return AppColors.rejected;
      case 'line_busy':
        return AppColors.lineBusy;
      case 'not_reachable':
        return AppColors.notReachable;
      case 'follow_up':
        return AppColors.followUp;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getLoanTypeColor(String loanType) {
    switch (loanType) {
      case 'home':
        return AppColors.homeLoan;
      case 'personal':
        return AppColors.personalLoan;
      case 'business':
        return AppColors.businessLoan;
      case 'education':
        return AppColors.educationLoan;
      case 'vehicle':
        return AppColors.vehicleLoan;
      case 'gold':
        return AppColors.goldLoan;
      case 'agriculture':
        return AppColors.agricultureLoan;
      default:
        return AppColors.primary;
    }
  }

  Color _getConversionColor(double rate) {
    if (rate >= 50) return AppColors.success;
    if (rate >= 30) return AppColors.warning;
    return AppColors.error;
  }

  // ✅ FIXED - Helper methods properly placed
  String _formatStatus(String status) {
    return status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatLoanType(String loanType) {
    return loanType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Future<void> _exportReport() async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Generating report...'),
            ],
          ),
        ),
      );
      // Generate report data
      final reportData = {
        'generated_at': DateTime.now().toIso8601String(),
        'total_contacts': _totalContacts,
        'total_calls': _totalCalls,
        'interested_count': _interestedCount,
        'conversion_rate': _conversionRate,
        'status_distribution': _statusDistribution,
        'loan_type_distribution': _loanTypeDistribution,
        'employee_stats': _employeeStats,
      };

      // TODO: Implement actual report export
      // For now, just show success message

      Navigator.pop(context); // Close loading dialog

      _showSuccess('Report generated successfully');
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      _showError('Error generating report: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.success),
    );
  }
}
