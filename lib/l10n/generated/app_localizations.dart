import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'ATCHA'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get commonClose;

  /// No description provided for @commonContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get commonContinue;

  /// No description provided for @commonDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get commonDone;

  /// No description provided for @commonLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get commonLoading;

  /// No description provided for @commonSkipForNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik geç'**
  String get commonSkipForNow;

  /// No description provided for @commonSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçili'**
  String get commonSelected;

  /// No description provided for @navToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get navToday;

  /// No description provided for @navPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oyna'**
  String get navPlay;

  /// No description provided for @navUs.
  ///
  /// In tr, this message translates to:
  /// **'Biz'**
  String get navUs;

  /// No description provided for @you.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get you;

  /// No description provided for @partnerFallbackName.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin'**
  String get partnerFallbackName;

  /// No description provided for @coupleMarkLabel.
  ///
  /// In tr, this message translates to:
  /// **'Profil ve ayarlar'**
  String get coupleMarkLabel;

  /// No description provided for @answerHidden.
  ///
  /// In tr, this message translates to:
  /// **'Cevap gizli'**
  String get answerHidden;

  /// No description provided for @answerHiddenAnswered.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplandı, ikiniz de cevaplayınca açılacak'**
  String get answerHiddenAnswered;

  /// No description provided for @revealCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı'**
  String get revealCompleted;

  /// No description provided for @reactionHeart.
  ///
  /// In tr, this message translates to:
  /// **'Sevdim'**
  String get reactionHeart;

  /// No description provided for @reactionMeToo.
  ///
  /// In tr, this message translates to:
  /// **'Ben de'**
  String get reactionMeToo;

  /// No description provided for @reactionDidntKnow.
  ///
  /// In tr, this message translates to:
  /// **'Bilmiyordum'**
  String get reactionDidntKnow;

  /// No description provided for @reactionLetsTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuşalım'**
  String get reactionLetsTalk;

  /// No description provided for @reactionPartnerSaid.
  ///
  /// In tr, this message translates to:
  /// **'{name} “{reaction}” dedi.'**
  String reactionPartnerSaid(String name, String reaction);

  /// No description provided for @reactionBarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bir tepki bırak'**
  String get reactionBarLabel;

  /// No description provided for @statusSending.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor'**
  String get statusSending;

  /// No description provided for @statusSent.
  ///
  /// In tr, this message translates to:
  /// **'Gönderildi'**
  String get statusSent;

  /// No description provided for @statusWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı bekleniyor'**
  String get statusWaiting;

  /// No description provided for @statusFailed.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilemedi'**
  String get statusFailed;

  /// No description provided for @statusOffline.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışı, cevabın cihazında saklı'**
  String get statusOffline;

  /// No description provided for @offlineBanner.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimdışısın. Cevapların saklanıyor, bağlantı gelince gönderilecek.'**
  String get offlineBanner;

  /// No description provided for @stepProgress.
  ///
  /// In tr, this message translates to:
  /// **'Adım {current}/{total}'**
  String stepProgress(int current, int total);

  /// No description provided for @progressOf.
  ///
  /// In tr, this message translates to:
  /// **'{current}/{total}'**
  String progressOf(int current, int total);

  /// No description provided for @charactersRemaining.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Karakter sınırına ulaştın} other{{count} karakter kaldı}}'**
  String charactersRemaining(int count);

  /// No description provided for @badgeNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni'**
  String get badgeNew;

  /// No description provided for @countBadgeLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} yeni}}'**
  String countBadgeLabel(int count);

  /// No description provided for @scaleValueLabel.
  ///
  /// In tr, this message translates to:
  /// **'{value}/{max}'**
  String scaleValueLabel(int value, int max);

  /// No description provided for @typeToConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onaylamak için “{word}” yaz.'**
  String typeToConfirm(String word);

  /// No description provided for @sheetDragHandle.
  ///
  /// In tr, this message translates to:
  /// **'Kapatmak için aşağı kaydır'**
  String get sheetDragHandle;

  /// No description provided for @mediaTileMore.
  ///
  /// In tr, this message translates to:
  /// **'+{count}'**
  String mediaTileMore(int count);

  /// No description provided for @errorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir aksilik oldu'**
  String get errorTitle;

  /// No description provided for @emptyGenericTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz burada bir şey yok'**
  String get emptyGenericTitle;

  /// No description provided for @failureOffline.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı yok. İnternete bağlanınca tekrar dene.'**
  String get failureOffline;

  /// No description provided for @failureTimeout.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt gecikti. Birazdan tekrar dene.'**
  String get failureTimeout;

  /// No description provided for @failureNotAuthenticated.
  ///
  /// In tr, this message translates to:
  /// **'Oturumun sona ermiş. Lütfen yeniden giriş yap.'**
  String get failureNotAuthenticated;

  /// No description provided for @failureAuthInvalidCredentials.
  ///
  /// In tr, this message translates to:
  /// **'E-posta ya da şifre hatalı.'**
  String get failureAuthInvalidCredentials;

  /// No description provided for @failureAuth.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yapılamadı. Biraz sonra tekrar dene.'**
  String get failureAuth;

  /// No description provided for @failureInviteInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bu davet artık geçerli değil. Yeni bir kod isteyebilirsin.'**
  String get failureInviteInvalid;

  /// No description provided for @failureInviteExpired.
  ///
  /// In tr, this message translates to:
  /// **'Bu davetin süresi dolmuş. Yeni bir kod isteyebilirsin.'**
  String get failureInviteExpired;

  /// No description provided for @failureInviteOwn.
  ///
  /// In tr, this message translates to:
  /// **'Bu senin kendi davet kodun. Partnerinle paylaşabilirsin.'**
  String get failureInviteOwn;

  /// No description provided for @failureInviteUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod başka bir çifte ait.'**
  String get failureInviteUnavailable;

  /// No description provided for @failureAlreadyConnected.
  ///
  /// In tr, this message translates to:
  /// **'Zaten bir çiftin parçasısın.'**
  String get failureAlreadyConnected;

  /// No description provided for @failureAlreadyRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı, artık değiştirilemez.'**
  String get failureAlreadyRevealed;

  /// No description provided for @failurePremiumRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu içerik Premium ile açılıyor.'**
  String get failurePremiumRequired;

  /// No description provided for @failureFreeLimitReached.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük ücretsiz turlar bitti. Yarın yine buradayız.'**
  String get failureFreeLimitReached;

  /// No description provided for @failurePartnerRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bunun için partnerinin de katılması gerekiyor.'**
  String get failurePartnerRequired;

  /// No description provided for @failurePredictionRequired.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmeden önce bir tahmin bırak.'**
  String get failurePredictionRequired;

  /// No description provided for @failureToneNotEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Bu tür sorular için ikinizin de onayı gerekiyor.'**
  String get failureToneNotEnabled;

  /// No description provided for @failureTooManyPhotos.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf sınırına ulaştınız.'**
  String get failureTooManyPhotos;

  /// No description provided for @failureRateLimited.
  ///
  /// In tr, this message translates to:
  /// **'Biraz yavaşlayalım. Birkaç dakika sonra tekrar dene.'**
  String get failureRateLimited;

  /// No description provided for @failureNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın şey bulunamadı.'**
  String get failureNotFound;

  /// No description provided for @failureInvalidAnswer.
  ///
  /// In tr, this message translates to:
  /// **'Bu cevap kaydedilemedi. Lütfen kontrol et.'**
  String get failureInvalidAnswer;

  /// No description provided for @failureInvalidName.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir ad yaz.'**
  String get failureInvalidName;

  /// No description provided for @failureInvalidDate.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir tarih seç.'**
  String get failureInvalidDate;

  /// No description provided for @failureNoContent.
  ///
  /// In tr, this message translates to:
  /// **'Şu an gösterilecek yeni içerik yok.'**
  String get failureNoContent;

  /// No description provided for @failureInvalidRequest.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem şu an yapılamıyor.'**
  String get failureInvalidRequest;

  /// No description provided for @failureUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Beklenmedik bir şey oldu. Tekrar dene.'**
  String get failureUnknown;

  /// No description provided for @envMissingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yapılandırma eksik'**
  String get envMissingTitle;

  /// No description provided for @envMissingBody.
  ///
  /// In tr, this message translates to:
  /// **'SUPABASE_URL ve SUPABASE_ANON_KEY değerleri --dart-define ile verilmeli.'**
  String get envMissingBody;

  /// No description provided for @welcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Her gün biraz daha yakın.'**
  String get welcomeTitle;

  /// No description provided for @welcomeStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get welcomeStart;

  /// No description provided for @welcomeHaveCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodum var'**
  String get welcomeHaveCode;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @placeholderBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu sayfa hazırlanıyor.'**
  String get placeholderBody;

  /// A line quoted back from the past, with typographic quotes.
  ///
  /// In tr, this message translates to:
  /// **'“{text}”'**
  String quoted(String text);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
