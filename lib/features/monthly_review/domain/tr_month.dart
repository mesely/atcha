/// Turkish month names with the forms the monthly review needs, written out
/// so no suffix is ever attached to a name by code (vowel harmony).
class TrMonth {
  const TrMonth(this.name, this.to, this.of);

  /// `Ekim`.
  final String name;

  /// The dative: `Ekim’e` ("to October").
  final String to;

  /// The genitive: `Ekim’in`.
  final String of;

  static const List<TrMonth> all = [
    TrMonth('Ocak', 'Ocak’a', 'Ocak’ın'),
    TrMonth('Şubat', 'Şubat’a', 'Şubat’ın'),
    TrMonth('Mart', 'Mart’a', 'Mart’ın'),
    TrMonth('Nisan', 'Nisan’a', 'Nisan’ın'),
    TrMonth('Mayıs', 'Mayıs’a', 'Mayıs’ın'),
    TrMonth('Haziran', 'Haziran’a', 'Haziran’ın'),
    TrMonth('Temmuz', 'Temmuz’a', 'Temmuz’un'),
    TrMonth('Ağustos', 'Ağustos’a', 'Ağustos’un'),
    TrMonth('Eylül', 'Eylül’e', 'Eylül’ün'),
    TrMonth('Ekim', 'Ekim’e', 'Ekim’in'),
    TrMonth('Kasım', 'Kasım’a', 'Kasım’ın'),
    TrMonth('Aralık', 'Aralık’a', 'Aralık’ın'),
  ];

  /// The month for a 1-based [month] number.
  static TrMonth of1(int month) => all[(month - 1) % 12];

  /// `2 Kasım’a`: a day and the month in the dative ("until 2 November").
  static String dayTo(DateTime d) => '${d.day} ${of1(d.month).to}';

  /// `2 Kasım`.
  static String day(DateTime d) => '${d.day} ${of1(d.month).name}';
}
