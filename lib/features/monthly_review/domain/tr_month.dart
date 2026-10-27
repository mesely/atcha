/// Turkish month names with the forms the monthly review needs, written out
/// so no suffix is ever attached to a name by code (vowel harmony).
class TrMonth {
  const TrMonth(this.name, this.to, this.of, this.acc);

  /// `Ekim`.
  final String name;

  /// The dative: `Ekim’e` ("to October").
  final String to;

  /// The genitive: `Ekim’in`.
  final String of;

  /// The accusative: `Ekim’i` ("October" as an object).
  final String acc;

  static const List<TrMonth> all = [
    TrMonth('Ocak', 'Ocak’a', 'Ocak’ın', 'Ocak’ı'),
    TrMonth('Şubat', 'Şubat’a', 'Şubat’ın', 'Şubat’ı'),
    TrMonth('Mart', 'Mart’a', 'Mart’ın', 'Mart’ı'),
    TrMonth('Nisan', 'Nisan’a', 'Nisan’ın', 'Nisan’ı'),
    TrMonth('Mayıs', 'Mayıs’a', 'Mayıs’ın', 'Mayıs’ı'),
    TrMonth('Haziran', 'Haziran’a', 'Haziran’ın', 'Haziran’ı'),
    TrMonth('Temmuz', 'Temmuz’a', 'Temmuz’un', 'Temmuz’u'),
    TrMonth('Ağustos', 'Ağustos’a', 'Ağustos’un', 'Ağustos’u'),
    TrMonth('Eylül', 'Eylül’e', 'Eylül’ün', 'Eylül’ü'),
    TrMonth('Ekim', 'Ekim’e', 'Ekim’in', 'Ekim’i'),
    TrMonth('Kasım', 'Kasım’a', 'Kasım’ın', 'Kasım’ı'),
    TrMonth('Aralık', 'Aralık’a', 'Aralık’ın', 'Aralık’ı'),
  ];

  /// The month for a 1-based [month] number.
  static TrMonth of1(int month) => all[(month - 1) % 12];

  /// `2 Kasım’a`: a day and the month in the dative ("until 2 November").
  static String dayTo(DateTime d) => '${d.day} ${of1(d.month).to}';

  /// `2 Kasım`.
  static String day(DateTime d) => '${d.day} ${of1(d.month).name}';
}
