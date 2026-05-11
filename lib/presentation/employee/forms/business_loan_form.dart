import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class BusinessLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const BusinessLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<BusinessLoanForm> createState() => _BusinessLoanFormState();
}

class _BusinessLoanFormState extends State<BusinessLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _businessVintageController = TextEditingController();
  final _annualTurnoverController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _loanPurposeController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _gstNumberController = TextEditingController();
  final _panController = TextEditingController();
  final _collateralController = TextEditingController();

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessTypeController.dispose();
    _businessVintageController.dispose();
    _annualTurnoverController.dispose();
    _loanAmountController.dispose();
    _loanPurposeController.dispose();
    _loanTenureController.dispose();
    _gstNumberController.dispose();
    _panController.dispose();
    _collateralController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'business_name': _businessNameController.text.trim(),
      'business_type': _businessTypeController.text.trim(),
      'business_vintage': _businessVintageController.text.trim(),
      'annual_turnover': _annualTurnoverController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'loan_purpose': _loanPurposeController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'gst_number': _gstNumberController.text.trim(),
      'pan_number': _panController.text.trim(),
      'collateral': _collateralController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'business',
      formTitle: 'Business Loan Application',
      formIcon: Icons.business,
      formColor: AppColors.businessLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _businessNameController,
          label: 'Business Name',
          hint: 'Enter business name',
          prefixIcon: Icons.business_center,
          validator: (value) => Validators.validateRequired(value, 'Business name'),
        ),
        CustomTextField(
          controller: _businessTypeController,
          label: 'Business Type',
          hint: 'e.g., Manufacturing, Trading, Services',
          prefixIcon: Icons.category,
          validator: (value) => Validators.validateRequired(value, 'Business type'),
        ),
        CustomTextField(
          controller: _businessVintageController,
          label: 'Business Vintage (Years)',
          hint: 'e.g., 3',
          prefixIcon: Icons.timer,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Business vintage'),
        ),
        CustomTextField(
          controller: _annualTurnoverController,
          label: 'Annual Turnover (₹)',
          hint: 'e.g., 10000000',
          prefixIcon: Icons.bar_chart,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 2000000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanPurposeController,
          label: 'Loan Purpose',
          hint: 'e.g., Expansion, Working Capital',
          prefixIcon: Icons.info_outline,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Loan purpose'),
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Years)',
          hint: 'e.g., 5',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Loan tenure'),
        ),
        CustomTextField(
          controller: _gstNumberController,
          label: 'GST Number',
          hint: 'e.g., 22AAAAA0000A1Z5',
          prefixIcon: Icons.receipt,
          validator: (value) => Validators.validateRequired(value, 'GST number'),
        ),
        CustomTextField(
          controller: _panController,
          label: 'PAN Number',
          hint: 'e.g., ABCDE1234F',
          prefixIcon: Icons.credit_card,
          validator: Validators.validatePAN,
        ),
        CustomTextField(
          controller: _collateralController,
          label: 'Collateral Details (Optional)',
          hint: 'Property, machinery, etc.',
          prefixIcon: Icons.home_work,
          maxLines: 2,
        ),
      ],
    );
  }
}