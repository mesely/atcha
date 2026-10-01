// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'ATCHA';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonLoading => 'Yükleniyor';

  @override
  String get commonSkipForNow => 'Şimdilik geç';

  @override
  String get commonSelected => 'Seçili';

  @override
  String get navToday => 'Bugün';

  @override
  String get navPlay => 'Oyna';

  @override
  String get navUs => 'Biz';

  @override
  String get you => 'Sen';

  @override
  String get partnerFallbackName => 'Partnerin';

  @override
  String get coupleMarkLabel => 'Profil ve ayarlar';

  @override
  String get answerHidden => 'Cevap gizli';

  @override
  String get answerHiddenAnswered =>
      'Cevaplandı, ikiniz de cevaplayınca açılacak';

  @override
  String get revealCompleted => 'Cevaplar açıldı';

  @override
  String get reactionHeart => 'Sevdim';

  @override
  String get reactionMeToo => 'Ben de';

  @override
  String get reactionDidntKnow => 'Bilmiyordum';

  @override
  String get reactionLetsTalk => 'Konuşalım';

  @override
  String reactionPartnerSaid(String name, String reaction) {
    return '$name “$reaction” dedi.';
  }

  @override
  String get reactionBarLabel => 'Bir tepki bırak';

  @override
  String get statusSending => 'Gönderiliyor';

  @override
  String get statusSent => 'Gönderildi';

  @override
  String get statusWaiting => 'Bağlantı bekleniyor';

  @override
  String get statusFailed => 'Gönderilemedi';

  @override
  String get statusOffline => 'Çevrimdışı, cevabın cihazında saklı';

  @override
  String get offlineBanner =>
      'Çevrimdışısın. Cevapların saklanıyor, bağlantı gelince gönderilecek.';

  @override
  String stepProgress(int current, int total) {
    return 'Adım $current/$total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current/$total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count karakter kaldı',
      zero: 'Karakter sınırına ulaştın',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Yeni';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value/$max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Onaylamak için “$word” yaz.';
  }

  @override
  String get sheetDragHandle => 'Kapatmak için aşağı kaydır';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Bir aksilik oldu';

  @override
  String get emptyGenericTitle => 'Henüz burada bir şey yok';

  @override
  String get failureOffline =>
      'Bağlantı yok. İnternete bağlanınca tekrar dene.';

  @override
  String get failureTimeout => 'Yanıt gecikti. Birazdan tekrar dene.';

  @override
  String get failureNotAuthenticated =>
      'Oturumun sona ermiş. Lütfen yeniden giriş yap.';

  @override
  String get failureAuthInvalidCredentials => 'E-posta ya da şifre hatalı.';

  @override
  String get failureAuth => 'Giriş yapılamadı. Biraz sonra tekrar dene.';

  @override
  String get failureInviteInvalid =>
      'Bu davet artık geçerli değil. Yeni bir kod isteyebilirsin.';

  @override
  String get failureInviteExpired =>
      'Bu davetin süresi dolmuş. Yeni bir kod isteyebilirsin.';

  @override
  String get failureInviteOwn =>
      'Bu senin kendi davet kodun. Partnerinle paylaşabilirsin.';

  @override
  String get failureInviteUnavailable => 'Bu kod başka bir çifte ait.';

  @override
  String get failureAlreadyConnected => 'Zaten bir çiftin parçasısın.';

  @override
  String get failureAlreadyRevealed => 'Cevaplar açıldı, artık değiştirilemez.';

  @override
  String get failurePremiumRequired => 'Bu içerik Premium ile açılıyor.';

  @override
  String get failureFreeLimitReached =>
      'Bugünlük ücretsiz turlar bitti. Yarın yine buradayız.';

  @override
  String get failurePartnerRequired =>
      'Bunun için partnerinin de katılması gerekiyor.';

  @override
  String get failurePredictionRequired =>
      'Devam etmeden önce bir tahmin bırak.';

  @override
  String get failureToneNotEnabled =>
      'Bu tür sorular için ikinizin de onayı gerekiyor.';

  @override
  String get failureTooManyPhotos => 'Fotoğraf sınırına ulaştınız.';

  @override
  String get failureRateLimited =>
      'Biraz yavaşlayalım. Birkaç dakika sonra tekrar dene.';

  @override
  String get failureNotFound => 'Aradığın şey bulunamadı.';

  @override
  String get failureInvalidAnswer =>
      'Bu cevap kaydedilemedi. Lütfen kontrol et.';

  @override
  String get failureInvalidName => 'Lütfen geçerli bir ad yaz.';

  @override
  String get failureInvalidDate => 'Lütfen geçerli bir tarih seç.';

  @override
  String get failureNoContent => 'Şu an gösterilecek yeni içerik yok.';

  @override
  String get failureInvalidRequest => 'Bu işlem şu an yapılamıyor.';

  @override
  String get failureUnknown => 'Beklenmedik bir şey oldu. Tekrar dene.';

  @override
  String get envMissingTitle => 'Yapılandırma eksik';

  @override
  String get envMissingBody =>
      'SUPABASE_URL ve SUPABASE_ANON_KEY değerleri --dart-define ile verilmeli.';

  @override
  String get welcomeTitle => 'Her gün biraz daha yakın.';

  @override
  String get welcomeStart => 'Başla';

  @override
  String get welcomeHaveCode => 'Davet kodum var';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get placeholderBody => 'Bu sayfa hazırlanıyor.';

  @override
  String quoted(String text) {
    return '“$text”';
  }
}
