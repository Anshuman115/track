import 'package:intl/intl.dart';

final NumberFormat _rupeeFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String formatInr(num value) => _rupeeFormat.format(value);

String formatInrWithoutSymbol(num value) =>
    _rupeeFormat.format(value).replaceFirst('₹', '');
