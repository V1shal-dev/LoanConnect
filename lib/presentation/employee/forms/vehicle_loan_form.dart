import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/base_loan_form.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/contact_model.dart';

class VehicleLoanForm extends StatefulWidget {
  final ContactModel contact;
  final String employeeId;
  final String employeeName;

  const VehicleLoanForm({
    super.key,
    required this.contact,
    required this.employeeId,
    required this.employeeName,
  });

  @override
  State<VehicleLoanForm> createState() => _VehicleLoanFormState();
}

class _VehicleLoanFormState extends State<VehicleLoanForm> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleTypeController = TextEditingController();
  final _vehicleMakeController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehiclePriceController = TextEditingController();
  final _loanAmountController = TextEditingController();
  final _loanTenureController = TextEditingController();
  final _monthlyIncomeController = TextEditingController();
  final _employmentTypeController = TextEditingController();

  String _vehicleCondition = 'new';

  @override
  void dispose() {
    _vehicleTypeController.dispose();
    _vehicleMakeController.dispose();
    _vehicleModelController.dispose();
    _vehiclePriceController.dispose();
    _loanAmountController.dispose();
    _loanTenureController.dispose();
    _monthlyIncomeController.dispose();
    _employmentTypeController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getFormData() {
    return {
      'vehicle_type': _vehicleTypeController.text.trim(),
      'vehicle_make': _vehicleMakeController.text.trim(),
      'vehicle_model': _vehicleModelController.text.trim(),
      'vehicle_condition': _vehicleCondition,
      'vehicle_price': _vehiclePriceController.text.trim(),
      'loan_amount': _loanAmountController.text.trim(),
      'loan_tenure': _loanTenureController.text.trim(),
      'monthly_income': _monthlyIncomeController.text.trim(),
      'employment_type': _employmentTypeController.text.trim(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoanForm(
      contact: widget.contact,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      loanType: 'vehicle',
      formTitle: 'Vehicle Loan Application',
      formIcon: Icons.directions_car,
      formColor: AppColors.vehicleLoan,
      formKey: _formKey,
      getFormData: _getFormData,
      formFields: [
        CustomTextField(
          controller: _vehicleTypeController,
          label: 'Vehicle Type',
          hint: 'e.g., Car, Bike, Commercial Vehicle',
          prefixIcon: Icons.directions_car,
          validator: (value) =>
              Validators.validateRequired(value, 'Vehicle type'),
        ),
        CustomTextField(
          controller: _vehicleMakeController,
          label: 'Vehicle Make',
          hint: 'e.g., Maruti, Honda, Tata',
          prefixIcon: Icons.business,
          validator: (value) =>
              Validators.validateRequired(value, 'Vehicle make'),
        ),
        CustomTextField(
          controller: _vehicleModelController,
          label: 'Vehicle Model',
          hint: 'e.g., Swift, City, Nexon',
          prefixIcon: Icons.car_rental,
          validator: (value) =>
              Validators.validateRequired(value, 'Vehicle model'),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vehicle Condition',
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
                  value: _vehicleCondition,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: 'new',
                      child: Text('New Vehicle'),
                    ),
                    DropdownMenuItem(
                      value: 'used',
                      child: Text('Used Vehicle'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _vehicleCondition = value!);
                  },
                ),
              ),
            ),
          ],
        ),
        CustomTextField(
          controller: _vehiclePriceController,
          label: 'Vehicle Price (₹)',
          hint: 'e.g., 800000',
          prefixIcon: Icons.currency_rupee,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanAmountController,
          label: 'Loan Amount Required (₹)',
          hint: 'e.g., 600000',
          prefixIcon: Icons.account_balance,
          keyboardType: TextInputType.number,
          validator: Validators.validateAmount,
        ),
        CustomTextField(
          controller: _loanTenureController,
          label: 'Loan Tenure (Years)',
          hint: 'e.g., 5',
          prefixIcon: Icons.schedule,
          keyboardType: TextInputType.number,
          validator: (value) =>
              Validators.validateRequired(value, 'Loan tenure'),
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
          validator: (value) =>
              Validators.validateRequired(value, 'Employment type'),
        ),
      ],
    );
  }
}
