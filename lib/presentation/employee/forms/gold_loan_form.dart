import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class GoldLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const GoldLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<GoldLoanForm> createState() => _GoldLoanFormState();
}

class _GoldLoanFormState extends State<GoldLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _goldWeightController = TextEditingController();
  final _goldPurityController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _loanPurposeController = TextEditingController();
  final _goldItemsController = TextEditingController();
  final _monthlyIncomeController = TextEditingController();

  @override
  void dispose() {
    _goldWeightController.dispose();
    _goldPurityController.dispose();
    _loanAmountController.dispose();
    _loanTenureController.dispose();
    _loanPurposeController.dispose();
    _goldItemsController.dispose();
    _monthlyIncomeController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'gold_weight': _goldWeightController.text.trim(),
      'gold_purity': _goldPurityController.text.trim(),
      'gold_items': _goldItemsController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'loan_purpose': _loanPurposeController.text.trim(),
      'monthly_income': _monthlyIncomeController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'gold',
      formTitle: 'Gold Loan Application',
      formIcon: Icons.diamond,
      formColor: AppColors.goldLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _goldWeightController,
          label: 'Total Gold Weight (Grams)',
          hint: 'e.g., 100',
          prefixIcon: Icons.scale,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Gold weight'),
        ),
        CustomTextField(
          controller: _goldPurityController,
          label: 'Gold Purity (Karat)',
          hint: 'e.g., 22, 24',
          prefixIcon: Icons.verified,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Gold purity'),
        ),
        CustomTextField(
          controller: _goldItemsController,
          label: 'Gold Items',
          hint: 'e.g., Jewelry, Coins, Bars',
          prefixIcon: Icons.inventory,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Gold items'),
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 300000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Months)',
          hint: 'e.g., 12',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) => Validators.validateRequired(value, 'Loan tenure'),
        ),
        CustomTextField(
          controller: _loanPurposeController,
          label: 'Loan Purpose',
          hint: 'e.g., Emergency, Business, Education',
          prefixIcon: Icons.info_outline,
          maxLines: 2,
          validator: (value) => Validators.validateRequired(value, 'Loan purpose'),
        ),
        CustomTextField(
          controller: _monthlyIncomeController,
          label: 'Monthly Income (₹)',
          hint: 'e.g., 30000',
          prefixIcon: Icons.money,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
      ],
    );
  }
}