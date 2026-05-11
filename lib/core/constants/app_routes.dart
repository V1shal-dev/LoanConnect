class AppRoutes {
  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  // Admin Routes
  static const String adminDashboard = '/admin/dashboard';
  static const String employeeManagement = '/admin/employees';
  static const String contactUpload = '/admin/contact-upload';
  static const String allContacts = '/admin/all-contacts';
  static const String contactDetail = '/admin/contact-detail';
  static const String liveTracking = '/admin/live-tracking';
  static const String analytics = '/admin/analytics';
  static const String employeeAnalytics = '/admin/employee-analytics';

  // Employee Routes
  static const String employeeDashboard = '/employee/dashboard';
  static const String myContacts = '/employee/my-contacts';
  static const String customerDetail = '/employee/customer-detail';
  static const String callScreen = '/employee/call';
  static const String loanTypeSelection = '/employee/loan-type-selection';

  // Loan Form Routes
  static const String homeLoanForm = '/employee/forms/home-loan';
  static const String personalLoanForm = '/employee/forms/personal-loan';
  static const String businessLoanForm = '/employee/forms/business-loan';
  static const String educationLoanForm = '/employee/forms/education-loan';
  static const String vehicleLoanForm = '/employee/forms/vehicle-loan';
  static const String goldLoanForm = '/employee/forms/gold-loan';
  static const String agricultureLoanForm = '/employee/forms/agriculture-loan';

  // Common Routes
  static const String profile = '/profile';
  static const String settings = '/settings';
}