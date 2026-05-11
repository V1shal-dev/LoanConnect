import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/models/call_model.dart';
import '../../../data/models/loan_application_model.dart';

class ContactDetailScreen extends StatefulWidget {
  final ContactModel contact;

  const ContactDetailScreen({super.key, required this.contact});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<CallModel> _callHistory = [];
  LoanApplicationModel? _loanApplication;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      // Load call history
      final callsSnapshot = await FirebaseFirestore.instance
          .collection('calls')
          .where('contactId', isEqualTo: widget.contact.id)
          .orderBy('callDate', descending: true)
          .get();

      _callHistory = callsSnapshot.docs
          .map((doc) => CallModel.fromFirestore(doc))
          .toList();

      // Load loan application if exists
      if (widget.contact.loanType != null) {
        final appSnapshot = await FirebaseFirestore.instance
            .collection('loan_applications')
            .where('contactId', isEqualTo: widget.contact.id)
            .limit(1)
            .get();

        if (appSnapshot.docs.isNotEmpty) {
          _loanApplication = LoanApplicationModel.fromFirestore(
            appSnapshot.docs.first,
          );
        }
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error loading data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Details'),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Info', icon: Icon(Icons.info_outline, size: 20)),
            Tab(text: 'Calls', icon: Icon(Icons.phone_outlined, size: 20)),
            Tab(
                text: 'Application',
                icon: Icon(Icons.description_outlined, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInfoTab(),
          _buildCallsTab(),
          _buildApplicationTab(),
        ],
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Section
          FadeInDown(
            child: _buildProfileSection(),
          ),
          const SizedBox(height: 24),

          // Contact Information
          FadeInUp(
            delay: const Duration(milliseconds: 100),
            child: _buildSectionCard(
              'Contact Information',
              Icons.contact_phone_outlined,
              [
                _buildInfoRow(
                    Icons.phone_outlined, 'Phone', widget.contact.phone),
                _buildInfoRow(
                    Icons.email_outlined, 'Email', widget.contact.email),
                _buildInfoRow(Icons.location_on_outlined, 'Address',
                    widget.contact.address),
                _buildInfoRow(
                    Icons.location_city_outlined, 'City', widget.contact.city),
                _buildInfoRow(
                    Icons.map_outlined, 'State', widget.contact.state),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Status Information
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: _buildSectionCard(
              'Status Information',
              Icons.flag_outlined,
              [
                _buildInfoRow(Icons.people_outline, 'Assigned To',
                    widget.contact.assignedToName ?? 'Unassigned'),
                _buildInfoRow(
                    Icons.flag, 'Status', _formatStatus(widget.contact.status)),
                if (widget.contact.loanType != null)
                  _buildInfoRow(Icons.account_balance, 'Loan Type',
                      _formatLoanType(widget.contact.loanType!)),
                _buildInfoRow(Icons.phone_in_talk, 'Total Calls',
                    widget.contact.totalCalls.toString()),
                _buildInfoRow(Icons.calendar_today, 'Added On',
                    DateFormatter.formatDate(widget.contact.createdAt)),
                if (widget.contact.lastCallDate != null)
                  _buildInfoRow(
                      Icons.access_time,
                      'Last Call',
                      DateFormatter.formatDateTime(
                          widget.contact.lastCallDate!)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          FadeInUp(
            delay: const Duration(milliseconds: 300),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _makeCall(widget.contact.phone),
                    icon: const Icon(Icons.phone),
                    label: const Text('Call'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _sendEmail(widget.contact.email),
                    icon: const Icon(Icons.email),
                    label: const Text('Email'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_callHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.phone_disabled_outlined,
              size: 80,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Call History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Call records will appear here',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _callHistory.length,
      itemBuilder: (context, index) {
        final call = _callHistory[index];
        return FadeInUp(
          delay: Duration(milliseconds: index * 50),
          child: _buildCallHistoryCard(call),
        );
      },
    );
  }

  Widget _buildApplicationTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loanApplication == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 80,
              color: AppColors.textLight,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Loan Application',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Loan application details will appear here',
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionCard(
            'Application Details',
            Icons.description_outlined,
            [
              _buildInfoRow(Icons.account_balance, 'Loan Type',
                  _formatLoanType(_loanApplication!.loanType)),
              _buildInfoRow(
                  Icons.person, 'Employee', _loanApplication!.employeeName),
              _buildInfoRow(Icons.flag, 'Status',
                  _formatStatus(_loanApplication!.applicationStatus)),
              _buildInfoRow(Icons.calendar_today, 'Submitted',
                  DateFormatter.formatDateTime(_loanApplication!.submittedAt)),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionCard(
            'Form Data',
            Icons.list_alt,
            _loanApplication!.formData.entries.map((entry) {
              return _buildInfoRow(
                Icons.chevron_right,
                _formatFieldName(entry.key),
                entry.value.toString(),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child: Text(
              widget.contact.name[0].toUpperCase(),
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.contact.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _formatStatus(widget.contact.status),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallHistoryCard(CallModel call) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _getStatusColor(call.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.phone_in_talk,
            color: _getStatusColor(call.status),
          ),
        ),
        title: Text(
          call.employeeName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Duration: ${DateFormatter.formatCallDuration(call.duration)}',
              style: const TextStyle(fontSize: 13),
            ),
            if (call.notes != null && call.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                call.notes!,
                style: const TextStyle(fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(call.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                _formatStatus(call.status),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _getStatusColor(call.status),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormatter.formatTimeAgo(call.callDate),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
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

  String _formatFieldName(String field) {
    return field
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showError('Cannot make call');
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      _showError('Cannot send email');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }
}