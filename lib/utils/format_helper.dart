class FormatHelper {
  static String rupiah(dynamic nominal) {
    if (nominal == null) return '0';
    final number = double.tryParse(nominal.toString()) ?? 0;
    final intNumber = number.toInt();
    return intNumber.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  static String rupiahFull(dynamic nominal) {
    return 'Rp ${rupiah(nominal)}';
  }

  // Fungsi untuk memformat Tanggal dan Waktu (Contoh: 03 Jun 2026, 14:30)
  static String tanggalWaktu(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '-';
    try {
      DateTime date = DateTime.parse(dateString).toLocal();
      List<String> months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];

      String day = date.day.toString().padLeft(2, '0');
      String month = months[date.month - 1];
      String year = date.year.toString();
      String hour = date.hour.toString().padLeft(2, '0');
      String minute = date.minute.toString().padLeft(2, '0');

      return '$day $month $year, $hour:$minute';
    } catch (e) {
      return dateString; // Jika gagal parsing, kembalikan string aslinya
    }
  }
}
