import 'package:intl/intl.dart';

String formatRupiah(num value) {
  final decimalDigits = value % 1 == 0 ? 0 : 2;
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: decimalDigits,
  ).format(value);
}
