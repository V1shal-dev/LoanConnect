import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class EducationLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const EducationLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<EducationLoanForm> createState() => _EducationLoanFormState();
}

class _EducationLoanFormState extends State<EducationLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _courseNameController = TextEditingController();
  final _universityController = TextEditingController();
  final _courseDurationController = TextEditingController();
  final _courseFeeController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _coApplicantController = TextEditingController();
  final _coApplicantIncomeController = TextEditingController();
  final _collateralController = TextEditingController();

  String _studyLocation = 'india';

  @override
  void dispose() {
    _courseNameController.dispose();
    _universityController.dispose();
    _courseDurationController.dispose();
    _courseFeeController.dispose();
    _loanAmountController.dispose();
    _coApplicantController.dispose();
    _coApplicantIncomeController.dispose();
    _collateralController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'course_name': _courseNameController.text.trim(),
      'university': _universityController.text.trim(),
      'study_location': _studyLocation,
      'course_duration': _courseDurationController.text.trim(),
      'course_fee': _courseFeeController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'co_applicant': _coApplicantController.text.trim(),
      'co_applicant_income': _coApplicantIncomeController.text.trim(),
      'collateral': _collateralController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'education',
      formTitle: 'Education Loan Application',
      formIcon: Icons.school,
      formColor: AppColors.educationLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _courseNameController,
          label: 'Course Name',
          hint: 'e.g., MBA, MS, B.Tech',
          prefixIcon: Icons.book,
          validator: (value) => Validators.validateRequired(value, 'Course name'),
        ),
        CustomTextField(
          controller: _universityController,
          label: 'University/Institute',
          hint: 'Enter university name',
          prefixIcon: Icons.school,
          validator: (value) => Validators.validateRequired(value, 'University'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Study Location',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _studyLocation,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'india',
                      child: Text('India'),
                    ),
                    DropdownMenuItem(
                      value: 'abroad',
                      child: Text('Abroad'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _studyLocation = value!);
                  },
                ),
              ),
            ),
          ],
        ),
        CustomTextField(
          controller: _courseDurationController,
          label: 'Course Duration (Years)',
          hint: 'e.g., 2',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Course duration'),
        ),
        CustomTextField(
          controller: _courseFeeController,
          label: 'Total Course Fee (₹)',
          hint: 'e.g., 1000000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 800000',
          prefixIcon: Icons.account_balance,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _coApplicantController,
          label: 'Co-Applicant Name',
          hint: 'Parent/Guardian name',
          prefixIcon: Icons.people,
          validator: (value) => Validators.validateRequired(value, 'Co-applicant name'),
        ),
        CustomTextField(
          controller: _coApplicantIncomeController,
          label: 'Co-Applicant Income (₹)',
          hint: 'Monthly income',
          prefixIcon: Icons.money,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _collateralController,
          label: 'Collateral Details (if any)',
          hint: 'Property, FD, etc.',
          prefixIcon: Icons.security,
          maxLines: 2,
        ),
      ],
    );
  }
}