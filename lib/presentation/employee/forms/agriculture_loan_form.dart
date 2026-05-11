import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class AgricultureLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const AgricultureLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<AgricultureLoanForm> createState() => _AgricultureLoanFormState();
}

class _AgricultureLoanFormState extends State<AgricultureLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _farmSizeController = TextEditingController();
  final _farmLocationController = TextEditingController();
  final _cropTypeController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _loanPurposeController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _annualIncomeController = TextEditingController();
  final _landOwnershipController = TextEditingController();

  @override
  void dispose() {
    _farmSizeController.dispose();
    _farmLocationController.dispose();
    _cropTypeController.dispose();
    _loanAmountController.dispose();
    _loanPurposeController.dispose();
    _loanTenureController.dispose();
    _annualIncomeController.dispose();
    _landOwnershipController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'farm_size': _farmSizeController.text.trim(),
      'farm_location': _farmLocationController.text.trim(),
      'crop_type': _cropTypeController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'loan_purpose': _loanPurposeController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'annual_income': _annualIncomeController.text.trim(),
      'land_ownership': _landOwnershipController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'agriculture',
      formTitle: 'Agriculture Loan Application',
      formIcon: Icons.agriculture,
      formColor: AppColors.agricultureLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _farmSizeController,
          label: 'Farm Size (Acres)',
          hint: 'e.g., 5',
          prefixIcon: Icons.landscape,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Farm size'),
        ),
        CustomTextField(
          controller: _farmLocationController,
          label: 'Farm Location',
          hint: 'Village, Taluka, District',
          prefixIcon: Icons.location_on,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Farm location'),
        ),
        CustomTextField(
          controller: _cropTypeController,
          label: 'Crop Type',
          hint: 'e.g., Rice, Wheat, Cotton',
          prefixIcon: Icons.grass,
          validator: (value) => Validators.validateRequired(value, 'Crop type'),
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 200000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanPurposeController,
          label: 'Loan Purpose',
          hint: 'e.g., Seeds, Equipment, Irrigation',
          prefixIcon: Icons.info_outline,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Loan purpose'),
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Years)',
          hint: 'e.g., 3',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Loan tenure'),
        ),
        CustomTextField(
          controller: _annualIncomeController,
          label: 'Annual Income from Farming (₹)',
          hint: 'e.g., 300000',
          prefixIcon: Icons.money,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _landOwnershipController,
          label: 'Land Ownership',
          hint: 'e.g., Owned, Leased',
          prefixIcon: Icons.home_work,
          validator: (value) => Validators.validateRequired(value, 'Land ownership'),
        ),
      ],
    );
  }
}