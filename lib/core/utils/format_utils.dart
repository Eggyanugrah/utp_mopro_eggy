import 'package:intl/intl.dart';

String formatRupiah(num amount) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(amount);
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) return '${mins}m';
  if (mins == 0) return '${hours}j';
  return '${hours}j ${mins}m';
}

String generateTicketCode(String movieId) {
  final now = DateTime.now();
  final dateStr = DateFormat('yyMMdd').format(now);
  final raw = movieId.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  final short = raw.length >= 4 ? raw.substring(0, 4) : raw;
  return 'CBX-$dateStr-$short';
}

String formatDate(String? isoDate) {
  if (isoDate == null) return '';
  try {
    final dt = DateTime.parse(isoDate);
    return DateFormat('d MMM yyyy', 'id_ID').format(dt);
  } catch (_) {
    return isoDate;
  }
}

String formatDateShort(String? isoDate) {
  if (isoDate == null) return '';
  try {
    final dt = DateTime.parse(isoDate);
    return DateFormat('dd/MM/yy').format(dt);
  } catch (_) {
    return isoDate;
  }
}
