import 'package:intl/intl.dart';

class AppConstants {
  static const String appName = 'Maziwa Ledger';
  static const String currency = 'KES';

  // Default settings
  static const double defaultMilkPrice = 70.0;
  static const double defaultCreditLimit = 1000.0;
  static const double defaultLowBalanceThreshold = 500.0;
  static const double defaultCreditWarningThreshold = 200.0;

  // Transaction types
  static const String transactionTypeConsumption = 'consumption';
  static const String transactionTypePayment = 'payment';

  // Payment methods
  static const String paymentMethodCash = 'cash';
  static const String paymentMethodMpesa = 'mpesa';
  static const String paymentMethodNone = 'none';
}

class Formatters {
  static final currencyFormatter = NumberFormat.currency(symbol: '${AppConstants.currency} ', decimalDigits: 0);
  static final dateFormatter = DateFormat('dd/MM/yyyy');
  static final dateTimeFormatter = DateFormat('dd/MM/yyyy HH:mm');
}