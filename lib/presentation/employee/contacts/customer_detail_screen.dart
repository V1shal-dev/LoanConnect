import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../data/models/contact_model.dart';
import '../call/call_screen.dart';

class CustomerDetailScreen extends StatelessWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const CustomerDetailScreen({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Gradient
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 60),
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Text(
                          contact.name[0].toUpperCase(),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        contact.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Information Card
                  FadeInUp(
                    child: _buildInfoCard(
                      context,
                      'Contact Information',
                      Icons.contact_phone_outlined,
                      [
                        _buildInfoRow(Icons.phone_outlined, 'Phone', contact.phone),
                        _buildInfoRow(Icons.email_outlined, 'Email', contact.email),
                        _buildInfoRow(Icons.location_on_outlined, 'Address', contact.address),
                        _buildInfoRow(Icons.location_city_outlined, 'City', contact.city),
                        _buildInfoRow(Icons.map_outlined, 'State', contact.state),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Call Statistics Card
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: _buildInfoCard(
                      context,
                      'Call Statistics',
                      Icons.analytics_outlined,
                      [
                        _buildInfoRow(Icons.phone_in_talk, 'Total Calls', contact.totalCalls.toString()),
                        _buildInfoRow(Icons.flag, 'Status', _formatStatus(contact.status)),
                        if (contact.loanType != null)
                          _buildInfoRow(Icons.account_balance, 'Loan Type', _formatLoanType(contact.loanType!)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Column(
                      children: [
                        CustomButton(
                          text: 'Start Call',
                          onPressed: () => _startCall(context),
                          icon: Icons.phone,
                          backgroundColor: AppColors.success,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Message',
                                onPressed: () => _sendSMS(contact.phone),
                                icon: Icons.message,
                                isOutlined: true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomButton(
                                text: 'Email',
                                onPressed: () => _sendEmail(contact.email),
                                icon: Icons.email,
                                isOutlined: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context,
      String title,
      IconData icon,
      List<Widget> children,
      ) {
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

  void _startCall(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CallScreen(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        ),
      ),
    ).then((value) {
      if (value == true) {
        Navigator.pop(context, true); // Return to previous screen with success
      }
    });
  }

  Future<void> _sendSMS(String phone) async {
    final uri = Uri.parse('sms:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}