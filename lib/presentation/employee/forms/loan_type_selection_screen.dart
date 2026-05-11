import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/contact_model.dart';
import 'home_loan_form.dart';
import 'personal_loan_form.dart';
import 'business_loan_form.dart';
import 'education_loan_form.dart';
import 'vehicle_loan_form.dart';
import 'gold_loan_form.dart';
import 'agriculture_loan_form.dart';

class LoanTypeSelectionScreen extends StatelessWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const LoanTypeSelectionScreen({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Loan Type'),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.background,
              AppColors.primary.withOpacity(0.1),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              FadeInDown(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Great! ${contact.name} is interested',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select the type of loan they need',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Loan Type Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _buildLoanTypeCard(
                    context,
                    'Home Loan',
                    Icons.home,
                    AppColors.homeLoan,
                    'Property purchase & construction',
                        () => _navigateToForm(context, 'home'),
                    0, // ✅ FIXED - removed 'delay:' label
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Personal Loan',
                    Icons.person,
                    AppColors.personalLoan,
                    'Instant personal financing',
                        () => _navigateToForm(context, 'personal'),
                    100,
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Business Loan',
                    Icons.business,
                    AppColors.businessLoan,
                    'SME & business funding',
                        () => _navigateToForm(context, 'business'),
                    200,
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Education Loan',
                    Icons.school,
                    AppColors.educationLoan,
                    'Study in India/abroad',
                        () => _navigateToForm(context, 'education'),
                    300,
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Vehicle Loan',
                    Icons.directions_car,
                    AppColors.vehicleLoan,
                    'Car/two-wheeler financing',
                        () => _navigateToForm(context, 'vehicle'),
                    400,
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Gold Loan',
                    Icons.diamond,
                    AppColors.goldLoan,
                    'Loan against gold',
                        () => _navigateToForm(context, 'gold'),
                    500,
                  ),
                  _buildLoanTypeCard(
                    context,
                    'Agriculture Loan',
                    Icons.agriculture,
                    AppColors.agricultureLoan,
                    'Kisan credit & farming',
                        () => _navigateToForm(context, 'agriculture'),
                    600,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoanTypeCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      String description,
      VoidCallback onTap,
      int delay,
      ) {
    return FadeInUp(
      delay: Duration(milliseconds: delay), // ✅ FIXED
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 36),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToForm(BuildContext context, String loanType) {
    Widget formScreen;

    switch (loanType) {
      case 'home':
        formScreen = HomeLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'personal':
        formScreen = PersonalLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'business':
        formScreen = BusinessLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'education':
        formScreen = EducationLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'vehicle':
        formScreen = VehicleLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'gold':
        formScreen = GoldLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      case 'agriculture':
        formScreen = AgricultureLoanForm(
          contact: contact,
          employeeId: employeeId,
          employeeName: employeeName,
        );
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => formScreen),
    );
  }
}