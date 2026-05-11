import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class PersonalLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const PersonalLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<PersonalLoanForm> createState() => _PersonalLoanFormState();
}

class _PersonalLoanFormState extends State<PersonalLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _loanAmountController = TextEditingController();
  final _loanPurposeController = TextEditingController();
  final _monthlyIncomeController = TextEditingController();
  final _employmentTypeController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _existingEmiController = TextEditingController();
  final _panController = TextEditingController();

  String _creditScore = 'good';

  @override
  void dispose() {
    _loanAmountController.dispose();
    _loanPurposeController.dispose();
    _monthlyIncomeController.dispose();
    _employmentTypeController.dispose();
    _companyNameController.dispose();
    _loanTenureController.dispose();
    _existingEmiController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'loan_amount': _loanAmountController.text.trim(),
      'loan_purpose': _loanPurposeController.text.trim(),
      'monthly_income': _monthlyIncomeController.text.trim(),
      'employment_type': _employmentTypeController.text.trim(),
      'company_name': _companyNameController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'credit_score': _creditScore,
      'existing_emi': _existingEmiController.text.trim(),
      'pan_number': _panController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'personal',
      formTitle: 'Personal Loan Application',
      formIcon: Icons.person,
      formColor: AppColors.personalLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 500000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanPurposeController,
          label: 'Loan Purpose',
          hint: 'e.g., Medical, Wedding, Home Renovation',
          prefixIcon: Icons.info_outline,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Loan purpose'),
        ),
        CustomTextField(
          controller: _monthlyIncomeController,
          label: 'Monthly Income (₹)',
          hint: 'e.g., 50000',
          prefixIcon: Icons.money,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _employmentTypeController,
          label: 'Employment Type',
          hint: 'e.g., Salaried, Self-Employed',
          prefixIcon: Icons.work,
          validator: (value) => Validators.validateRequired(value, 'Employment type'),
        ),
        CustomTextField(
          controller: _companyNameController,
          label: 'Company/Business Name',
          hint: 'Enter company or business name',
          prefixIcon: Icons.business,
          validator: (value) => Validators.validateRequired(value, 'Company name'),
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Months)',
          hint: 'e.g., 36',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Loan tenure'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Credit Score',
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
                  value: _creditScore,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'excellent',
                      child: Text('Excellent (750+)'),
                    ),
                    DropdownMenuItem(
                      value: 'good',
                      child: Text('Good (650-750)'),
                    ),
                    DropdownMenuItem(
                      value: 'fair',
                      child: Text('Fair (550-650)'),
                    ),
                    DropdownMenuItem(
                      value: 'poor',
                      child: Text('Poor (<550)'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _creditScore = value!);
                  },
                ),
              ),
            ),
          ],
        ),
        CustomTextField(
          controller: _existingEmiController,
          label: 'Existing EMI (₹)',
          hint: 'e.g., 10000 (Enter 0 if none)',
          prefixIcon: Icons.payment,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateNumber(value, 'Existing EMI'),
        ),
        CustomTextField(
          controller: _panController,
          label: 'PAN Number',
          hint: 'e.g., ABCDE1234F',
          prefixIcon: Icons.credit_card,
          validator: Validators.validatePAN,
        ),
      ],
    );
  }
}