import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('uk'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'Atcha HS'**
  String get appName;

  /// No description provided for @usCoupleNames.
  ///
  /// In tr, this message translates to:
  /// **'{me} & {partner}'**
  String usCoupleNames(String me, String partner);

  /// No description provided for @usDaysTogetherLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Hikâyenizin ilk günü} other{gündür birlikte}}'**
  String usDaysTogetherLabel(int count);

  /// No description provided for @usDaysTogetherSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Hikâyenizin ilk günü} other{{count} gündür birlikte}}'**
  String usDaysTogetherSemantics(int count);

  /// No description provided for @usHorizonDay.
  ///
  /// In tr, this message translates to:
  /// **'{number}. gününüze {distance}'**
  String usHorizonDay(int number, String distance);

  /// No description provided for @usHorizonYear.
  ///
  /// In tr, this message translates to:
  /// **'{number}. yılınıza {distance}'**
  String usHorizonYear(int number, String distance);

  /// No description provided for @usHorizonDayTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'{number}. gününüz yarın'**
  String usHorizonDayTomorrow(int number);

  /// No description provided for @usHorizonYearTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'{number}. yılınız yarın'**
  String usHorizonYearTomorrow(int number);

  /// No description provided for @usDistanceDays.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} gün}}'**
  String usDistanceDays(int count);

  /// No description provided for @usDistanceWeeks.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} hafta}}'**
  String usDistanceWeeks(int count);

  /// No description provided for @usDistanceMonths.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} ay}}'**
  String usDistanceMonths(int count);

  /// No description provided for @usSoloTitle.
  ///
  /// In tr, this message translates to:
  /// **'Burası ikinizin.'**
  String get usSoloTitle;

  /// No description provided for @usSoloMessage.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katıldığında hikâyeniz burada birikecek.'**
  String get usSoloMessage;

  /// No description provided for @usSoloAction.
  ///
  /// In tr, this message translates to:
  /// **'Partnerini davet et'**
  String get usSoloAction;

  /// No description provided for @timelineDailyQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu'**
  String get timelineDailyQuestion;

  /// No description provided for @timelineToneLight.
  ///
  /// In tr, this message translates to:
  /// **'Hafif'**
  String get timelineToneLight;

  /// No description provided for @timelineToneDeep.
  ///
  /// In tr, this message translates to:
  /// **'Derin'**
  String get timelineToneDeep;

  /// No description provided for @timelineToneFlirty.
  ///
  /// In tr, this message translates to:
  /// **'Flörtöz'**
  String get timelineToneFlirty;

  /// No description provided for @timelineGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get timelineGame;

  /// No description provided for @timelineMemoryTrip.
  ///
  /// In tr, this message translates to:
  /// **'Seyahat'**
  String get timelineMemoryTrip;

  /// No description provided for @timelineMemoryDate.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma'**
  String get timelineMemoryDate;

  /// No description provided for @timelineMemoryHome.
  ///
  /// In tr, this message translates to:
  /// **'Ev'**
  String get timelineMemoryHome;

  /// No description provided for @timelineMemoryMilestone.
  ///
  /// In tr, this message translates to:
  /// **'Dönüm noktası'**
  String get timelineMemoryMilestone;

  /// No description provided for @timelineMemoryByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} ekledi'**
  String timelineMemoryByPartner(String name);

  /// No description provided for @insightAnsweredTogether.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} soruyu birlikte cevapladınız.}}'**
  String insightAnsweredTogether(int count);

  /// No description provided for @insightTopPack.
  ///
  /// In tr, this message translates to:
  /// **'En çok {pack} hakkında konuştunuz.'**
  String insightTopPack(String pack);

  /// No description provided for @insightSameChoice.
  ///
  /// In tr, this message translates to:
  /// **'Seçmeli sorularda {same}/{total} aynı şeyi seçtiniz.'**
  String insightSameChoice(int same, int total);

  /// No description provided for @insightMemoriesAdded.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} anı eklediniz.}}'**
  String insightMemoriesAdded(int count);

  /// No description provided for @insightGamesCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} oyun tamamladınız.}}'**
  String insightGamesCompleted(int count);

  /// No description provided for @milestoneOrdinal.
  ///
  /// In tr, this message translates to:
  /// **'{number}.'**
  String milestoneOrdinal(int number);

  /// No description provided for @milestoneStoryStartLabel.
  ///
  /// In tr, this message translates to:
  /// **'gün · Hikâyeniz başladı'**
  String get milestoneStoryStartLabel;

  /// No description provided for @milestoneConnectedLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{gün · Atcha\'da buluştunuz}}'**
  String milestoneConnectedLabel(int count);

  /// No description provided for @milestoneConnectedYearLabel.
  ///
  /// In tr, this message translates to:
  /// **'Atcha\'da buluştunuz'**
  String get milestoneConnectedYearLabel;

  /// No description provided for @milestoneDayLabel.
  ///
  /// In tr, this message translates to:
  /// **'gününüz'**
  String get milestoneDayLabel;

  /// No description provided for @milestoneYearLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{yılınız}}'**
  String milestoneYearLabel(int count);

  /// No description provided for @milestoneAnswersLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{soruyu birlikte cevapladınız}}'**
  String milestoneAnswersLabel(int count);

  /// No description provided for @milestoneFirstAnswerNumeral.
  ///
  /// In tr, this message translates to:
  /// **'İlk'**
  String get milestoneFirstAnswerNumeral;

  /// No description provided for @milestoneFirstAnswerLabel.
  ///
  /// In tr, this message translates to:
  /// **'cevabınız'**
  String get milestoneFirstAnswerLabel;

  /// No description provided for @milestoneOnThisDayNumeral.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} yıl}}'**
  String milestoneOnThisDayNumeral(int count);

  /// No description provided for @milestoneOnThisDayLabel.
  ///
  /// In tr, this message translates to:
  /// **'önce bugün'**
  String get milestoneOnThisDayLabel;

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

  /// No description provided for @reactionMeToo.
  ///
  /// In tr, this message translates to:
  /// **'Ben de'**
  String get reactionMeToo;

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
  /// **'Zaten bir partnerle bağlısın.'**
  String get failureAlreadyConnected;

  /// No description provided for @failureAlreadyRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı, artık değiştirilemez.'**
  String get failureAlreadyRevealed;

  /// No description provided for @failurePremiumRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu, Atcha+ ile açılıyor.'**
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

  /// No description provided for @failureToneNotEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Flörtöz içerikler şu an kapalı. Ayarlar\'dan açabilirsin.'**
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

  /// No description provided for @authEmailTitle.
  ///
  /// In tr, this message translates to:
  /// **'E-posta ile <i>başlayalım</i>'**
  String get authEmailTitle;

  /// No description provided for @authEmailBody.
  ///
  /// In tr, this message translates to:
  /// **'Size 6 haneli bir giriş kodu göndereceğiz. Şifre yok, hatırlamanız gereken bir şey yok.'**
  String get authEmailBody;

  /// No description provided for @authEmailLabel.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresiniz'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In tr, this message translates to:
  /// **'ad@ornek.com'**
  String get authEmailHint;

  /// No description provided for @authEmailInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bu adres eksik görünüyor. Bir kez daha bakar mısınız?'**
  String get authEmailInvalid;

  /// No description provided for @authSendCode.
  ///
  /// In tr, this message translates to:
  /// **'Kodu gönder'**
  String get authSendCode;

  /// No description provided for @authOrDivider.
  ///
  /// In tr, this message translates to:
  /// **'ya da'**
  String get authOrDivider;

  /// No description provided for @authContinueApple.
  ///
  /// In tr, this message translates to:
  /// **'Apple ile devam et'**
  String get authContinueApple;

  /// No description provided for @authContinueGoogle.
  ///
  /// In tr, this message translates to:
  /// **'Google ile devam et'**
  String get authContinueGoogle;

  /// No description provided for @authPrivacyNote.
  ///
  /// In tr, this message translates to:
  /// **'Adresinizi yalnızca giriş için kullanırız. Cevaplarınız ikinizin arasında kalır.'**
  String get authPrivacyNote;

  /// No description provided for @authRateLimited.
  ///
  /// In tr, this message translates to:
  /// **'Kısa sürede birkaç kez kod istendi. Bir dakika sonra yeniden deneyebilirsiniz.'**
  String get authRateLimited;

  /// No description provided for @authProviderFailed.
  ///
  /// In tr, this message translates to:
  /// **'Giriş tamamlanamadı. Tekrar deneyebilir ya da e-postanızla devam edebilirsiniz.'**
  String get authProviderFailed;

  /// No description provided for @authCodeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kodunuz <i>yolda</i>'**
  String get authCodeTitle;

  /// No description provided for @authCodeSentTo.
  ///
  /// In tr, this message translates to:
  /// **'6 haneli kodu bu adrese gönderdik:'**
  String get authCodeSentTo;

  /// No description provided for @authCodeFieldLabel.
  ///
  /// In tr, this message translates to:
  /// **'6 haneli giriş kodu'**
  String get authCodeFieldLabel;

  /// No description provided for @authCodeWrong.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod tutmadı ya da süresi doldu. Yeni bir kod isteyebilirsiniz.'**
  String get authCodeWrong;

  /// No description provided for @authVerify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get authVerify;

  /// No description provided for @authResend.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod gönder'**
  String get authResend;

  /// No description provided for @authResendIn.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod {seconds} sn sonra'**
  String authResendIn(int seconds);

  /// No description provided for @authCodeResent.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kodu gönderdik.'**
  String get authCodeResent;

  /// No description provided for @authChangeEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-postayı değiştir'**
  String get authChangeEmail;

  /// No description provided for @authCodeSpamHint.
  ///
  /// In tr, this message translates to:
  /// **'Gelmediyse gereksiz klasörüne de bakabilirsiniz.'**
  String get authCodeSpamHint;

  /// No description provided for @onboardingBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get onboardingBack;

  /// No description provided for @onboardingNameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Size nasıl <i>seslenelim</i>?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameBody.
  ///
  /// In tr, this message translates to:
  /// **'Adınız yeterli. Eşiniz sizi bu adla görecek.'**
  String get onboardingNameBody;

  /// No description provided for @onboardingNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Adınız'**
  String get onboardingNameHint;

  /// No description provided for @onboardingUsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne zamandır <i>birliktesiniz</i>?'**
  String get onboardingUsTitle;

  /// No description provided for @onboardingUsBody.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz başlangıç tarihinizi ekleyin, özel günlerinizi biz hatırlayalım. Bu tarihi yalnızca ikiniz görürsünüz.'**
  String get onboardingUsBody;

  /// No description provided for @onboardingDateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç tarihiniz'**
  String get onboardingDateLabel;

  /// No description provided for @onboardingDatePlaceholder.
  ///
  /// In tr, this message translates to:
  /// **'Bir tarih seçin'**
  String get onboardingDatePlaceholder;

  /// No description provided for @onboardingDateValue.
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String onboardingDateValue(DateTime date);

  /// No description provided for @onboardingDaysTogether.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Bugün} other{{count} gün}}'**
  String onboardingDaysTogether(int count);

  /// No description provided for @onboardingDateSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman başladı?'**
  String get onboardingDateSheetTitle;

  /// No description provided for @onboardingLongDistance.
  ///
  /// In tr, this message translates to:
  /// **'Uzak mesafe ilişkisi'**
  String get onboardingLongDistance;

  /// No description provided for @onboardingLongDistanceDetail.
  ///
  /// In tr, this message translates to:
  /// **'Farklı şehirlerde ya da ülkelerde yaşıyorsanız.'**
  String get onboardingLongDistanceDetail;

  /// No description provided for @onboardingLater.
  ///
  /// In tr, this message translates to:
  /// **'Tarihi sonra eklerim'**
  String get onboardingLater;

  /// No description provided for @onboardingConnectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşinizi <i>davet</i> edin'**
  String get onboardingConnectTitle;

  /// No description provided for @connectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşinizi <i>davet</i> edin'**
  String get connectTitle;

  /// No description provided for @connectInviteBody.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı paylaşın; eşiniz katılınca burada göreceksiniz.'**
  String get connectInviteBody;

  /// No description provided for @connectEnterBody.
  ///
  /// In tr, this message translates to:
  /// **'Eşinizin gönderdiği 8 karakterlik kodu yazın.'**
  String get connectEnterBody;

  /// No description provided for @connectCodeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu {code}'**
  String connectCodeSemantics(String code);

  /// No description provided for @connectCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get connectCopied;

  /// No description provided for @connectShare.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı paylaş'**
  String get connectShare;

  /// No description provided for @connectShareAgain.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden paylaş'**
  String get connectShareAgain;

  /// No description provided for @connectShareSubject.
  ///
  /// In tr, this message translates to:
  /// **'Atcha HS daveti'**
  String get connectShareSubject;

  /// No description provided for @connectShareMessage.
  ///
  /// In tr, this message translates to:
  /// **'Sana Atcha HS\'te bir soru bıraktım. Sen de cevaplayınca ikimizinki birlikte açılacak: {link}\nKodumuz: {code}'**
  String connectShareMessage(String link, String code);

  /// No description provided for @connectRegenerate.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bağlantı oluştur'**
  String get connectRegenerate;

  /// No description provided for @connectRegenerated.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bağlantınız hazır. Öncekiyle artık katılınamaz.'**
  String get connectRegenerated;

  /// No description provided for @connectCancelInvite.
  ///
  /// In tr, this message translates to:
  /// **'Daveti iptal et'**
  String get connectCancelInvite;

  /// No description provided for @connectCancelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Davet iptal edilsin mi?'**
  String get connectCancelTitle;

  /// No description provided for @connectCancelBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bağlantıyla artık kimse katılamaz. İstediğiniz zaman yenisini oluşturabilirsiniz.'**
  String get connectCancelBody;

  /// No description provided for @connectCancelKeep.
  ///
  /// In tr, this message translates to:
  /// **'Kalsın'**
  String get connectCancelKeep;

  /// No description provided for @connectCancelled.
  ///
  /// In tr, this message translates to:
  /// **'Davet iptal edildi.'**
  String get connectCancelled;

  /// No description provided for @connectNoInvite.
  ///
  /// In tr, this message translates to:
  /// **'Şu an açık bir davetiniz yok.'**
  String get connectNoInvite;

  /// No description provided for @connectCreate.
  ///
  /// In tr, this message translates to:
  /// **'Davet bağlantısı oluştur'**
  String get connectCreate;

  /// No description provided for @connectViewInvite.
  ///
  /// In tr, this message translates to:
  /// **'Daveti gör'**
  String get connectViewInvite;

  /// No description provided for @connectCodeFieldLabel.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu'**
  String get connectCodeFieldLabel;

  /// No description provided for @connectInvitedYou.
  ///
  /// In tr, this message translates to:
  /// **'<i>{name}</i> size bir soru bıraktı.'**
  String connectInvitedYou(String name);

  /// No description provided for @connectInvitedYouAnonymous.
  ///
  /// In tr, this message translates to:
  /// **'Size bir soru bırakıldı.'**
  String get connectInvitedYouAnonymous;

  /// No description provided for @connectJoinBody.
  ///
  /// In tr, this message translates to:
  /// **'Siz de cevaplayınca ikinizin cevabı birlikte açılacak. Sonra her gün yeni bir soru sizi bekler.'**
  String get connectJoinBody;

  /// No description provided for @connectJoin.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get connectJoin;

  /// No description provided for @connectOtherCode.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir kod gir'**
  String get connectOtherCode;

  /// No description provided for @joinProblemInvalidTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu davet artık geçerli değil.'**
  String get joinProblemInvalidTitle;

  /// No description provided for @joinProblemInvalidBody.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir kod isteyebilirsiniz.'**
  String get joinProblemInvalidBody;

  /// No description provided for @joinProblemMalformedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir davet kodu değil.'**
  String get joinProblemMalformedTitle;

  /// No description provided for @joinProblemMalformedBody.
  ///
  /// In tr, this message translates to:
  /// **'Kodlar 8 karakterdir; 0, O, 1 ve I harflerini içermez. Kodu bir kez daha kontrol eder misiniz?'**
  String get joinProblemMalformedBody;

  /// No description provided for @joinProblemExpiredTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu davetin süresi dolmuş.'**
  String get joinProblemExpiredTitle;

  /// No description provided for @joinAskNewCode.
  ///
  /// In tr, this message translates to:
  /// **'Eşinizden yeni bir kod isteyebilirsiniz.'**
  String get joinAskNewCode;

  /// No description provided for @joinProblemOwnTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu sizin davetiniz.'**
  String get joinProblemOwnTitle;

  /// No description provided for @joinProblemOwnBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu bağlantıyı eşinize gönderin; katıldığında bağlanacaksınız.'**
  String get joinProblemOwnBody;

  /// No description provided for @joinProblemOwnAction.
  ///
  /// In tr, this message translates to:
  /// **'Davetimi göster'**
  String get joinProblemOwnAction;

  /// No description provided for @joinProblemConnectedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaten bağlısınız.'**
  String get joinProblemConnectedTitle;

  /// No description provided for @joinProblemConnectedBody.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir davete katılmak için önce Ayarlar\'dan mevcut bağlantıyı sonlandırmanız gerekir.'**
  String get joinProblemConnectedBody;

  /// No description provided for @joinProblemUnavailableTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod başka bir çifte ait.'**
  String get joinProblemUnavailableTitle;

  /// No description provided for @joinProblemRateLimitedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Biraz ara verelim.'**
  String get joinProblemRateLimitedTitle;

  /// No description provided for @joinProblemRateLimitedBody.
  ///
  /// In tr, this message translates to:
  /// **'Kısa sürede çok sayıda kod denendi. Biraz sonra yeniden deneyebilirsiniz.'**
  String get joinProblemRateLimitedBody;

  /// No description provided for @joinProblemOfflineTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı yok.'**
  String get joinProblemOfflineTitle;

  /// No description provided for @joinProblemOfflineBody.
  ///
  /// In tr, this message translates to:
  /// **'İnternete bağlanınca tekrar deneyebilirsiniz.'**
  String get joinProblemOfflineBody;

  /// No description provided for @joinBackToToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'e dön'**
  String get joinBackToToday;

  /// No description provided for @joinSignedOutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir davetle <i>geldiniz</i>'**
  String get joinSignedOutTitle;

  /// No description provided for @joinSignedOutBody.
  ///
  /// In tr, this message translates to:
  /// **'Önce giriş yapın. Ardından kimin davet ettiğini görüp tek dokunuşla katılabilirsiniz.'**
  String get joinSignedOutBody;

  /// No description provided for @joinSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get joinSignIn;

  /// No description provided for @joinChecking.
  ///
  /// In tr, this message translates to:
  /// **'Davet kontrol ediliyor'**
  String get joinChecking;

  /// No description provided for @connectedTitle.
  ///
  /// In tr, this message translates to:
  /// **'<i>Bağlandınız</i>.'**
  String get connectedTitle;

  /// The day the couple connected, shown as a small uppercase eyebrow.
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String connectedOn(DateTime date);

  /// No description provided for @connectedDaysTogether.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Hikâyeniz bugün başlıyor.} other{{count} gündür birliktesiniz.}}'**
  String connectedDaysTogether(int count);

  /// No description provided for @connectedRestoredTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eski alanınız <i>geri geldi</i>'**
  String get connectedRestoredTitle;

  /// No description provided for @connectedRestoredBody.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte biriktirdikleriniz kaldığı yerde duruyor.'**
  String get connectedRestoredBody;

  /// No description provided for @connectedPairLabel.
  ///
  /// In tr, this message translates to:
  /// **'{you} ve {partner}'**
  String connectedPairLabel(String you, String partner);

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

  /// No description provided for @todayEyebrowToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get todayEyebrowToday;

  /// No description provided for @answerToneLight.
  ///
  /// In tr, this message translates to:
  /// **'Hafif'**
  String get answerToneLight;

  /// No description provided for @answerToneDeep.
  ///
  /// In tr, this message translates to:
  /// **'Derin'**
  String get answerToneDeep;

  /// No description provided for @answerToneFlirty.
  ///
  /// In tr, this message translates to:
  /// **'Flörtöz'**
  String get answerToneFlirty;

  /// No description provided for @todayAnswer.
  ///
  /// In tr, this message translates to:
  /// **'Cevapla'**
  String get todayAnswer;

  /// No description provided for @todaySoloAnsweredCopy.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın saklandı. Partnerin katılınca birlikte açacaksınız.'**
  String get todaySoloAnsweredCopy;

  /// No description provided for @todayPartnerAnsweredCopy.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı. Seninki de gelince ikisi birlikte açılır.'**
  String todayPartnerAnsweredCopy(String name);

  /// No description provided for @todayAlmostCopy.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı. Cevabın ulaşınca ikisi birlikte açılacak.'**
  String todayAlmostCopy(String name);

  /// No description provided for @todayReveal.
  ///
  /// In tr, this message translates to:
  /// **'Cevapları aç'**
  String get todayReveal;

  /// No description provided for @todayReact.
  ///
  /// In tr, this message translates to:
  /// **'Tepki bırak'**
  String get todayReact;

  /// No description provided for @todayReactedCopy.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük bu kadar. Yarın yeni bir soru gelecek.'**
  String get todayReactedCopy;

  /// No description provided for @todayInvite.
  ///
  /// In tr, this message translates to:
  /// **'Partnerini davet et'**
  String get todayInvite;

  /// No description provided for @todayEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün sorusu yolda.'**
  String get todayEmptyTitle;

  /// No description provided for @todayEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Biraz sonra burada olacak.'**
  String get todayEmptyBody;

  /// No description provided for @answerPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplayana kadar cevabın gizli kalır.'**
  String answerPrivacy(String name);

  /// No description provided for @answerPrivacySolo.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın, partnerin katılıp cevaplayana kadar gizli kalır.'**
  String get answerPrivacySolo;

  /// No description provided for @answerTextHint.
  ///
  /// In tr, this message translates to:
  /// **'Aklından geçeni yaz…'**
  String get answerTextHint;

  /// No description provided for @answerWhoMe.
  ///
  /// In tr, this message translates to:
  /// **'Ben'**
  String get answerWhoMe;

  /// No description provided for @answerEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get answerEdit;

  /// No description provided for @answerSaveEdit.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get answerSaveEdit;

  /// No description provided for @answerDiscardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler silinsin mi?'**
  String get answerDiscardTitle;

  /// No description provided for @answerDiscardBody.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlediğin hâli kaydedilmeyecek; önceki cevabın aynen kalır.'**
  String get answerDiscardBody;

  /// No description provided for @answerDiscardConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri sil'**
  String get answerDiscardConfirm;

  /// No description provided for @answerScale.
  ///
  /// In tr, this message translates to:
  /// **'{value}/{steps}'**
  String answerScale(int value, int steps);

  /// No description provided for @answerScaleWithLabel.
  ///
  /// In tr, this message translates to:
  /// **'{value}/{steps} · {label}'**
  String answerScaleWithLabel(int value, int steps, String label);

  /// No description provided for @revealAddNote.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle'**
  String get revealAddNote;

  /// No description provided for @openTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açık sorular'**
  String get openTitle;

  /// No description provided for @openSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günden, henüz birlikte açmadığınız sorular.'**
  String get openSubtitle;

  /// No description provided for @openStatusPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı'**
  String openStatusPartner(String name);

  /// No description provided for @openStatusMine.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın hazır'**
  String get openStatusMine;

  /// No description provided for @openStatusNone.
  ///
  /// In tr, this message translates to:
  /// **'Henüz cevap yok'**
  String get openStatusNone;

  /// No description provided for @openEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi açıldı.'**
  String get openEmptyTitle;

  /// No description provided for @openEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günün bütün sorularını birlikte açtınız.'**
  String get openEmptyBody;

  /// No description provided for @answerNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru açılamıyor.'**
  String get answerNotFoundTitle;

  /// No description provided for @answerNotFoundBody.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı eskimiş ya da hatalı olabilir. Bugünün sorusu seni bekliyor.'**
  String get answerNotFoundBody;

  /// No description provided for @todayViewAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplara bak'**
  String get todayViewAnswers;

  /// A line quoted back from the past, with typographic quotes.
  ///
  /// In tr, this message translates to:
  /// **'“{text}”'**
  String quoted(String text);

  /// No description provided for @playSoloTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar ikiniz için.'**
  String get playSoloTitle;

  /// No description provided for @playSoloMessage.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katılınca birlikte oynayabilir, birbirinizi ne kadar tanıdığınızı görebilirsiniz.'**
  String get playSoloMessage;

  /// No description provided for @playSoloAction.
  ///
  /// In tr, this message translates to:
  /// **'Partnerini davet et'**
  String get playSoloAction;

  /// No description provided for @playStart.
  ///
  /// In tr, this message translates to:
  /// **'Oyna'**
  String get playStart;

  /// No description provided for @playRoundSize.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} soru}}'**
  String playRoundSize(int count);

  /// No description provided for @playLockedPremium.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+'**
  String get playLockedPremium;

  /// No description provided for @playFreeNote.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz planda günde {count} tur oynayabilirsiniz.'**
  String playFreeNote(int count);

  /// No description provided for @playLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar yüklenemedi.'**
  String get playLoadErrorTitle;

  /// No description provided for @playModeMatch.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşme'**
  String get playModeMatch;

  /// No description provided for @playModeWho.
  ///
  /// In tr, this message translates to:
  /// **'Hangimiz'**
  String get playModeWho;

  /// No description provided for @gamePackMixed.
  ///
  /// In tr, this message translates to:
  /// **'Karışık'**
  String get gamePackMixed;

  /// No description provided for @gamePackLockedHint.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ile açılır'**
  String get gamePackLockedHint;

  /// No description provided for @gameStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get gameStart;

  /// No description provided for @gameFreeLimitAction.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+\'a bakın'**
  String get gameFreeLimitAction;

  /// No description provided for @gameInviteAction.
  ///
  /// In tr, this message translates to:
  /// **'Partnerini davet et'**
  String get gameInviteAction;

  /// No description provided for @gameNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu oyun artık yok.'**
  String get gameNotFoundTitle;

  /// No description provided for @sessionProgress.
  ///
  /// In tr, this message translates to:
  /// **'{index}/{total}'**
  String sessionProgress(int index, int total);

  /// No description provided for @sessionProgressSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{total} sorudan {index}. soru'**
  String sessionProgressSemantics(int index, int total);

  /// No description provided for @sessionNext.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get sessionNext;

  /// No description provided for @sessionSend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get sessionSend;

  /// No description provided for @sessionPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Cevapların, iki taraf da bitirene kadar gizli kalır.'**
  String get sessionPrivacy;

  /// No description provided for @sessionWaitingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senin turun tamam.'**
  String get sessionWaitingTitle;

  /// No description provided for @sessionWaitingBody.
  ///
  /// In tr, this message translates to:
  /// **'Sıra {name} tarafında. O da oynayınca sonuçlar ikiniz için birlikte açılacak.'**
  String sessionWaitingBody(String name);

  /// No description provided for @sessionPartnerProgress.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {done}/{total}'**
  String sessionPartnerProgress(int done, int total, String name);

  /// No description provided for @sessionBackToPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oyna\'ya dön'**
  String get sessionBackToPlay;

  /// No description provided for @sessionSending.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor'**
  String get sessionSending;

  /// No description provided for @sessionQueued.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı gelince gönderilecek'**
  String get sessionQueued;

  /// No description provided for @sessionPlayAgain.
  ///
  /// In tr, this message translates to:
  /// **'Bir tur daha'**
  String get sessionPlayAgain;

  /// No description provided for @sessionNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu tur açılamıyor.'**
  String get sessionNotFoundTitle;

  /// No description provided for @sessionNotFoundBody.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı eskimiş ya da hatalı olabilir.'**
  String get sessionNotFoundBody;

  /// No description provided for @sessionLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tur yüklenemedi.'**
  String get sessionLoadErrorTitle;

  /// No description provided for @commonBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get commonBack;

  /// No description provided for @commonSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get commonSave;

  /// No description provided for @ideasTitle.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma fikirleri'**
  String get ideasTitle;

  /// No description provided for @ideasLead.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte yapacak küçük şeyler. Yeri ve zamanı siz seçersiniz.'**
  String get ideasLead;

  /// No description provided for @ideasPlaceAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get ideasPlaceAll;

  /// No description provided for @ideasSavedFilter.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenler'**
  String get ideasSavedFilter;

  /// No description provided for @ideasSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get ideasSave;

  /// No description provided for @ideasSavedState.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get ideasSavedState;

  /// No description provided for @ideasEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimle fikir yok.'**
  String get ideasEmptyTitle;

  /// No description provided for @ideasEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bir filtreyi kaldırınca daha fazlası görünür.'**
  String get ideasEmptyMessage;

  /// No description provided for @ideasClearFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri temizle'**
  String get ideasClearFilters;

  /// No description provided for @ideasSavedEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaydettiğiniz bir fikir yok.'**
  String get ideasSavedEmptyTitle;

  /// No description provided for @ideasSavedEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Beğendiğiniz fikri kaydedin; ikiniz de burada ve Biz\'de görürsünüz.'**
  String get ideasSavedEmptyMessage;

  /// No description provided for @ideasLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fikirler yüklenemedi.'**
  String get ideasLoadErrorTitle;

  /// No description provided for @ideasTagEvde.
  ///
  /// In tr, this message translates to:
  /// **'Evde'**
  String get ideasTagEvde;

  /// No description provided for @ideasTagDisarida.
  ///
  /// In tr, this message translates to:
  /// **'Dışarıda'**
  String get ideasTagDisarida;

  /// No description provided for @ideasTagUcretsiz.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get ideasTagUcretsiz;

  /// No description provided for @ideasTagDusukButce.
  ///
  /// In tr, this message translates to:
  /// **'Düşük bütçe'**
  String get ideasTagDusukButce;

  /// No description provided for @ideasTagOrtaButce.
  ///
  /// In tr, this message translates to:
  /// **'Orta bütçe'**
  String get ideasTagOrtaButce;

  /// No description provided for @ideasTagKisa.
  ///
  /// In tr, this message translates to:
  /// **'Kısa'**
  String get ideasTagKisa;

  /// No description provided for @ideasTagSpontane.
  ///
  /// In tr, this message translates to:
  /// **'Spontane'**
  String get ideasTagSpontane;

  /// No description provided for @ideasTagRomantik.
  ///
  /// In tr, this message translates to:
  /// **'Romantik'**
  String get ideasTagRomantik;

  /// No description provided for @ideasTagEglenceli.
  ///
  /// In tr, this message translates to:
  /// **'Eğlenceli'**
  String get ideasTagEglenceli;

  /// No description provided for @ideasTagYemek.
  ///
  /// In tr, this message translates to:
  /// **'Yemek'**
  String get ideasTagYemek;

  /// No description provided for @ideasTagKultur.
  ///
  /// In tr, this message translates to:
  /// **'Kültür'**
  String get ideasTagKultur;

  /// No description provided for @ideasTagUzakMesafe.
  ///
  /// In tr, this message translates to:
  /// **'Uzak mesafe'**
  String get ideasTagUzakMesafe;

  /// No description provided for @timelineIdeaSavedByMe.
  ///
  /// In tr, this message translates to:
  /// **'Sen kaydettin'**
  String get timelineIdeaSavedByMe;

  /// No description provided for @timelineIdeaSavedByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} kaydetti'**
  String timelineIdeaSavedByPartner(String name);

  /// No description provided for @memoryNewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni anı'**
  String get memoryNewTitle;

  /// No description provided for @memoryEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Anıyı düzenle'**
  String get memoryEditTitle;

  /// No description provided for @memoryFieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get memoryFieldTitle;

  /// No description provided for @memoryTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'İlk konserimiz'**
  String get memoryTitleHint;

  /// No description provided for @memoryFieldDate.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman'**
  String get memoryFieldDate;

  /// No description provided for @memoryDateSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman oldu?'**
  String get memoryDateSheetTitle;

  /// No description provided for @memoryFieldCategory.
  ///
  /// In tr, this message translates to:
  /// **'Ne tür bir anı?'**
  String get memoryFieldCategory;

  /// No description provided for @memoryCategoryMoment.
  ///
  /// In tr, this message translates to:
  /// **'An'**
  String get memoryCategoryMoment;

  /// No description provided for @memoryCategoryOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get memoryCategoryOther;

  /// No description provided for @memoryFieldLocation.
  ///
  /// In tr, this message translates to:
  /// **'Yer (isteğe bağlı)'**
  String get memoryFieldLocation;

  /// No description provided for @memoryLocationHint.
  ///
  /// In tr, this message translates to:
  /// **'Kadıköy rıhtımı'**
  String get memoryLocationHint;

  /// No description provided for @memoryLocationNote.
  ///
  /// In tr, this message translates to:
  /// **'Sadece yazdığın kadarı kaydedilir; konum bilgisi alınmaz.'**
  String get memoryLocationNote;

  /// No description provided for @memoryFieldBody.
  ///
  /// In tr, this message translates to:
  /// **'Hikâyesi (isteğe bağlı)'**
  String get memoryFieldBody;

  /// No description provided for @memoryBodyHint.
  ///
  /// In tr, this message translates to:
  /// **'O gün aklınızda kalanlar…'**
  String get memoryBodyHint;

  /// No description provided for @memoryPhotosTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar'**
  String get memoryPhotosTitle;

  /// No description provided for @memoryPhotosCount.
  ///
  /// In tr, this message translates to:
  /// **'{count}/{max}'**
  String memoryPhotosCount(int count, int max);

  /// No description provided for @memoryAddPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get memoryAddPhoto;

  /// No description provided for @memoryRemovePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get memoryRemovePhoto;

  /// No description provided for @memoryPhotoPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar sadece ikinize görünür. Yüklemeden önce konum ve cihaz bilgileri silinir.'**
  String get memoryPhotoPrivacy;

  /// No description provided for @memoryPhotoUploading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get memoryPhotoUploading;

  /// No description provided for @memoryPhotoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yüklenemedi'**
  String get memoryPhotoFailed;

  /// No description provided for @memoryPhotoRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get memoryPhotoRetry;

  /// No description provided for @memoryPhotoUnreadable.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf açılamadı. Başka bir tane dene.'**
  String get memoryPhotoUnreadable;

  /// No description provided for @memoryPhotoTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf çok büyük.'**
  String get memoryPhotoTooLarge;

  /// No description provided for @memoryPhotoPermission.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflarına erişim izni yok. Ayarlar\'dan Atcha HS için fotoğraf iznini açabilirsin.'**
  String get memoryPhotoPermission;

  /// No description provided for @memoryPhotosPartialFail.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Anı kaydedildi; 1 fotoğraf yüklenemedi.} other{Anı kaydedildi; {count} fotoğraf yüklenemedi.}}'**
  String memoryPhotosPartialFail(int count);

  /// No description provided for @memorySave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get memorySave;

  /// No description provided for @memoryDone.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get memoryDone;

  /// No description provided for @memorySaved.
  ///
  /// In tr, this message translates to:
  /// **'Anı kaydedildi.'**
  String get memorySaved;

  /// No description provided for @memoryDiscardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler silinsin mi?'**
  String get memoryDiscardTitle;

  /// No description provided for @memoryDiscardBody.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmediğin değişiklikler kaybolacak.'**
  String get memoryDiscardBody;

  /// No description provided for @memoryDiscardConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri sil'**
  String get memoryDiscardConfirm;

  /// No description provided for @memoryDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu anı silinsin mi?'**
  String get memoryDeleteTitle;

  /// No description provided for @memoryDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflarıyla birlikte ikiniz için de silinir. Geri alınamaz.'**
  String get memoryDeleteBody;

  /// No description provided for @memoryDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Anıyı sil'**
  String get memoryDeleteConfirm;

  /// No description provided for @memoryEditAction.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get memoryEditAction;

  /// No description provided for @memoryDeleteAction.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get memoryDeleteAction;

  /// No description provided for @memoryNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu anı artık yok.'**
  String get memoryNotFoundTitle;

  /// No description provided for @memoryNotFoundBody.
  ///
  /// In tr, this message translates to:
  /// **'Silinmiş ya da bu alana ait olmayabilir.'**
  String get memoryNotFoundBody;

  /// No description provided for @memoryLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Anı yüklenemedi.'**
  String get memoryLoadErrorTitle;

  /// No description provided for @memoryPhotoOf.
  ///
  /// In tr, this message translates to:
  /// **'{index}. fotoğraf'**
  String memoryPhotoOf(int index);

  /// No description provided for @datesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önemli günler'**
  String get datesTitle;

  /// No description provided for @datesAdd.
  ///
  /// In tr, this message translates to:
  /// **'Gün ekle'**
  String get datesAdd;

  /// No description provided for @datesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir gün eklemediniz.'**
  String get datesEmptyTitle;

  /// No description provided for @datesEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Doğum günlerini ya da ilk buluşmanızı ekleyin; yaklaşınca sakin bir hatırlatma görürsünüz.'**
  String get datesEmptyMessage;

  /// No description provided for @datesKindAnniversary.
  ///
  /// In tr, this message translates to:
  /// **'Yıldönümü'**
  String get datesKindAnniversary;

  /// No description provided for @datesKindBirthday.
  ///
  /// In tr, this message translates to:
  /// **'Doğum günü'**
  String get datesKindBirthday;

  /// No description provided for @datesKindCustom.
  ///
  /// In tr, this message translates to:
  /// **'Özel gün'**
  String get datesKindCustom;

  /// No description provided for @datesEveryYear.
  ///
  /// In tr, this message translates to:
  /// **'Her yıl'**
  String get datesEveryYear;

  /// No description provided for @datesOnce.
  ///
  /// In tr, this message translates to:
  /// **'Bir kez'**
  String get datesOnce;

  /// No description provided for @datesToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get datesToday;

  /// No description provided for @datesTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get datesTomorrow;

  /// No description provided for @datesInDays.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} gün sonra}}'**
  String datesInDays(int count);

  /// No description provided for @datesInWeeks.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} hafta sonra}}'**
  String datesInWeeks(int count);

  /// No description provided for @datesInMonths.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} ay sonra}}'**
  String datesInMonths(int count);

  /// No description provided for @datesPast.
  ///
  /// In tr, this message translates to:
  /// **'Geçti'**
  String get datesPast;

  /// No description provided for @datesSheetNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gün'**
  String get datesSheetNew;

  /// No description provided for @datesSheetEdit.
  ///
  /// In tr, this message translates to:
  /// **'Günü düzenle'**
  String get datesSheetEdit;

  /// No description provided for @datesFieldTitle.
  ///
  /// In tr, this message translates to:
  /// **'Adı'**
  String get datesFieldTitle;

  /// No description provided for @datesTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'İlk buluşmamız'**
  String get datesTitleHint;

  /// No description provided for @datesFieldDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get datesFieldDate;

  /// No description provided for @datesRecurring.
  ///
  /// In tr, this message translates to:
  /// **'Her yıl tekrarlansın'**
  String get datesRecurring;

  /// No description provided for @datesDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün silinsin mi?'**
  String get datesDeleteTitle;

  /// No description provided for @datesDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için de listeden kalkar.'**
  String get datesDeleteBody;

  /// No description provided for @datesDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Günü sil'**
  String get datesDeleteConfirm;

  /// No description provided for @datesLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Günler yüklenemedi.'**
  String get datesLoadErrorTitle;

  /// No description provided for @usAddMemory.
  ///
  /// In tr, this message translates to:
  /// **'Anı ekle'**
  String get usAddMemory;

  /// No description provided for @usDatesLink.
  ///
  /// In tr, this message translates to:
  /// **'Önemli günler'**
  String get usDatesLink;

  /// No description provided for @datesStoryAnniversary.
  ///
  /// In tr, this message translates to:
  /// **'Yıldönümünüz'**
  String get datesStoryAnniversary;

  /// No description provided for @datesStorySince.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç · {date}'**
  String datesStorySince(String date);

  /// No description provided for @premiumEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+'**
  String get premiumEyebrow;

  /// No description provided for @premiumTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte daha fazlası.'**
  String get premiumTitle;

  /// No description provided for @premiumLead.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'ün tamamı, Anılar, Konuş ve Haftanın oyunu hep ücretsiz. Atcha+ Keşfet\'in tamamını ikinize birden açar.'**
  String get premiumLead;

  /// No description provided for @premiumPlansTitle.
  ///
  /// In tr, this message translates to:
  /// **'Planını seç'**
  String get premiumPlansTitle;

  /// No description provided for @premiumMonthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get premiumMonthly;

  /// No description provided for @premiumYearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get premiumYearly;

  /// No description provided for @premiumContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get premiumContinue;

  /// No description provided for @premiumRestore.
  ///
  /// In tr, this message translates to:
  /// **'Satın alımları geri yükle'**
  String get premiumRestore;

  /// No description provided for @premiumTerms.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik, iptal edilene kadar her dönemin sonunda yenilenir. İstediğin zaman App Store ya da Google Play ayarlarından iptal edebilirsin; dönem sonuna kadar açık kalır.'**
  String get premiumTerms;

  /// No description provided for @premiumStoreUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza şu anda yanıt vermiyor. Fiyatları görebilmek için birazdan tekrar dene.'**
  String get premiumStoreUnavailable;

  /// No description provided for @premiumStoreUnavailableShort.
  ///
  /// In tr, this message translates to:
  /// **'Mağazaya ulaşılamıyor'**
  String get premiumStoreUnavailableShort;

  /// No description provided for @premiumPending.
  ///
  /// In tr, this message translates to:
  /// **'Ödemen mağazada işleniyor. Onaylanınca Atcha+ kendiliğinden açılacak.'**
  String get premiumPending;

  /// No description provided for @premiumReceiptInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu mağaza hesabındaki abonelik başka bir Atcha HS hesabına bağlı.'**
  String get premiumReceiptInUse;

  /// No description provided for @premiumInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Satın alım doğrulanamadı. Ücret alındıysa destekle iletişime geç.'**
  String get premiumInvalid;

  /// No description provided for @premiumTryLater.
  ///
  /// In tr, this message translates to:
  /// **'Satın alım şu anda doğrulanamıyor. Ücret alındıysa endişelenme; birazdan otomatik olarak yeniden denenecek.'**
  String get premiumTryLater;

  /// No description provided for @premiumUnknownError.
  ///
  /// In tr, this message translates to:
  /// **'Satın alım tamamlanamadı. Ücret alınmadı.'**
  String get premiumUnknownError;

  /// No description provided for @premiumNothingToRestore.
  ///
  /// In tr, this message translates to:
  /// **'Geri yüklenecek bir abonelik bulunamadı.'**
  String get premiumNothingToRestore;

  /// No description provided for @premiumActiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ açık.'**
  String get premiumActiveTitle;

  /// No description provided for @premiumActiveByMe.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+\'ı ikiniz için sen açtın.'**
  String get premiumActiveByMe;

  /// No description provided for @premiumActiveByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} Atcha+\'ı ikiniz için açtı.'**
  String premiumActiveByPartner(String name);

  /// No description provided for @premiumRenews.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinde yenilenecek.'**
  String premiumRenews(String date);

  /// No description provided for @premiumEnds.
  ///
  /// In tr, this message translates to:
  /// **'Yenileme kapalı; {date} tarihine kadar açık.'**
  String premiumEnds(String date);

  /// No description provided for @premiumManage.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği yönet'**
  String get premiumManage;

  /// No description provided for @premiumWelcome.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ikiniz için açıldı.'**
  String get premiumWelcome;

  /// No description provided for @settingsName.
  ///
  /// In tr, this message translates to:
  /// **'Adın'**
  String get settingsName;

  /// No description provided for @settingsNameSheet.
  ///
  /// In tr, this message translates to:
  /// **'Sana nasıl seslenelim?'**
  String get settingsNameSheet;

  /// No description provided for @settingsStartDate.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte başladığınız gün'**
  String get settingsStartDate;

  /// No description provided for @settingsStartDateEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Eklenmedi'**
  String get settingsStartDateEmpty;

  /// No description provided for @settingsLongDistance.
  ///
  /// In tr, this message translates to:
  /// **'Uzak mesafe'**
  String get settingsLongDistance;

  /// No description provided for @settingsLongDistanceDetail.
  ///
  /// In tr, this message translates to:
  /// **'Uzak mesafe soruları ve fikirleri öne çıkar.'**
  String get settingsLongDistanceDetail;

  /// No description provided for @settingsConnectedWith.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile bağlısınız'**
  String settingsConnectedWith(String name);

  /// No description provided for @settingsUnlink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kaldır'**
  String get settingsUnlink;

  /// No description provided for @settingsUnlinkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kaldırmak üzeresin'**
  String get settingsUnlinkTitle;

  /// No description provided for @settingsUnlinkBody.
  ///
  /// In tr, this message translates to:
  /// **'Ortak alanınız ikiniz için de hemen kapanır: cevaplar, oyunlar, anılar ve fotoğraflar artık görünmez. Aynı ikiniz 30 gün içinde yeniden bağlanırsanız her şey geri gelir; sonra kalıcı olarak silinir.'**
  String get settingsUnlinkBody;

  /// No description provided for @settingsUnlinkExportFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce verilerimi indir'**
  String get settingsUnlinkExportFirst;

  /// No description provided for @settingsUnlinkConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kaldırılsın mı?'**
  String get settingsUnlinkConfirmTitle;

  /// No description provided for @settingsUnlinkConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin de ortak alana erişemeyecek.'**
  String get settingsUnlinkConfirmBody;

  /// No description provided for @settingsUnlinkWord.
  ///
  /// In tr, this message translates to:
  /// **'kaldır'**
  String get settingsUnlinkWord;

  /// No description provided for @settingsUnlinked.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kaldırıldı.'**
  String get settingsUnlinked;

  /// No description provided for @settingsSectionQuestions.
  ///
  /// In tr, this message translates to:
  /// **'Sorular'**
  String get settingsSectionQuestions;

  /// No description provided for @settingsFlirty.
  ///
  /// In tr, this message translates to:
  /// **'Flörtöz sorular'**
  String get settingsFlirty;

  /// No description provided for @settingsSectionNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get settingsSectionNotifications;

  /// No description provided for @settingsPushAllow.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimlere izin ver'**
  String get settingsPushAllow;

  /// No description provided for @settingsPushAllowDetail.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin cevapladığında ve yazdığında haber veririz. Günde en fazla iki hatırlatma.'**
  String get settingsPushAllowDetail;

  /// No description provided for @settingsPushDenied.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı'**
  String get settingsPushDenied;

  /// No description provided for @settingsPushDeniedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Telefonunun ayarlarından Atcha HS için açabilirsin.'**
  String get settingsPushDeniedDetail;

  /// No description provided for @settingsPushUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim bağlantısı kurulamadı'**
  String get settingsPushUnavailable;

  /// No description provided for @settingsPushUnavailableDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantını kontrol edip tekrar dene. Bildirim tercihlerin hesabında saklanır.'**
  String get settingsPushUnavailableDetail;

  /// No description provided for @settingsNotifReminder.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hatırlatmalar'**
  String get settingsNotifReminder;

  /// No description provided for @settingsPremium.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+'**
  String get settingsPremium;

  /// No description provided for @settingsPremiumOn.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsPremiumOn;

  /// No description provided for @settingsSectionData.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve veriler'**
  String get settingsSectionData;

  /// No description provided for @settingsExport.
  ///
  /// In tr, this message translates to:
  /// **'Verilerimi dışa aktar'**
  String get settingsExport;

  /// No description provided for @settingsExportReady.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin hazır.'**
  String get settingsExportReady;

  /// No description provided for @settingsSignOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapılsın mı?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutBody.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey silinmez; tekrar giriş yaptığında her şey burada.'**
  String get settingsSignOutBody;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı sil'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın silinsin mi?'**
  String get settingsDeleteTitle;

  /// No description provided for @settingsDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın ve ortak alanınız kalıcı olarak silinir: cevaplar, oyunlar, anılar ve fotoğraflar. Partnerin alanın kapatıldığını görür. Aboneliğin varsa mağaza ayarlarından ayrıca iptal etmelisin. Bu işlem geri alınamaz.'**
  String get settingsDeleteBody;

  /// No description provided for @settingsDeleteWord.
  ///
  /// In tr, this message translates to:
  /// **'sil'**
  String get settingsDeleteWord;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı kalıcı olarak sil'**
  String get settingsDeleteConfirm;

  /// No description provided for @pushPromptTitle.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin cevaplayınca haber verelim mi?'**
  String get pushPromptTitle;

  /// No description provided for @pushPromptBody.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin cevapladığında, yazdığında ve günün sorusu hazır olduğunda. Günde en fazla iki hatırlatma; Ayarlar\'dan istediğin zaman değiştirebilirsin.'**
  String get pushPromptBody;

  /// No description provided for @pushPromptAllow.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimleri aç'**
  String get pushPromptAllow;

  /// No description provided for @pushPromptLater.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get pushPromptLater;

  /// No description provided for @commonSeeAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get commonSeeAll;

  /// No description provided for @faceQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu'**
  String get faceQuestion;

  /// No description provided for @faceWouldYouRather.
  ///
  /// In tr, this message translates to:
  /// **'Hangisi?'**
  String get faceWouldYouRather;

  /// No description provided for @faceCheckIn.
  ///
  /// In tr, this message translates to:
  /// **'Nasılsın?'**
  String get faceCheckIn;

  /// No description provided for @faceTinyChallenge.
  ///
  /// In tr, this message translates to:
  /// **'Minik görev'**
  String get faceTinyChallenge;

  /// No description provided for @faceMemory.
  ///
  /// In tr, this message translates to:
  /// **'Bir anı'**
  String get faceMemory;

  /// No description provided for @faceConversation.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get faceConversation;

  /// No description provided for @faceActionPick.
  ///
  /// In tr, this message translates to:
  /// **'Seçimini yap'**
  String get faceActionPick;

  /// No description provided for @faceActionCheckIn.
  ///
  /// In tr, this message translates to:
  /// **'Yerini işaretle'**
  String get faceActionCheckIn;

  /// No description provided for @faceActionChallenge.
  ///
  /// In tr, this message translates to:
  /// **'Yaptım, yazayım'**
  String get faceActionChallenge;

  /// No description provided for @faceActionMemory.
  ///
  /// In tr, this message translates to:
  /// **'Anlat'**
  String get faceActionMemory;

  /// No description provided for @faceOr.
  ///
  /// In tr, this message translates to:
  /// **'ya da'**
  String get faceOr;

  /// No description provided for @faceChallengeThen.
  ///
  /// In tr, this message translates to:
  /// **'Sonra yaz'**
  String get faceChallengeThen;

  /// No description provided for @faceConversationHint.
  ///
  /// In tr, this message translates to:
  /// **'Önce yazmak, sonra yüz yüze konuşmak iyi gelebilir.'**
  String get faceConversationHint;

  /// No description provided for @todayGreeting.
  ///
  /// In tr, this message translates to:
  /// **'{greeting}, {name}'**
  String todayGreeting(String greeting, String name);

  /// No description provided for @todayGreetingMorning.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın'**
  String get todayGreetingMorning;

  /// No description provided for @todayGreetingDay.
  ///
  /// In tr, this message translates to:
  /// **'İyi günler'**
  String get todayGreetingDay;

  /// No description provided for @todayGreetingEvening.
  ///
  /// In tr, this message translates to:
  /// **'İyi akşamlar'**
  String get todayGreetingEvening;

  /// No description provided for @todayGreetingNight.
  ///
  /// In tr, this message translates to:
  /// **'İyi geceler'**
  String get todayGreetingNight;

  /// No description provided for @presenceNeither.
  ///
  /// In tr, this message translates to:
  /// **'İkinizi de bekliyor'**
  String get presenceNeither;

  /// No description provided for @presencePartnerAnswered.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı, sıra sende'**
  String presencePartnerAnswered(String name);

  /// No description provided for @presenceYouAnswered.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplayınca ikisi birlikte açılır'**
  String presenceYouAnswered(String name);

  /// No description provided for @presenceAlmost.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın yolda; ulaşınca ikisi birlikte açılır'**
  String get presenceAlmost;

  /// No description provided for @presenceBoth.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevapladınız. Birlikte açmaya ne dersiniz?'**
  String get presenceBoth;

  /// No description provided for @presenceRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı. Bir tepki bırak.'**
  String get presenceRevealed;

  /// No description provided for @presenceSolo.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katılınca birlikte açacaksınız'**
  String get presenceSolo;

  /// No description provided for @presenceSoloSealed.
  ///
  /// In tr, this message translates to:
  /// **'Mühürlü; partnerin katılınca birlikte açacaksınız'**
  String get presenceSoloSealed;

  /// No description provided for @sealedYours.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın mühürlendi'**
  String get sealedYours;

  /// No description provided for @sealedTheirs.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevabını mühürledi'**
  String sealedTheirs(String name);

  /// No description provided for @voicesSame.
  ///
  /// In tr, this message translates to:
  /// **'Aynı şeyi seçtiniz'**
  String get voicesSame;

  /// No description provided for @voicesDiffer.
  ///
  /// In tr, this message translates to:
  /// **'Farklı seçtiniz'**
  String get voicesDiffer;

  /// No description provided for @revealSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get revealSave;

  /// No description provided for @revealSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get revealSaved;

  /// No description provided for @roundOr.
  ///
  /// In tr, this message translates to:
  /// **'ya da'**
  String get roundOr;

  /// No description provided for @roundPartnerNotStarted.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz başlamadı'**
  String roundPartnerNotStarted(String name);

  /// No description provided for @roundPartnerProgress.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {done}/{total}'**
  String roundPartnerProgress(int done, int total, String name);

  /// No description provided for @roundPartnerDone.
  ///
  /// In tr, this message translates to:
  /// **'{name} bitirdi, seni bekliyor'**
  String roundPartnerDone(String name);

  /// No description provided for @roundStepYou.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın'**
  String get roundStepYou;

  /// No description provided for @roundTotHint.
  ///
  /// In tr, this message translates to:
  /// **'Dokun ya da kaydır; seçince sıradakine geçer'**
  String get roundTotHint;

  /// No description provided for @roundWhoHint.
  ///
  /// In tr, this message translates to:
  /// **'İkinizden birini seç'**
  String get roundWhoHint;

  /// No description provided for @roundFlagAsk.
  ///
  /// In tr, this message translates to:
  /// **'Sence bu hangisi?'**
  String get roundFlagAsk;

  /// No description provided for @roundScenarioEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Senaryo {index}'**
  String roundScenarioEyebrow(int index);

  /// No description provided for @roundScenarioYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen ne yapardın?'**
  String get roundScenarioYou;

  /// No description provided for @roundSealedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 cevabın mühürlendi} other{{count} cevabın mühürlendi}}'**
  String roundSealedCount(int count);

  /// No description provided for @roundSealedNote.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de bitirince birlikte açılacak.'**
  String get roundSealedNote;

  /// No description provided for @deckOpen.
  ///
  /// In tr, this message translates to:
  /// **'Kartı aç'**
  String get deckOpen;

  /// No description provided for @deckNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki kart'**
  String get deckNext;

  /// No description provided for @deckToSummary.
  ///
  /// In tr, this message translates to:
  /// **'Neler keşfettik?'**
  String get deckToSummary;

  /// No description provided for @scalePickHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendine en yakın yeri seç'**
  String get scalePickHint;

  /// No description provided for @scaleMiddle.
  ///
  /// In tr, this message translates to:
  /// **'Tam ortada'**
  String get scaleMiddle;

  /// No description provided for @answerSeal.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get answerSeal;

  /// No description provided for @lockedYourCopy.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın'**
  String get lockedYourCopy;

  /// No description provided for @readyMoment.
  ///
  /// In tr, this message translates to:
  /// **'İki zarf da hazır.'**
  String get readyMoment;

  /// No description provided for @readyLead.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevapladınız. Yan yanaysanız aynı anda açmak güzel olur.'**
  String get readyLead;

  /// No description provided for @askTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorunu sor'**
  String get askTitle;

  /// No description provided for @introHowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl oynanır'**
  String get introHowTitle;

  /// No description provided for @introWithPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile birlikte'**
  String introWithPartner(String name);

  /// No description provided for @introSecret.
  ///
  /// In tr, this message translates to:
  /// **'Seçimin gizli kalır; sıra partnerine geçer.'**
  String get introSecret;

  /// No description provided for @introTot1.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı tur: dokun ya da kaydır, sıradakine geçer.'**
  String get introTot1;

  /// No description provided for @introWho2.
  ///
  /// In tr, this message translates to:
  /// **'Bakalım aynı kişiyi gösterecek misiniz?'**
  String get introWho2;

  /// No description provided for @introFlags2.
  ///
  /// In tr, this message translates to:
  /// **'Kırmızı mı, yeşil mi? Bayrağını dik.'**
  String get introFlags2;

  /// No description provided for @gamePackMixedShort.
  ///
  /// In tr, this message translates to:
  /// **'Hepsinden biraz'**
  String get gamePackMixedShort;

  /// No description provided for @introStepYouAnswer.
  ///
  /// In tr, this message translates to:
  /// **'Sen cevapla'**
  String get introStepYouAnswer;

  /// No description provided for @introStepYouPick.
  ///
  /// In tr, this message translates to:
  /// **'Sen seç'**
  String get introStepYouPick;

  /// No description provided for @introStepThenPartner.
  ///
  /// In tr, this message translates to:
  /// **'Sonra {name}'**
  String introStepThenPartner(String name);

  /// No description provided for @introStepReveal.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açılır'**
  String get introStepReveal;

  /// No description provided for @askLead.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevaplayınca birlikte açılır.'**
  String get askLead;

  /// No description provided for @askText.
  ///
  /// In tr, this message translates to:
  /// **'Yazılı cevap'**
  String get askText;

  /// No description provided for @askChoice.
  ///
  /// In tr, this message translates to:
  /// **'Seçenekler'**
  String get askChoice;

  /// No description provided for @askBinary.
  ///
  /// In tr, this message translates to:
  /// **'İkisinden biri'**
  String get askBinary;

  /// No description provided for @askOption.
  ///
  /// In tr, this message translates to:
  /// **'Seçenek {number}'**
  String askOption(int number);

  /// No description provided for @askAddOption.
  ///
  /// In tr, this message translates to:
  /// **'Seçenek ekle'**
  String get askAddOption;

  /// No description provided for @askRemoveOption.
  ///
  /// In tr, this message translates to:
  /// **'Son seçeneği kaldır'**
  String get askRemoveOption;

  /// No description provided for @askSend.
  ///
  /// In tr, this message translates to:
  /// **'Soruyu gönder'**
  String get askSend;

  /// No description provided for @askRecent.
  ///
  /// In tr, this message translates to:
  /// **'Aranızdaki sorular'**
  String get askRecent;

  /// No description provided for @askEmpty.
  ///
  /// In tr, this message translates to:
  /// **'İlk soru senden gelsin.'**
  String get askEmpty;

  /// No description provided for @askInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu ve seçeneklerini kontrol et. Seçenekler farklı olmalı.'**
  String get askInvalid;

  /// No description provided for @askPartnerRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruyu paylaşmak için önce partnerinle bağlan.'**
  String get askPartnerRequired;

  /// No description provided for @askPremium.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorularınızı sormak Atcha+\'a dahil.'**
  String get askPremium;

  /// No description provided for @askExplorePremium.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+\'a bakın'**
  String get askExplorePremium;

  /// No description provided for @askYourTurn.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get askYourTurn;

  /// No description provided for @askWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Partnerinin cevabı bekleniyor'**
  String get askWaiting;

  /// No description provided for @askRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açıldı'**
  String get askRevealed;

  /// No description provided for @savedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenler'**
  String get savedTitle;

  /// No description provided for @savedLead.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte saklamak istediğiniz cevaplar.'**
  String get savedLead;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Burada yerini bulacak.'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Açtığınız bir cevaptaki yer imine dokun. İkinizin cevapları burada birlikte kalır.'**
  String get savedEmptyBody;

  /// No description provided for @savedMore.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazlasını göster'**
  String get savedMore;

  /// No description provided for @todayTogetherTitle.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha biz'**
  String get todayTogetherTitle;

  /// No description provided for @playHubGuidesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar'**
  String get playHubGuidesTitle;

  /// No description provided for @playHubGuidesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir konuya birkaç adımla, birlikte. Ara verip sonra devam edebilirsiniz.'**
  String get playHubGuidesSubtitle;

  /// No description provided for @playHubIdeasSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte yapacak küçük şeyler'**
  String get playHubIdeasSubtitle;

  /// No description provided for @playHubIdeasMore.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{+{count} fikir}}'**
  String playHubIdeasMore(int count);

  /// No description provided for @playHubAskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorunu sor'**
  String get playHubAskTitle;

  /// No description provided for @playHubAskBody.
  ///
  /// In tr, this message translates to:
  /// **'Aklındaki soruyu yaz. İkiniz de cevaplayınca birlikte açılır.'**
  String get playHubAskBody;

  /// No description provided for @playHubSoloEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Önce davet'**
  String get playHubSoloEyebrow;

  /// No description provided for @guideCategoryConversation.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get guideCategoryConversation;

  /// No description provided for @guideCategoryAppreciation.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkür'**
  String get guideCategoryAppreciation;

  /// No description provided for @guideCategoryCommunication.
  ///
  /// In tr, this message translates to:
  /// **'İletişim'**
  String get guideCategoryCommunication;

  /// No description provided for @guideCategoryTrust.
  ///
  /// In tr, this message translates to:
  /// **'Güven'**
  String get guideCategoryTrust;

  /// No description provided for @guideCategoryRepair.
  ///
  /// In tr, this message translates to:
  /// **'Onarım'**
  String get guideCategoryRepair;

  /// No description provided for @guideCategoryRitual.
  ///
  /// In tr, this message translates to:
  /// **'Ritüel'**
  String get guideCategoryRitual;

  /// No description provided for @guideMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String guideMinutes(int count);

  /// No description provided for @guideStepCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} adım}}'**
  String guideStepCount(int count);

  /// No description provided for @guideCompletedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Tamamladınız'**
  String get guideCompletedBadge;

  /// No description provided for @guideInProgressBadge.
  ///
  /// In tr, this message translates to:
  /// **'Devam ediyor'**
  String get guideInProgressBadge;

  /// No description provided for @guidesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar'**
  String get guidesTitle;

  /// No description provided for @guidesLead.
  ///
  /// In tr, this message translates to:
  /// **'Bir konuya tek soruyla değil, birkaç adımla birlikte bakarsınız. İstediğiniz yerde ara verebilirsiniz; sonunda cevaplarınız yan yana durur.'**
  String get guidesLead;

  /// No description provided for @guidesFeaturedEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam için'**
  String get guidesFeaturedEyebrow;

  /// No description provided for @guidesContinueEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığınız yerden'**
  String get guidesContinueEyebrow;

  /// No description provided for @guidesLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar yüklenemedi.'**
  String get guidesLoadErrorTitle;

  /// No description provided for @guidesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yolculuk yok.'**
  String get guidesEmptyTitle;

  /// No description provided for @guidesEmptyMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yeni yolculuklar eklendikçe burada görünecek.'**
  String get guidesEmptyMessage;

  /// No description provided for @guideStepsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Adımlar'**
  String get guideStepsTitle;

  /// No description provided for @guideStepRead.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte okumak için'**
  String get guideStepRead;

  /// No description provided for @guideStepTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get guideStepTogether;

  /// No description provided for @guideStepAnswer.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevaplarsınız'**
  String get guideStepAnswer;

  /// No description provided for @guideStepAnswerHint.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar ikiniz de yazınca açılır.'**
  String get guideStepAnswerHint;

  /// No description provided for @guideStart.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğa başla'**
  String get guideStart;

  /// No description provided for @guideContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get guideContinue;

  /// No description provided for @guideUnlock.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ile aç'**
  String get guideUnlock;

  /// No description provided for @guideLockedNote.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar Atcha+ ile açılıyor: teşekkür etmekten tartışma sonrasına, hepsi.'**
  String get guideLockedNote;

  /// No description provided for @guideToneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Flörtöz içerikler şu an kapalı.'**
  String get guideToneTitle;

  /// No description provided for @guideToneMessage.
  ///
  /// In tr, this message translates to:
  /// **'Biriniz Ayarlar\'dan kapattığı için bu yolculuk gizli. İkiniz de açık tutarsanız yeniden görünür.'**
  String get guideToneMessage;

  /// No description provided for @guideToneAction.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlara git'**
  String get guideToneAction;

  /// No description provided for @guideNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu yolculuk artık yok.'**
  String get guideNotFoundTitle;

  /// No description provided for @guideLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk yüklenemedi.'**
  String get guideLoadErrorTitle;

  /// No description provided for @guideBackToGuides.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklara dön'**
  String get guideBackToGuides;

  /// No description provided for @guideSessionProgress.
  ///
  /// In tr, this message translates to:
  /// **'{index}/{total}'**
  String guideSessionProgress(int index, int total);

  /// No description provided for @guideSessionProgressSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Adım {index} / {total}'**
  String guideSessionProgressSemantics(int index, int total);

  /// No description provided for @guideReadEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Okumak için'**
  String get guideReadEyebrow;

  /// No description provided for @guideTogetherEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get guideTogetherEyebrow;

  /// No description provided for @guideAnswerEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Sadece senin cevabın'**
  String get guideAnswerEyebrow;

  /// No description provided for @guideNext.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get guideNext;

  /// No description provided for @guideFinish.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get guideFinish;

  /// No description provided for @guideTimerStart.
  ///
  /// In tr, this message translates to:
  /// **'Süreyi başlat'**
  String get guideTimerStart;

  /// No description provided for @guideTimerPause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get guideTimerPause;

  /// No description provided for @guideTimerResume.
  ///
  /// In tr, this message translates to:
  /// **'Sürdür'**
  String get guideTimerResume;

  /// No description provided for @guideTimerDone.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get guideTimerDone;

  /// No description provided for @guideTimerSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre {time}'**
  String guideTimerSemantics(String time);

  /// No description provided for @guideSealedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın <i>mühürlendi.</i>'**
  String get guideSealedTitle;

  /// No description provided for @guideSealedBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplayınca ikiniz de görürsünüz. Bu arada devam edebilirsin.'**
  String guideSealedBody(String name);

  /// No description provided for @guideReadyTitle.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de <i>cevapladınız.</i>'**
  String get guideReadyTitle;

  /// No description provided for @guideReadyBody.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunuzda cevapları birlikte açabilirsiniz.'**
  String get guideReadyBody;

  /// No description provided for @guideReveal.
  ///
  /// In tr, this message translates to:
  /// **'Cevapları aç'**
  String get guideReveal;

  /// No description provided for @guideSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get guideSave;

  /// No description provided for @guideSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi'**
  String get guideSaved;

  /// No description provided for @guideDoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte <i>tamamladınız.</i>'**
  String get guideDoneTitle;

  /// No description provided for @guideDoneBody.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} cevap birlikte açıldı. Kaydettikleriniz Biz\'de sizi bekliyor.}}'**
  String guideDoneBody(int count);

  /// No description provided for @guideWaitingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senin kısmın <i>tamam.</i>'**
  String get guideWaitingTitle;

  /// No description provided for @guideWaitingBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} bitirince cevaplar ikiniz için açılır.'**
  String guideWaitingBody(String name);

  /// No description provided for @guidePartnerProgress.
  ///
  /// In tr, this message translates to:
  /// **'{name} · {done}/{total}'**
  String guidePartnerProgress(String name, int done, int total);

  /// No description provided for @guideBackToPlay.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet\'e dön'**
  String get guideBackToPlay;

  /// No description provided for @guideAnswersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız'**
  String get guideAnswersTitle;

  /// No description provided for @themesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get themesTitle;

  /// No description provided for @themesLead.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz bir konu seçip oyunlarla ve yolculuklarla yakından bakabilirsiniz. Yıldızlar, birlikte ne kadar yol aldığınızı gösterir; bir not değildir.'**
  String get themesLead;

  /// No description provided for @themesLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konular yüklenemedi.'**
  String get themesLoadErrorTitle;

  /// No description provided for @themePlayAsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuyu nasıl oynamak istersiniz?'**
  String get themePlayAsTitle;

  /// No description provided for @themeFullRound.
  ///
  /// In tr, this message translates to:
  /// **'Tam tur'**
  String get themeFullRound;

  /// No description provided for @themeShortRound.
  ///
  /// In tr, this message translates to:
  /// **'Kısa tur'**
  String get themeShortRound;

  /// No description provided for @themeGuidesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konunun yolculukları'**
  String get themeGuidesTitle;

  /// No description provided for @themeLockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konu Atcha+\'ta.'**
  String get themeLockedTitle;

  /// No description provided for @themeLockedBody.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ile tüm konular, oyunlar ve yolculuklar ikinize açılır.'**
  String get themeLockedBody;

  /// No description provided for @themeNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konu artık yok.'**
  String get themeNotFoundTitle;

  /// No description provided for @gameLimitTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük bu kadar.'**
  String get gameLimitTitle;

  /// No description provided for @ideasFeaturedEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta için'**
  String get ideasFeaturedEyebrow;

  /// No description provided for @ideasShortShelf.
  ///
  /// In tr, this message translates to:
  /// **'Kısa ve keyifli'**
  String get ideasShortShelf;

  /// No description provided for @ideasShortShelfSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir saatten kısa'**
  String get ideasShortShelfSubtitle;

  /// No description provided for @ideasSavedShelf.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettikleriniz'**
  String get ideasSavedShelf;

  /// No description provided for @ideasAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm fikirler'**
  String get ideasAllTitle;

  /// No description provided for @ideasResultCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} fikir}}'**
  String ideasResultCount(int count);

  /// No description provided for @ideasMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String ideasMinutes(int count);

  /// No description provided for @ideasHours.
  ///
  /// In tr, this message translates to:
  /// **'{count} sa'**
  String ideasHours(int count);

  /// No description provided for @ideasBudgetFree.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get ideasBudgetFree;

  /// No description provided for @ideasBudgetLow.
  ///
  /// In tr, this message translates to:
  /// **'Düşük bütçe'**
  String get ideasBudgetLow;

  /// No description provided for @ideasBudgetMid.
  ///
  /// In tr, this message translates to:
  /// **'Orta bütçe'**
  String get ideasBudgetMid;

  /// No description provided for @ideasLockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Atcha+ ile {count} fikir daha}}'**
  String ideasLockedTitle(int count);

  /// No description provided for @ideasLockedBody.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu kaçamaklarından evde sürprizlere.'**
  String get ideasLockedBody;

  /// No description provided for @ideasSaveSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet: {title}'**
  String ideasSaveSemantics(String title);

  /// No description provided for @ideasUnsaveSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi: {title}. Kaldırmak için dokun.'**
  String ideasUnsaveSemantics(String title);

  /// No description provided for @ideasFiltersLabel.
  ///
  /// In tr, this message translates to:
  /// **'Filtreler'**
  String get ideasFiltersLabel;

  /// No description provided for @askFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} için'**
  String askFor(String name);

  /// No description provided for @askFormatLabel.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl cevaplasınız?'**
  String get askFormatLabel;

  /// No description provided for @askLockedSample.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte yaşlandığımızı düşününce aklına ilk ne geliyor?'**
  String get askLockedSample;

  /// No description provided for @askAskedByYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen sordun'**
  String get askAskedByYou;

  /// No description provided for @askAskedByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} sordu'**
  String askAskedByPartner(String name);

  /// No description provided for @askSoloLead.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katılınca sorular ikinizin arasında gidip gelir.'**
  String get askSoloLead;

  /// No description provided for @memoriesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişiniz'**
  String get memoriesTitle;

  /// No description provided for @memoriesCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} anı}}'**
  String memoriesCount(int count);

  /// No description provided for @memoriesPhotoCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} fotoğraf}}'**
  String memoriesPhotoCount(int count);

  /// No description provided for @memoriesOnlyYou.
  ///
  /// In tr, this message translates to:
  /// **'Sadece ikinize görünür'**
  String get memoriesOnlyYou;

  /// No description provided for @memoriesAdd.
  ///
  /// In tr, this message translates to:
  /// **'Anı ekle'**
  String get memoriesAdd;

  /// No description provided for @memoriesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk anınızı birlikte saklamak ister misiniz?'**
  String get memoriesEmptyTitle;

  /// No description provided for @memoriesEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir fotoğraf, birkaç satır, küçük bir gün. Buraya koyduğunuz her şey yalnızca ikinize görünür.'**
  String get memoriesEmptyBody;

  /// No description provided for @memoriesEmptyAction.
  ///
  /// In tr, this message translates to:
  /// **'İlk anıyı ekle'**
  String get memoriesEmptyAction;

  /// No description provided for @memoriesLoadErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Anılar yüklenemedi.'**
  String get memoriesLoadErrorTitle;

  /// No description provided for @memoriesTileLabel.
  ///
  /// In tr, this message translates to:
  /// **'{title}, {date}'**
  String memoriesTileLabel(String title, String date);

  /// No description provided for @memoryViewerCounter.
  ///
  /// In tr, this message translates to:
  /// **'{index} / {total}'**
  String memoryViewerCounter(int index, int total);

  /// No description provided for @memoryViewerPhotoLabel.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf {index}, toplam {total}'**
  String memoryViewerPhotoLabel(int index, int total);

  /// No description provided for @memoryStorySignature.
  ///
  /// In tr, this message translates to:
  /// **'— {name}'**
  String memoryStorySignature(String name);

  /// No description provided for @memoryOpenPhotos.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafları tam ekran aç'**
  String get memoryOpenPhotos;

  /// No description provided for @usSinceDate.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihinden beri'**
  String usSinceDate(String date);

  /// No description provided for @usUpcomingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan'**
  String get usUpcomingTitle;

  /// No description provided for @usDatesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Unutulmaması gereken günler'**
  String get usDatesEmptyTitle;

  /// No description provided for @usDatesEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Doğum günleri, yıldönümünüz ve size özel günler burada durabilir; yaklaştıkça öne çıkarlar.'**
  String get usDatesEmptyBody;

  /// No description provided for @usDatesEmptyAction.
  ///
  /// In tr, this message translates to:
  /// **'Tarih ekle'**
  String get usDatesEmptyAction;

  /// No description provided for @usDateAdd.
  ///
  /// In tr, this message translates to:
  /// **'Yeni tarih'**
  String get usDateAdd;

  /// No description provided for @usCountdownDays.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{gün sonra}}'**
  String usCountdownDays(int count);

  /// No description provided for @usCountdownMonths.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{ay sonra}}'**
  String usCountdownMonths(int count);

  /// No description provided for @usCountdownSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{title}, {date}, {distance}'**
  String usCountdownSemantics(String title, String date, String distance);

  /// No description provided for @usMemoriesEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk anınız burada duracak'**
  String get usMemoriesEmptyTitle;

  /// No description provided for @usMemoriesEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir fotoğraf, bir yer, bir cümle. Biriktirdikleriniz yalnızca ikinize görünür.'**
  String get usMemoriesEmptyBody;

  /// No description provided for @usInsightsAnsweredLabel.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{soruyu birlikte cevapladınız}}'**
  String usInsightsAnsweredLabel(int count);

  /// No description provided for @usInsightsEarly.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç soru daha cevapladığınızda burada sizi anlatan küçük notlar belirecek.'**
  String get usInsightsEarly;

  /// No description provided for @timelineGuide.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get timelineGuide;

  /// No description provided for @timelineAsk.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorunuz'**
  String get timelineAsk;

  /// No description provided for @insightsMonthDays.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Bu ayın ilk ortak cevabı sizi bekliyor.} other{Bu ay {count} gün ikiniz de cevap verdiniz.}}'**
  String insightsMonthDays(int count);

  /// No description provided for @insightsThemesThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay en çok {pack} hakkında konuştunuz.'**
  String insightsThemesThisMonth(String pack);

  /// No description provided for @insightsLearnedSentence.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Birbiriniz hakkında {count} yeni şey öğrendiniz.}}'**
  String insightsLearnedSentence(int count);

  /// No description provided for @savedUnsave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenlerden çıkar'**
  String get savedUnsave;

  /// No description provided for @savedRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenlerden çıkarıldı.'**
  String get savedRemoved;

  /// No description provided for @savedUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get savedUndo;

  /// No description provided for @savedCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} cevap}}'**
  String savedCount(int count);

  /// No description provided for @savedOpen.
  ///
  /// In tr, this message translates to:
  /// **'Cevapları aç'**
  String get savedOpen;

  /// No description provided for @datesAnniversaryHint.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç tarihi Ayarlar\'da'**
  String get datesAnniversaryHint;

  /// No description provided for @datesDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{gün kaldı}}'**
  String datesDaysLeft(int count);

  /// No description provided for @datesFieldKind.
  ///
  /// In tr, this message translates to:
  /// **'Ne günü?'**
  String get datesFieldKind;

  /// No description provided for @datesLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get datesLater;

  /// No description provided for @datesNextUp.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki gün'**
  String get datesNextUp;

  /// No description provided for @datesPastSection.
  ///
  /// In tr, this message translates to:
  /// **'Geçenler'**
  String get datesPastSection;

  /// No description provided for @datesRecurringHint.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıysa yalnızca bir kez hatırlanır.'**
  String get datesRecurringHint;

  /// No description provided for @datesThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay'**
  String get datesThisMonth;

  /// No description provided for @datesTodayCheer.
  ///
  /// In tr, this message translates to:
  /// **'Bugün sizin gününüz.'**
  String get datesTodayCheer;

  /// No description provided for @datesYearCount.
  ///
  /// In tr, this message translates to:
  /// **'{count}. yıl'**
  String datesYearCount(int count);

  /// No description provided for @welcomePage.
  ///
  /// In tr, this message translates to:
  /// **'Hikâye {page}/{total}'**
  String welcomePage(int page, int total);

  /// No description provided for @lockedWaitEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Beklerken'**
  String get lockedWaitEyebrow;

  /// No description provided for @lockedWaitPlayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte bir oyun'**
  String get lockedWaitPlayTitle;

  /// No description provided for @lockedWaitPlayBody.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir tur başlat; sırası gelince o da oynar.'**
  String get lockedWaitPlayBody;

  /// No description provided for @lockedWaitMemoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir anı ekle'**
  String get lockedWaitMemoryTitle;

  /// No description provided for @lockedWaitMemoryBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünden bir fotoğraf ikinizin hikâyesinde kalsın.'**
  String get lockedWaitMemoryBody;

  /// No description provided for @premiumForBoth.
  ///
  /// In tr, this message translates to:
  /// **'Tek üyelik, ikiniz için.'**
  String get premiumForBoth;

  /// No description provided for @premiumForBothDetail.
  ///
  /// In tr, this message translates to:
  /// **'{name} için ayrıca ödeme yok.'**
  String premiumForBothDetail(String name);

  /// No description provided for @premiumForBothSolo.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin bağlandığında onun için de açılır.'**
  String get premiumForBothSolo;

  /// No description provided for @premiumFeaturesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ile'**
  String get premiumFeaturesTitle;

  /// No description provided for @premiumFeatIdeas.
  ///
  /// In tr, this message translates to:
  /// **'Tüm buluşma fikirleri'**
  String get premiumFeatIdeas;

  /// No description provided for @premiumFeatIdeasDetail.
  ///
  /// In tr, this message translates to:
  /// **'Evde, dışarıda ya da uzaktan'**
  String get premiumFeatIdeasDetail;

  /// No description provided for @premiumMonthlyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Her ay yenilenir'**
  String get premiumMonthlyDetail;

  /// No description provided for @premiumYearlyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Yılda bir kez yenilenir'**
  String get premiumYearlyDetail;

  /// No description provided for @premiumPendingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Onay bekleniyor'**
  String get premiumPendingTitle;

  /// No description provided for @premiumErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Satın alım tamamlanmadı'**
  String get premiumErrorTitle;

  /// No description provided for @premiumRestoreTitle.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik bulunamadı'**
  String get premiumRestoreTitle;

  /// No description provided for @premiumSuccessEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldiniz'**
  String get premiumSuccessEyebrow;

  /// No description provided for @premiumActiveUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'İkinize açık olanlar'**
  String get premiumActiveUnlocked;

  /// No description provided for @premiumActiveManagedBy.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği {name} yönetiyor.'**
  String premiumActiveManagedBy(String name);

  /// No description provided for @settingsHeaderEdit.
  ///
  /// In tr, this message translates to:
  /// **'Profilini düzenle'**
  String get settingsHeaderEdit;

  /// No description provided for @settingsCoupleNames.
  ///
  /// In tr, this message translates to:
  /// **'{you} ve {partner}'**
  String settingsCoupleNames(String you, String partner);

  /// No description provided for @settingsSectionRelationship.
  ///
  /// In tr, this message translates to:
  /// **'İlişkiniz'**
  String get settingsSectionRelationship;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get settingsSectionAccount;

  /// No description provided for @settingsNotifSummaryAsk.
  ///
  /// In tr, this message translates to:
  /// **'İzin bekliyor'**
  String get settingsNotifSummaryAsk;

  /// No description provided for @settingsFlirtyExplain.
  ///
  /// In tr, this message translates to:
  /// **'Seçimin gizli kalır. Biriniz kapatırsa flörtöz sorular ikiniz için de durur.'**
  String get settingsFlirtyExplain;

  /// No description provided for @settingsFlirtyYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get settingsFlirtyYou;

  /// No description provided for @settingsFlirtyStateOn.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsFlirtyStateOn;

  /// No description provided for @settingsFlirtyStateOff.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get settingsFlirtyStateOff;

  /// No description provided for @settingsFlirtyStateHidden.
  ///
  /// In tr, this message translates to:
  /// **'Gizli'**
  String get settingsFlirtyStateHidden;

  /// No description provided for @settingsLicenses.
  ///
  /// In tr, this message translates to:
  /// **'Lisanslar ve teşekkürler'**
  String get settingsLicenses;

  /// No description provided for @settingsLicensesDetail.
  ///
  /// In tr, this message translates to:
  /// **'Yazı tipleri, çizimler ve açık kaynak'**
  String get settingsLicensesDetail;

  /// No description provided for @settingsPremiumTeaser.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet\'in tamamı, tüm oyunlar ve yolculuklar'**
  String get settingsPremiumTeaser;

  /// No description provided for @settingsPremiumActiveDetail.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için açık'**
  String get settingsPremiumActiveDetail;

  /// No description provided for @profileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profilin'**
  String get profileTitle;

  /// No description provided for @profileAddPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get profileAddPhoto;

  /// No description provided for @profileChangePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get profileChangePhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get profileRemovePhoto;

  /// No description provided for @profilePhotoPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafını yalnızca {name} görür.'**
  String profilePhotoPrivacy(String name);

  /// No description provided for @profilePhotoPrivacySolo.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafını yalnızca partnerin görecek.'**
  String get profilePhotoPrivacySolo;

  /// No description provided for @profilePhotoClean.
  ///
  /// In tr, this message translates to:
  /// **'Konum ve diğer gizli bilgiler yüklemeden önce fotoğraftan silinir.'**
  String get profilePhotoClean;

  /// No description provided for @profileUploading.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf yükleniyor…'**
  String get profileUploading;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafın güncellendi.'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoRemoved.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafın kaldırıldı.'**
  String get profilePhotoRemoved;

  /// No description provided for @profilePhotoDenied.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflarına erişim izni yok. Telefonunun ayarlarından Atcha HS için izin verebilirsin.'**
  String get profilePhotoDenied;

  /// No description provided for @profilePhotoUnreadable.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf açılamadı. Başka bir tane dene.'**
  String get profilePhotoUnreadable;

  /// No description provided for @profilePhotoTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf çok büyük. Daha küçük bir tane dene.'**
  String get profilePhotoTooLarge;

  /// No description provided for @profileRemoveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafın kaldırılsın mı?'**
  String get profileRemoveTitle;

  /// No description provided for @profileRemoveBody.
  ///
  /// In tr, this message translates to:
  /// **'Yerine adının baş harfi görünür.'**
  String get profileRemoveBody;

  /// No description provided for @profileRemoveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get profileRemoveConfirm;

  /// No description provided for @profilePhotoLabel.
  ///
  /// In tr, this message translates to:
  /// **'Profil fotoğrafın'**
  String get profilePhotoLabel;

  /// No description provided for @profileEditPhotoLabel.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafını düzenle'**
  String get profileEditPhotoLabel;

  /// No description provided for @profileSectionAbout.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get profileSectionAbout;

  /// No description provided for @notifLead.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca ikiniz için anlamlı olanlar. Gerisi sessiz kalır.'**
  String get notifLead;

  /// No description provided for @notifGrantedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefonda açık'**
  String get notifGrantedTitle;

  /// No description provided for @notifGrantedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Hangilerinin geleceğini aşağıdan seç.'**
  String get notifGrantedDetail;

  /// No description provided for @notifDeniedNote.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda izin verene kadar bu seçimler beklemede kalır.'**
  String get notifDeniedNote;

  /// No description provided for @pushPromptEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı'**
  String get pushPromptEyebrow;

  /// No description provided for @connectedNextEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi sizi bekleyenler'**
  String get connectedNextEyebrow;

  /// No description provided for @connectedNextDaily.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün sorusu ikinizi bekliyor'**
  String get connectedNextDaily;

  /// No description provided for @connectedNextPlay.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte oynayacağınız oyunlar açıldı'**
  String get connectedNextPlay;

  /// No description provided for @connectedNextUs.
  ///
  /// In tr, this message translates to:
  /// **'Anılarınız ve önemli günleriniz Biz\'de birikecek'**
  String get connectedNextUs;

  /// No description provided for @settingsSectionAppearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsSectionAppearance;

  /// No description provided for @settingsThemeRed.
  ///
  /// In tr, this message translates to:
  /// **'Bordo'**
  String get settingsThemeRed;

  /// No description provided for @settingsThemeRedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Gece şarabı, gül ve fildişi'**
  String get settingsThemeRedDetail;

  /// No description provided for @settingsThemeYellow.
  ///
  /// In tr, this message translates to:
  /// **'Güneş'**
  String get settingsThemeYellow;

  /// No description provided for @settingsThemeYellowDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bal, şeftali ve krem'**
  String get settingsThemeYellowDetail;

  /// No description provided for @settingsThemeNote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bu cihazda değişir.'**
  String get settingsThemeNote;

  /// No description provided for @legalPrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get legalPrivacy;

  /// No description provided for @legalTerms.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşulları'**
  String get legalTerms;

  /// No description provided for @connectedSharedSpace.
  ///
  /// In tr, this message translates to:
  /// **'Artık aynı alandasınız.'**
  String get connectedSharedSpace;

  /// No description provided for @authServerFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kodu şu anda gönderemedik. Birkaç dakika sonra tekrar deneyebilirsiniz.'**
  String get authServerFailed;

  /// No description provided for @gameStartMixed.
  ///
  /// In tr, this message translates to:
  /// **'Karışık başla'**
  String get gameStartMixed;

  /// No description provided for @gameStartWithTheme.
  ///
  /// In tr, this message translates to:
  /// **'Başla · {theme}'**
  String gameStartWithTheme(String theme);

  /// No description provided for @gameThemeOptional.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get gameThemeOptional;

  /// No description provided for @premiumPrivateBeta.
  ///
  /// In tr, this message translates to:
  /// **'Özel beta erişimi'**
  String get premiumPrivateBeta;

  /// No description provided for @navExplore.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet'**
  String get navExplore;

  /// No description provided for @navDiscuss.
  ///
  /// In tr, this message translates to:
  /// **'Konuş'**
  String get navDiscuss;

  /// No description provided for @navTimeline.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get navTimeline;

  /// No description provided for @reactionChipSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{emoji}, {count} tepki: {who}'**
  String reactionChipSemantics(String emoji, int count, String who);

  /// No description provided for @reactionAdd.
  ///
  /// In tr, this message translates to:
  /// **'Tepki ekle'**
  String get reactionAdd;

  /// No description provided for @reactionPickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir tepki seç'**
  String get reactionPickerTitle;

  /// No description provided for @reactionTypeHint.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir emoji yaz'**
  String get reactionTypeHint;

  /// No description provided for @reactionGroupLove.
  ///
  /// In tr, this message translates to:
  /// **'Sevgi'**
  String get reactionGroupLove;

  /// No description provided for @reactionGroupLaugh.
  ///
  /// In tr, this message translates to:
  /// **'Kahkaha'**
  String get reactionGroupLaugh;

  /// No description provided for @reactionGroupFeel.
  ///
  /// In tr, this message translates to:
  /// **'Duygular'**
  String get reactionGroupFeel;

  /// No description provided for @reactionGroupThink.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceli'**
  String get reactionGroupThink;

  /// No description provided for @reactionGroupHands.
  ///
  /// In tr, this message translates to:
  /// **'Eller'**
  String get reactionGroupHands;

  /// No description provided for @reactionGroupParty.
  ///
  /// In tr, this message translates to:
  /// **'Kutlama'**
  String get reactionGroupParty;

  /// No description provided for @reactionGroupThings.
  ///
  /// In tr, this message translates to:
  /// **'Küçük şeyler'**
  String get reactionGroupThings;

  /// No description provided for @discussNotFoundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuşma artık burada değil'**
  String get discussNotFoundTitle;

  /// No description provided for @discussNotFoundBody.
  ///
  /// In tr, this message translates to:
  /// **'Kaldırılmış ya da artık ikinizin alanında olmayabilir.'**
  String get discussNotFoundBody;

  /// No description provided for @discussAnswerFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce sen cevapla. Sonra ikinizin cevabını ve konuşmanızı burada görürsün.'**
  String get discussAnswerFirst;

  /// No description provided for @discussAnswerAction.
  ///
  /// In tr, this message translates to:
  /// **'Cevapla'**
  String get discussAnswerAction;

  /// No description provided for @discussKindDaily.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu'**
  String get discussKindDaily;

  /// No description provided for @discussKindCustom.
  ///
  /// In tr, this message translates to:
  /// **'Sizin sorunuz'**
  String get discussKindCustom;

  /// No description provided for @discussKindGuide.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get discussKindGuide;

  /// No description provided for @discussKindQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Quiz'**
  String get discussKindQuiz;

  /// No description provided for @discussKindGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get discussKindGame;

  /// No description provided for @discussPartnerPending.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz cevaplamadı'**
  String discussPartnerPending(String name);

  /// No description provided for @discussPartnerPendingShort.
  ///
  /// In tr, this message translates to:
  /// **'bekleniyor'**
  String get discussPartnerPendingShort;

  /// No description provided for @discussSame.
  ///
  /// In tr, this message translates to:
  /// **'Aynı şeyi seçtiniz'**
  String get discussSame;

  /// No description provided for @discussDifferent.
  ///
  /// In tr, this message translates to:
  /// **'Farklı seçtiniz'**
  String get discussDifferent;

  /// No description provided for @discussThreadEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kimse yazmadı. İlk sözü siz söylemek ister misiniz?'**
  String get discussThreadEmpty;

  /// No description provided for @discussToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get discussToday;

  /// No description provided for @discussYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get discussYesterday;

  /// No description provided for @discussThreadLabel.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma'**
  String get discussThreadLabel;

  /// No description provided for @discussRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder'**
  String get discussRetry;

  /// No description provided for @discussFailedRetry.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilemedi · Tekrar dene'**
  String get discussFailedRetry;

  /// No description provided for @discussSending.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor…'**
  String get discussSending;

  /// No description provided for @discussSend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get discussSend;

  /// No description provided for @discussSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilenler'**
  String get discussSaved;

  /// No description provided for @discussSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte cevapladıklarınız ve üzerine konuştuklarınız.'**
  String get discussSubtitle;

  /// No description provided for @discussFilterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get discussFilterAll;

  /// No description provided for @discussFilterQuestions.
  ///
  /// In tr, this message translates to:
  /// **'Sorular'**
  String get discussFilterQuestions;

  /// No description provided for @discussFilterQuizzes.
  ///
  /// In tr, this message translates to:
  /// **'Quiz'**
  String get discussFilterQuizzes;

  /// No description provided for @discussFilterGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get discussFilterGames;

  /// No description provided for @discussEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Burada henüz bir şey yok'**
  String get discussEmptyTitle;

  /// No description provided for @discussEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün sorusunu cevaplayınca burada belirir; üzerine birlikte konuşabilirsiniz.'**
  String get discussEmptyBody;

  /// No description provided for @discussEmptyFilteredBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu türden cevapladığınız bir şey henüz yok.'**
  String get discussEmptyFilteredBody;

  /// No description provided for @discussMessageCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} mesaj'**
  String discussMessageCount(int count);

  /// No description provided for @todayQuizLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün Quiz\'i'**
  String get todayQuizLabel;

  /// No description provided for @todayGameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün Oyunu'**
  String get todayGameLabel;

  /// No description provided for @todayRoundWaiting.
  ///
  /// In tr, this message translates to:
  /// **'{name} bekleniyor'**
  String todayRoundWaiting(String name);

  /// No description provided for @todayRoundDone.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçlar açık'**
  String get todayRoundDone;

  /// No description provided for @todayRoundNeedsPartner.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katılınca her gün bir quiz ve bir oyun burada sizi bekler.'**
  String get todayRoundNeedsPartner;

  /// No description provided for @todayRoundNone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için hazırlanamadı. Keşfet\'te başka şeyler var.'**
  String get todayRoundNone;

  /// No description provided for @introSideBySide.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de kendiniz için cevaplarsınız; sonunda yan yana görürsünüz.'**
  String get introSideBySide;

  /// No description provided for @exploreQuizzesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Quiz\'ler'**
  String get exploreQuizzesTitle;

  /// No description provided for @exploreQuizzesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Her biri beş soru. Sonunda cevaplarınızı yan yana görürsünüz.'**
  String get exploreQuizzesSubtitle;

  /// No description provided for @exploreGamesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get exploreGamesTitle;

  /// No description provided for @exploreGamesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı seçimler. Bakalım aynı tarafta mısınız?'**
  String get exploreGamesSubtitle;

  /// No description provided for @bizPremiumTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+'**
  String get bizPremiumTitle;

  /// No description provided for @bizPremiumActive.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için açık.'**
  String get bizPremiumActive;

  /// No description provided for @bizPremiumUpsell.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet\'in tamamı, tüm yolculuklar.'**
  String get bizPremiumUpsell;

  /// No description provided for @todayQuestionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Günün Sorusu'**
  String get todayQuestionLabel;

  /// No description provided for @roundPrevious.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get roundPrevious;

  /// No description provided for @roundSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get roundSkip;

  /// No description provided for @roundFinish.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get roundFinish;

  /// No description provided for @roundSkippedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Boş bıraktığın sorular var'**
  String get roundSkippedTitle;

  /// No description provided for @roundSkippedBody.
  ///
  /// In tr, this message translates to:
  /// **'{count} soruyu boş bıraktın. Yine de bitirelim mi?'**
  String roundSkippedBody(int count);

  /// No description provided for @roundReturn.
  ///
  /// In tr, this message translates to:
  /// **'Geri dön'**
  String get roundReturn;

  /// No description provided for @memoryConversation.
  ///
  /// In tr, this message translates to:
  /// **'Bu anı üzerine konuşmak'**
  String get memoryConversation;

  /// No description provided for @settingsNotifMessages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get settingsNotifMessages;

  /// No description provided for @settingsNotifMemories.
  ///
  /// In tr, this message translates to:
  /// **'Anılar'**
  String get settingsNotifMemories;

  /// No description provided for @settingsNotifReactions.
  ///
  /// In tr, this message translates to:
  /// **'Tepkiler'**
  String get settingsNotifReactions;

  /// No description provided for @discussOlderMessages.
  ///
  /// In tr, this message translates to:
  /// **'Önceki mesajlar'**
  String get discussOlderMessages;

  /// No description provided for @memoriesOlder.
  ///
  /// In tr, this message translates to:
  /// **'Önceki anılar'**
  String get memoriesOlder;

  /// No description provided for @messageComposerHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir şey yaz…'**
  String get messageComposerHint;

  /// No description provided for @todayQuizInvitation.
  ///
  /// In tr, this message translates to:
  /// **'{topic} · Küçük keşifler'**
  String todayQuizInvitation(String topic);

  /// No description provided for @todayGameInvitation.
  ///
  /// In tr, this message translates to:
  /// **'{topic} · İçinden geleni seç'**
  String todayGameInvitation(String topic);

  /// No description provided for @settingsNotifReminderHour.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma saati'**
  String get settingsNotifReminderHour;

  /// No description provided for @settingsNotifReminderAt.
  ///
  /// In tr, this message translates to:
  /// **'{hour}.00'**
  String settingsNotifReminderAt(String hour);

  /// No description provided for @waitingRoomTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senin tarafın tamam'**
  String get waitingRoomTitle;

  /// No description provided for @waitingRoomBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} katılınca cevaplarınız birlikte açılacak. Bu arada:'**
  String waitingRoomBody(String name);

  /// No description provided for @waitingRoomBodyAnonymous.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin katılınca cevaplarınız birlikte açılacak. Bu arada:'**
  String get waitingRoomBodyAnonymous;

  /// No description provided for @waitingRoomAnswerFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce bugünün sorusuna kendi cevabını bırak; partnerin gelince ikinizinki birlikte açılır.'**
  String get waitingRoomAnswerFirst;

  /// No description provided for @waitingRoomShare.
  ///
  /// In tr, this message translates to:
  /// **'Davetini paylaş'**
  String get waitingRoomShare;

  /// No description provided for @waitingRoomIdea.
  ///
  /// In tr, this message translates to:
  /// **'Bir buluşma fikri kaydet'**
  String get waitingRoomIdea;

  /// No description provided for @waitingRoomDate.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç tarihinizi ya da özel bir günü ekle'**
  String get waitingRoomDate;

  /// No description provided for @dailySkip.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir soru'**
  String get dailySkip;

  /// No description provided for @dailySkipTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruyu geçelim mi?'**
  String get dailySkipTitle;

  /// No description provided for @dailySkipBody.
  ///
  /// In tr, this message translates to:
  /// **'Yerine yeni bir soru gelir; ikiniz de onu görürsünüz. Günde bir soru geçebilirsiniz.'**
  String get dailySkipBody;

  /// No description provided for @dailySkipAnother.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir soru göster'**
  String get dailySkipAnother;

  /// No description provided for @dailySkipNotForUs.
  ///
  /// In tr, this message translates to:
  /// **'Bize göre değil'**
  String get dailySkipNotForUs;

  /// No description provided for @dailySkipNotForUsDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru size bir daha gelmez; içerik ekibimiz de bunu görür.'**
  String get dailySkipNotForUsDetail;

  /// No description provided for @failureAlreadyAnswered.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruya cevap verildi, artık geçilemez.'**
  String get failureAlreadyAnswered;

  /// No description provided for @failureSkipLimit.
  ///
  /// In tr, this message translates to:
  /// **'Bugün bir soruyu zaten geçtiniz. Yarın yeni bir soru gelecek.'**
  String get failureSkipLimit;

  /// No description provided for @failureNotToday.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru artık bugünün sorusu değil. Sayfayı yenileyin.'**
  String get failureNotToday;

  /// No description provided for @failureQuestionChanged.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün sorusu az önce değişti. Geri dönüp yeni soruya bakabilirsin.'**
  String get failureQuestionChanged;

  /// No description provided for @whyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru neden burada?'**
  String get whyTitle;

  /// No description provided for @whyConstructBody.
  ///
  /// In tr, this message translates to:
  /// **'{construct, select, curiosity{Birbirinizi yeniden tanımak için küçük, merak uyandıran bir soru.} self_disclosure{Kendinden küçük bir parçayı paylaşmak; karşılıklı olduğunda yakınlığı besleyebilir.} responsiveness{Önemli olan cevabın kendisinden çok, nasıl karşılandığı: dinlenmek, anlaşılmak.} capitalization{Sevindiren bir şeyi birlikte büyütmek, iyi anları daha görünür kılar.} appreciation{Fark ettiğin küçük iyilikleri söze dökmek.} self_expansion{Yeni ve heyecan veren şeyleri birlikte hayal etmek ya da denemek.} empathic_accuracy{Aynı soruya verdiğiniz cevapları yan yana görüp nerede benzediğinizi, nerede ayrıldığınızı merak etmek. Amaç haklı çıkmak değil, birbirinizi daha iyi anlamak.} repair{Bir gerginlikten sonra yeniden yakınlaşmanın yollarını konuşmak.} shared_meaning{Hayallerinizi, ritüellerinizi ve sizi siz yapan şeyleri konuşmak.} family_boundaries{İki aile arasında ikinizin nasıl bir “biz” kurduğunu konuşmak.} play{Birlikte gülmek ve eğlenmek de ilişkinin bir parçası.} sexual_communication{Yakınlık hakkında rahat ve saygılı konuşabilmek.} other{Birbirinizi yeniden tanımak için küçük, merak uyandıran bir soru.}}'**
  String whyConstructBody(String construct);

  /// No description provided for @whyNoEvidence.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruyu bir araştırmaya bağlamadık; amacı sohbet ve keyif.'**
  String get whyNoEvidence;

  /// No description provided for @revealBridge.
  ///
  /// In tr, this message translates to:
  /// **'{followup, select, capitalize{İyi haberi büyüt: en güzel kısmı neydi?} validate{Çözmeden önce: ne anladığını bir cümleyle söyle.} curiosity{Bunu neden seçtiğini merak ediyor musun?} action{Bunu bu hafta küçük bir adıma çevirmek ister misiniz?} other{}}'**
  String revealBridge(String followup);

  /// No description provided for @microUnderstood.
  ///
  /// In tr, this message translates to:
  /// **'Seni anladım'**
  String get microUnderstood;

  /// No description provided for @microDidntKnow.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bilmiyordum'**
  String get microDidntKnow;

  /// No description provided for @microCurious.
  ///
  /// In tr, this message translates to:
  /// **'Daha çok merak ettim'**
  String get microCurious;

  /// No description provided for @microFeelsGood.
  ///
  /// In tr, this message translates to:
  /// **'İyi geldi'**
  String get microFeelsGood;

  /// No description provided for @microSent.
  ///
  /// In tr, this message translates to:
  /// **'Sohbete gönderildi'**
  String get microSent;

  /// No description provided for @settingsSafety.
  ///
  /// In tr, this message translates to:
  /// **'Destek ve güvenlik'**
  String get settingsSafety;

  /// No description provided for @safetyLead.
  ///
  /// In tr, this message translates to:
  /// **'Atcha HS bir terapi ya da danışmanlık hizmeti değildir. Sorular sohbet başlatmak içindir; ilişkinizi puanlamaz, teşhis koymaz.'**
  String get safetyLead;

  /// No description provided for @safetyProfessional.
  ///
  /// In tr, this message translates to:
  /// **'Sizi zorlayan konularda bir psikolog ya da çift danışmanıyla konuşmak iyi bir adım olabilir.'**
  String get safetyProfessional;

  /// No description provided for @premiumFreeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hep ücretsiz kalanlar'**
  String get premiumFreeTitle;

  /// No description provided for @premiumFreeList.
  ///
  /// In tr, this message translates to:
  /// **'Her gün Bugünün turu · Haftanın oyunu · Konuş ve bütün sohbetleriniz · Anılar ve fotoğraflar · Geçen yıl bugün · Önemli günler ve planlarınız · Bizim yılımız ve Zaman kapsülü · Kişiselleştirme, güvenlik ve hesap ayarları · Verilerini dışa aktarma'**
  String get premiumFreeList;

  /// No description provided for @premiumYearlyRenewal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {price}, yılda bir kez. Bugün başlarsan {date} tarihinde yenilenir; deneme süresi varsa ilk ödeme deneme bitince alınır.'**
  String premiumYearlyRenewal(String price, String date);

  /// No description provided for @premiumMonthlyRenewal.
  ///
  /// In tr, this message translates to:
  /// **'{price}, ayda bir kez. Bugün başlarsan {date} tarihinde yenilenir.'**
  String premiumMonthlyRenewal(String price, String date);

  /// No description provided for @ideasNoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şu an gösterilecek fikir yok.'**
  String get ideasNoneTitle;

  /// No description provided for @ideasNoneMessage.
  ///
  /// In tr, this message translates to:
  /// **'Fikirler birazdan burada olur. Biraz sonra tekrar bakabilirsiniz.'**
  String get ideasNoneMessage;

  /// No description provided for @ideasShelfError.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma fikirleri yüklenemedi.'**
  String get ideasShelfError;

  /// No description provided for @ideasShelfEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Şu an gösterilecek buluşma fikri yok.'**
  String get ideasShelfEmpty;

  /// No description provided for @planMake.
  ///
  /// In tr, this message translates to:
  /// **'Planlayın'**
  String get planMake;

  /// No description provided for @planOpen.
  ///
  /// In tr, this message translates to:
  /// **'Planınızı açın'**
  String get planOpen;

  /// No description provided for @planEditTitle.
  ///
  /// In tr, this message translates to:
  /// **'Planınız'**
  String get planEditTitle;

  /// No description provided for @planEditLead.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi isteğe bağlı. Bildiklerinizi ekleyin, gerisini sonra tamamlarsınız.'**
  String get planEditLead;

  /// No description provided for @planVenueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Mekân'**
  String get planVenueLabel;

  /// No description provided for @planVenueHint.
  ///
  /// In tr, this message translates to:
  /// **'Mekân ekle: bir kafe, bir park, evde…'**
  String get planVenueHint;

  /// No description provided for @planWhenLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman?'**
  String get planWhenLabel;

  /// No description provided for @planWhenDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get planWhenDate;

  /// No description provided for @planWhenThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get planWhenThisWeek;

  /// No description provided for @planWhenThisWeekend.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta sonu'**
  String get planWhenThisWeekend;

  /// No description provided for @planWhenNextWeek.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek hafta'**
  String get planWhenNextWeek;

  /// No description provided for @planDatePickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi gün?'**
  String get planDatePickerTitle;

  /// No description provided for @planPhotoLabel.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get planPhotoLabel;

  /// No description provided for @planPhotoAdd.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get planPhotoAdd;

  /// No description provided for @planPhotoReplace.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get planPhotoReplace;

  /// No description provided for @planPhotoRemove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get planPhotoRemove;

  /// No description provided for @planPhotoSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Planınızın fotoğrafı'**
  String get planPhotoSemantics;

  /// No description provided for @planRemindLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün önce hatırlat'**
  String get planRemindLabel;

  /// No description provided for @planBroadNote.
  ///
  /// In tr, this message translates to:
  /// **'Kesin günü seçtiğinizde bir gün önce hatırlatırız.'**
  String get planBroadNote;

  /// No description provided for @planSave.
  ///
  /// In tr, this message translates to:
  /// **'Planı kaydet'**
  String get planSave;

  /// No description provided for @planEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Planınız'**
  String get planEyebrow;

  /// No description provided for @planEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get planEdit;

  /// No description provided for @planNoDetails.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yalnızca kaydettiniz. İsterseniz bir gün, mekân ya da fotoğraf ekleyin.'**
  String get planNoDetails;

  /// No description provided for @planRemindOn.
  ///
  /// In tr, this message translates to:
  /// **'Bir gün önce hatırlatılacak'**
  String get planRemindOn;

  /// No description provided for @planRemindOff.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma kapalı'**
  String get planRemindOff;

  /// No description provided for @planPast.
  ///
  /// In tr, this message translates to:
  /// **'Bu planın zamanı geçti.'**
  String get planPast;

  /// No description provided for @planMissingNotice.
  ///
  /// In tr, this message translates to:
  /// **'Bu plan artık yok. Buluşma fikirlerine döndünüz.'**
  String get planMissingNotice;

  /// No description provided for @planForget.
  ///
  /// In tr, this message translates to:
  /// **'Planı kaldır'**
  String get planForget;

  /// No description provided for @planForgetConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Plan kaldırılsın mı?'**
  String get planForgetConfirmTitle;

  /// No description provided for @planForgetConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'Fikir kaydedilenlerden çıkar; eklediğiniz mekân, tarih ve fotoğraf silinir.'**
  String get planForgetConfirmBody;

  /// No description provided for @planShelfTitle.
  ///
  /// In tr, this message translates to:
  /// **'Planlarınız'**
  String get planShelfTitle;

  /// No description provided for @togetherKindQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Quiz'**
  String get togetherKindQuiz;

  /// No description provided for @togetherKindGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get togetherKindGame;

  /// No description provided for @togetherKindGuide.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get togetherKindGuide;

  /// No description provided for @togetherPartnerStarted.
  ///
  /// In tr, this message translates to:
  /// **'{name} başlattı · Sıra sende'**
  String togetherPartnerStarted(String name);

  /// No description provided for @togetherYouStarted.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığın yerden devam et'**
  String get togetherYouStarted;

  /// No description provided for @togetherPartnerNext.
  ///
  /// In tr, this message translates to:
  /// **'Sen bitirdin · {name} devam edecek'**
  String togetherPartnerNext(String name);

  /// No description provided for @togetherResultsReady.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açılmaya hazır'**
  String get togetherResultsReady;

  /// No description provided for @togetherSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{kind}: {title}. {status}'**
  String togetherSemantics(String kind, String title, String status);

  /// No description provided for @guideHowTitle.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl yapılıyor?'**
  String get guideHowTitle;

  /// No description provided for @guideHowAnswers.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Bir soruyu ikiniz de ayrı ayrı cevaplıyorsunuz.} other{{count} soruyu ikiniz de ayrı ayrı cevaplıyorsunuz.}} Cevaplar, ikiniz de yazınca birlikte açılır.'**
  String guideHowAnswers(int count);

  /// No description provided for @guideHowTogether.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Bir adımı birlikte yapıyorsunuz:} other{{count} adımı birlikte yapıyorsunuz:}} yan yana ya da aramada, konuşarak.'**
  String guideHowTogether(int count);

  /// No description provided for @guideHowTime.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {minutes} dakika kadar. İstediğiniz an ara verip sonra devam edebilirsiniz.'**
  String guideHowTime(int minutes);

  /// Konuş is the conversations tab name
  ///
  /// In tr, this message translates to:
  /// **'İkinizin de cevapları açılınca yolculuk tamamlanır ve Konuş\'ta kalır.'**
  String get guideHowDone;

  /// No description provided for @guideAnswerInstruction.
  ///
  /// In tr, this message translates to:
  /// **'Cevabını {name} şimdilik göremez; ikiniz de cevaplayınca birlikte açılır.'**
  String guideAnswerInstruction(String name);

  /// No description provided for @guidePartnerNotStarted.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz başlamadı'**
  String guidePartnerNotStarted(String name);

  /// No description provided for @guidePartnerAnswering.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplıyor · {done}/{total}'**
  String guidePartnerAnswering(String name, int done, int total);

  /// No description provided for @guidePartnerDone.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplarını bitirdi'**
  String guidePartnerDone(String name);

  /// No description provided for @discussUnreadSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Yeni mesaj var'**
  String get discussUnreadSemantics;

  /// No description provided for @premiumFeatToday.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet\'te sınırsız'**
  String get premiumFeatToday;

  /// No description provided for @premiumFeatTodayDetail.
  ///
  /// In tr, this message translates to:
  /// **'Tüm konular, oyunlar ve yolculuklar, istediğiniz kadar'**
  String get premiumFeatTodayDetail;

  /// No description provided for @premiumFeatExplore.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet\'in tamamı'**
  String get premiumFeatExplore;

  /// No description provided for @premiumFeatExploreDetail.
  ///
  /// In tr, this message translates to:
  /// **'Tüm oyunlar, quizler ve yolculuklar; kendi sorularınız ve özel paketler'**
  String get premiumFeatExploreDetail;

  /// No description provided for @premiumFeatNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Atcha+ içerikleri'**
  String get premiumFeatNew;

  /// No description provided for @premiumFeatNewDetail.
  ///
  /// In tr, this message translates to:
  /// **'Yeni konular ve yolculuklar geldikçe'**
  String get premiumFeatNewDetail;

  /// No description provided for @atchaPlus.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+'**
  String get atchaPlus;

  /// No description provided for @todayLockedStatus.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ ile açılır'**
  String get todayLockedStatus;

  /// No description provided for @todayLockedSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{title}. Atcha+ gerektirir. Atcha+\'ı görmek için dokun.'**
  String todayLockedSemantics(String title);

  /// No description provided for @todayFreeNote.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'ün hepsi her gün sizin. Keşfet\'in tamamı Atcha+ ile.'**
  String get todayFreeNote;

  /// No description provided for @exploreLockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet, Atcha+ ile açılıyor'**
  String get exploreLockedTitle;

  /// No description provided for @exploreLockedBody.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar, quizler, yolculuklar ve buluşma fikirleri Atcha+ ile ikinize açılır. Neler olduğuna buradan göz atabilirsiniz.'**
  String get exploreLockedBody;

  /// No description provided for @previewPaywallNote.
  ///
  /// In tr, this message translates to:
  /// **'Üç günlük tanışma erişiminiz {date} bitiyor. Ardından Bugün\'den biri açık kalır; Atcha+ ile her şey açık kalır.'**
  String previewPaywallNote(String date);

  /// No description provided for @previewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tanışma erişimi açık'**
  String get previewTitle;

  /// No description provided for @personalizationTitle.
  ///
  /// In tr, this message translates to:
  /// **'Size göre'**
  String get personalizationTitle;

  /// No description provided for @personalizationLead.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç küçük tercih. İkinizin seçimleri önerilere birlikte yön verir; başka konulara da yer kalır.'**
  String get personalizationLead;

  /// No description provided for @personalizationStage.
  ///
  /// In tr, this message translates to:
  /// **'İlişkinizin şu anı'**
  String get personalizationStage;

  /// No description provided for @personalizationOptional.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı; istediğinde değiştirebilirsin.'**
  String get personalizationOptional;

  /// No description provided for @stageDiscovering.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başladık'**
  String get stageDiscovering;

  /// No description provided for @stageEstablished.
  ///
  /// In tr, this message translates to:
  /// **'Uzun süredir birlikteyiz'**
  String get stageEstablished;

  /// No description provided for @stageCommitted.
  ///
  /// In tr, this message translates to:
  /// **'Nişanlıyız / evliyiz'**
  String get stageCommitted;

  /// No description provided for @stageLongDistance.
  ///
  /// In tr, this message translates to:
  /// **'Uzak mesafedeyiz'**
  String get stageLongDistance;

  /// No description provided for @personalizationTopics.
  ///
  /// In tr, this message translates to:
  /// **'Merak ettiğin konular'**
  String get personalizationTopics;

  /// No description provided for @personalizationTopicsNote.
  ///
  /// In tr, this message translates to:
  /// **'En fazla altı konu. Tercihlerin partnerine tek tek gösterilmez.'**
  String get personalizationTopicsNote;

  /// No description provided for @personalizationSaved.
  ///
  /// In tr, this message translates to:
  /// **'Tercihlerin kaydedildi.'**
  String get personalizationSaved;

  /// No description provided for @memoryResurfacingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçen yıl bugün'**
  String get memoryResurfacingTitle;

  /// No description provided for @memoryResurfacingLead.
  ///
  /// In tr, this message translates to:
  /// **'Önceki yıllardan, bugününüze denk gelen anılar.'**
  String get memoryResurfacingLead;

  /// No description provided for @reportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get reportTitle;

  /// No description provided for @reportLead.
  ///
  /// In tr, this message translates to:
  /// **'Bu bildirim eşinize gösterilmez ve ona bildirim gönderilmez. Acil yardım hattı değildir.'**
  String get reportLead;

  /// No description provided for @reportReason.
  ///
  /// In tr, this message translates to:
  /// **'Neden bildiriyorsunuz?'**
  String get reportReason;

  /// No description provided for @reportHarassment.
  ///
  /// In tr, this message translates to:
  /// **'Hakaret veya taciz'**
  String get reportHarassment;

  /// No description provided for @reportCoercion.
  ///
  /// In tr, this message translates to:
  /// **'Baskı veya tehdit'**
  String get reportCoercion;

  /// No description provided for @reportSexual.
  ///
  /// In tr, this message translates to:
  /// **'İstenmeyen cinsel içerik'**
  String get reportSexual;

  /// No description provided for @reportSpam.
  ///
  /// In tr, this message translates to:
  /// **'Spam'**
  String get reportSpam;

  /// No description provided for @reportOther.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir neden'**
  String get reportOther;

  /// No description provided for @reportDetail.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek istediğiniz bir şey var mı? (İsteğe bağlı)'**
  String get reportDetail;

  /// No description provided for @reportSubmit.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimi gönder'**
  String get reportSubmit;

  /// No description provided for @reportSent.
  ///
  /// In tr, this message translates to:
  /// **'Bildiriminiz alındı. Eşinize gösterilmeyecek.'**
  String get reportSent;

  /// No description provided for @legalAcceptanceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlamadan önce'**
  String get legalAcceptanceTitle;

  /// No description provided for @legalAcceptanceAdult.
  ///
  /// In tr, this message translates to:
  /// **'18 yaşındayım veya daha büyüğüm.'**
  String get legalAcceptanceAdult;

  /// No description provided for @legalAcceptanceTerms.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım Koşullarını kabul ediyorum.'**
  String get legalAcceptanceTerms;

  /// No description provided for @legalAcceptancePrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikasını okuyabilirsiniz. Bu onay pazarlama izni değildir.'**
  String get legalAcceptancePrivacy;

  /// No description provided for @legalAcceptanceContinue.
  ///
  /// In tr, this message translates to:
  /// **'Onayla ve devam et'**
  String get legalAcceptanceContinue;

  /// No description provided for @inboxTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get inboxTitle;

  /// No description provided for @inboxLead.
  ///
  /// In tr, this message translates to:
  /// **'Partnerinin son hareketleri ve sırası sende olanlar.'**
  String get inboxLead;

  /// No description provided for @inboxEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şu an bildirimin yok.'**
  String get inboxEmptyTitle;

  /// No description provided for @inboxEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin bir şey yazdığında, cevapladığında ya da seni dürttüğünde burada göreceksin.'**
  String get inboxEmptyBody;

  /// No description provided for @inboxLoadError.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler yüklenemedi.'**
  String get inboxLoadError;

  /// No description provided for @inboxMore.
  ///
  /// In tr, this message translates to:
  /// **'Daha eskileri göster'**
  String get inboxMore;

  /// No description provided for @inboxBell.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get inboxBell;

  /// No description provided for @inboxBellUnread.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler, {count} okunmamış'**
  String inboxBellUnread(int count);

  /// No description provided for @inboxUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu artık yok; ilgili bölümü açıyoruz.'**
  String get inboxUnavailable;

  /// No description provided for @inboxMessageOne.
  ///
  /// In tr, this message translates to:
  /// **'{name} sana yazdı'**
  String inboxMessageOne(String name);

  /// No description provided for @inboxMessageMany.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {count} yeni mesaj'**
  String inboxMessageMany(String name, int count);

  /// No description provided for @inboxMemoryMessage.
  ///
  /// In tr, this message translates to:
  /// **'{name} bir anınıza yorum yaptı'**
  String inboxMemoryMessage(String name);

  /// No description provided for @inboxMemoryAdded.
  ///
  /// In tr, this message translates to:
  /// **'{name} yeni bir anı ekledi'**
  String inboxMemoryAdded(String name);

  /// No description provided for @inboxAnswered.
  ///
  /// In tr, this message translates to:
  /// **'{name} günün sorusunu cevapladı'**
  String inboxAnswered(String name);

  /// No description provided for @inboxRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız birlikte açıldı'**
  String get inboxRevealed;

  /// No description provided for @inboxReacted.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevabına tepki verdi'**
  String inboxReacted(String name);

  /// No description provided for @inboxAsked.
  ///
  /// In tr, this message translates to:
  /// **'{name} sana bir soru sordu'**
  String inboxAsked(String name);

  /// No description provided for @inboxGameStarted.
  ///
  /// In tr, this message translates to:
  /// **'{name} bir oyuna başladı'**
  String inboxGameStarted(String name);

  /// No description provided for @inboxGameTurn.
  ///
  /// In tr, this message translates to:
  /// **'{name} turunu bitirdi · Sıra sende'**
  String inboxGameTurn(String name);

  /// No description provided for @inboxGameResults.
  ///
  /// In tr, this message translates to:
  /// **'Oyunun sonuçları açıldı'**
  String get inboxGameResults;

  /// No description provided for @inboxGuideStarted.
  ///
  /// In tr, this message translates to:
  /// **'{name} bir yolculuğa başladı'**
  String inboxGuideStarted(String name);

  /// No description provided for @inboxGuideTurn.
  ///
  /// In tr, this message translates to:
  /// **'{name} yolculuktaki adımlarını bitirdi · Sıra sende'**
  String inboxGuideTurn(String name);

  /// No description provided for @inboxGuideResults.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuktaki cevaplarınız açıldı'**
  String get inboxGuideResults;

  /// No description provided for @inboxNudge.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni dürttü'**
  String inboxNudge(String name);

  /// No description provided for @inboxJoined.
  ///
  /// In tr, this message translates to:
  /// **'{name} katıldı · Artık ikinizsiniz'**
  String inboxJoined(String name);

  /// No description provided for @inboxPremium.
  ///
  /// In tr, this message translates to:
  /// **'{name} Atcha+\'ı ikiniz için açtı'**
  String inboxPremium(String name);

  /// No description provided for @inboxPlan.
  ///
  /// In tr, this message translates to:
  /// **'Planınız yaklaşıyor'**
  String get inboxPlan;

  /// No description provided for @inboxDate.
  ///
  /// In tr, this message translates to:
  /// **'Önemli bir gününüz yaklaşıyor'**
  String get inboxDate;

  /// No description provided for @inboxOther.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir hareket var'**
  String get inboxOther;

  /// No description provided for @strengthenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?'**
  String get strengthenTitle;

  /// No description provided for @settingsTogetherDays.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile {days} gündür birliktesiniz.'**
  String settingsTogetherDays(String name, int days);

  /// No description provided for @settingsSectionLegal.
  ///
  /// In tr, this message translates to:
  /// **'Yasal'**
  String get settingsSectionLegal;

  /// No description provided for @settingsNotifEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimleri al'**
  String get settingsNotifEnabled;

  /// No description provided for @settingsNotifActivities.
  ///
  /// In tr, this message translates to:
  /// **'Etkinlikler'**
  String get settingsNotifActivities;

  /// No description provided for @settingsNotifPlans.
  ///
  /// In tr, this message translates to:
  /// **'Planlar ve önemli günler'**
  String get settingsNotifPlans;

  /// No description provided for @settingsUnlinkPartner.
  ///
  /// In tr, this message translates to:
  /// **'Partnerle bağlantıyı kaldır'**
  String get settingsUnlinkPartner;

  /// No description provided for @inboxWeeklyReport.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık raporunuz hazır.'**
  String get inboxWeeklyReport;

  /// No description provided for @memoryEditedBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} düzenledi'**
  String memoryEditedBy(String name);

  /// No description provided for @strengthenDone.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get strengthenDone;

  /// No description provided for @askHintWith.
  ///
  /// In tr, this message translates to:
  /// **'{nameWith} birlikte cevaplamak istediğin soruyu yaz.'**
  String askHintWith(String nameWith);

  /// No description provided for @askHintHearts.
  ///
  /// In tr, this message translates to:
  /// **'Bir cümle yazarsın, ikiniz de kaç kalp verdiğinizi seçersiniz.'**
  String get askHintHearts;

  /// No description provided for @askHintRank.
  ///
  /// In tr, this message translates to:
  /// **'Neyi sıralayalım? Soruyu yaz, maddeleri aşağıya ekle.'**
  String get askHintRank;

  /// No description provided for @askKindQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Soru'**
  String get askKindQuestion;

  /// No description provided for @askKindHearts.
  ///
  /// In tr, this message translates to:
  /// **'Kaç Kalp?'**
  String get askKindHearts;

  /// No description provided for @askKindRank.
  ///
  /// In tr, this message translates to:
  /// **'Sırala'**
  String get askKindRank;

  /// No description provided for @inboxDuelInvite.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni Haftanın Düellosu’na çağırdı'**
  String inboxDuelInvite(String name);

  /// No description provided for @todayExploreCta.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla oyun Keşfet’te'**
  String get todayExploreCta;

  /// No description provided for @historyAnswerLabel.
  ///
  /// In tr, this message translates to:
  /// **'Cevap'**
  String get historyAnswerLabel;

  /// No description provided for @duelDuelWeek.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Düellosu'**
  String get duelDuelWeek;

  /// No description provided for @duelDuelWeek2.
  ///
  /// In tr, this message translates to:
  /// **'HAFTANIN DÜELLOSU'**
  String get duelDuelWeek2;

  /// No description provided for @duelOptions.
  ///
  /// In tr, this message translates to:
  /// **'{count} seçenek'**
  String duelOptions(int count);

  /// No description provided for @duelAreBothHere.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de buradasınız'**
  String get duelAreBothHere;

  /// No description provided for @duelJoinedWaitingFor.
  ///
  /// In tr, this message translates to:
  /// **'Sen katıldın · {partner} bekleniyor'**
  String duelJoinedWaitingFor(String partner);

  /// No description provided for @duelJoinedWaitingFor2.
  ///
  /// In tr, this message translates to:
  /// **'{partner} katıldı · seni bekliyor'**
  String duelJoinedWaitingFor2(String partner);

  /// No description provided for @duelWaitingForBoth.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de bekleniyor'**
  String get duelWaitingForBoth;

  /// No description provided for @duelDuelStartsWhenAre.
  ///
  /// In tr, this message translates to:
  /// **'Düello ikiniz de buradayken başlar. Her turda ikiniz de aynı seçeneği seçince ilerlersiniz.'**
  String get duelDuelStartsWhenAre;

  /// No description provided for @duelAgree.
  ///
  /// In tr, this message translates to:
  /// **'Anlaştınız'**
  String get duelAgree;

  /// No description provided for @duelDifferPickAgainUntil.
  ///
  /// In tr, this message translates to:
  /// **'Farklı seçtiniz: sen “{value}”, {partner} “{value2}”. Anlaşana kadar yeniden seçebilirsiniz.'**
  String duelDifferPickAgainUntil(String value, String partner, String value2);

  /// No description provided for @duelChoosing.
  ///
  /// In tr, this message translates to:
  /// **'{partner} seçiyor…'**
  String duelChoosing(String partner);

  /// No description provided for @duelPickedTurn.
  ///
  /// In tr, this message translates to:
  /// **'{partner} seçti, sıra sende'**
  String duelPickedTurn(String partner);

  /// No description provided for @duelBothPick.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de seçiyorsunuz'**
  String get duelBothPick;

  /// No description provided for @duelLeaderStays.
  ///
  /// In tr, this message translates to:
  /// **'Lider devam eder'**
  String get duelLeaderStays;

  /// No description provided for @duelLeaderWins.
  ///
  /// In tr, this message translates to:
  /// **'Lider · {count} galibiyet'**
  String duelLeaderWins(int count);

  /// No description provided for @duelLeader.
  ///
  /// In tr, this message translates to:
  /// **'Lider'**
  String get duelLeader;

  /// No description provided for @duelOr.
  ///
  /// In tr, this message translates to:
  /// **'ya da'**
  String get duelOr;

  /// No description provided for @duelChallenger.
  ///
  /// In tr, this message translates to:
  /// **'Rakip'**
  String get duelChallenger;

  /// No description provided for @duelPick.
  ///
  /// In tr, this message translates to:
  /// **'Senin seçimin'**
  String get duelPick;

  /// No description provided for @duelSharedChampion.
  ///
  /// In tr, this message translates to:
  /// **'Ortak şampiyonunuz'**
  String get duelSharedChampion;

  /// No description provided for @duelNewDuelArrivesOn.
  ///
  /// In tr, this message translates to:
  /// **'Yeni düello pazartesi geliyor.'**
  String get duelNewDuelArrivesOn;

  /// No description provided for @duelNewTopicEveryWeek.
  ///
  /// In tr, this message translates to:
  /// **'Her hafta yeni bir konu: seçenekleri birlikte eleyip ortak favorinizi bulmaya ne dersiniz?'**
  String get duelNewTopicEveryWeek;

  /// No description provided for @duelNotificationSent.
  ///
  /// In tr, this message translates to:
  /// **'{partnerDative} bildirim gönderildi'**
  String duelNotificationSent(String partner, String partnerDative);

  /// No description provided for @duelInvite.
  ///
  /// In tr, this message translates to:
  /// **'{partnerAccusative} davet et'**
  String duelInvite(String partner, String partnerAccusative);

  /// No description provided for @soloText.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get soloText;

  /// No description provided for @soloPartner.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin'**
  String get soloPartner;

  /// No description provided for @soloNoQuestionsYet.
  ///
  /// In tr, this message translates to:
  /// **'Şimdilik soru yok'**
  String get soloNoQuestionsYet;

  /// No description provided for @soloNothingLeftForThis.
  ///
  /// In tr, this message translates to:
  /// **'Bu oyun için tek telefonda soru kalmadı. Başka bir oyun denemek ister misin?'**
  String get soloNothingLeftForThis;

  /// No description provided for @soloStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get soloStart;

  /// No description provided for @soloOnOnePhone.
  ///
  /// In tr, this message translates to:
  /// **'TEK TELEFONDA'**
  String get soloOnOnePhone;

  /// No description provided for @soloOneAnswersThenHands.
  ///
  /// In tr, this message translates to:
  /// **'Önce biriniz cevaplar, telefonu öbürüne verir; ikiniz de bitirince cevaplarınız birlikte açılır.'**
  String get soloOneAnswersThenHands;

  /// No description provided for @soloFirstPlayer.
  ///
  /// In tr, this message translates to:
  /// **'İlk oynayan'**
  String get soloFirstPlayer;

  /// No description provided for @soloSecondPlayer.
  ///
  /// In tr, this message translates to:
  /// **'İkinci oynayan'**
  String get soloSecondPlayer;

  /// No description provided for @soloIAmReady.
  ///
  /// In tr, this message translates to:
  /// **'Ben {second}, hazırım'**
  String soloIAmReady(String second);

  /// No description provided for @soloHandPhone.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu {secondDative} ver'**
  String soloHandPhone(String second, String secondDative);

  /// No description provided for @soloSAnswersStayClosed.
  ///
  /// In tr, this message translates to:
  /// **'{firstGenitive} cevapları kapalı; ikiniz de bitirince birlikte açılacak.'**
  String soloSAnswersStayClosed(String first, String firstGenitive);

  /// No description provided for @soloNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get soloNext;

  /// No description provided for @soloFinish.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get soloFinish;

  /// No description provided for @soloSTurn.
  ///
  /// In tr, this message translates to:
  /// **'SIRA {player}'**
  String soloSTurn(String player);

  /// No description provided for @soloDone.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get soloDone;

  /// No description provided for @soloAnswers.
  ///
  /// In tr, this message translates to:
  /// **'İKİNİZİN CEVAPLARI'**
  String get soloAnswers;

  /// No description provided for @soloOncePartnerLinksFrom.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin kendi telefonundan bağlanınca her gün yeni sorular, mühürlü cevaplar ve ortak Geçmiş açılır. Bu tur da Geçmiş\'inize geçer.'**
  String get soloOncePartnerLinksFrom;

  /// No description provided for @soloInvitePartner.
  ///
  /// In tr, this message translates to:
  /// **'Partnerini davet et'**
  String get soloInvitePartner;

  /// No description provided for @soloPlayOnOnePhone.
  ///
  /// In tr, this message translates to:
  /// **'Tek telefonda da oynayabilirsiniz'**
  String get soloPlayOnOnePhone;

  /// No description provided for @soloSideBySideTake.
  ///
  /// In tr, this message translates to:
  /// **'Yan yana olduğunuzda sırayla cevaplayıp sonda birlikte açabilirsiniz.'**
  String get soloSideBySideTake;

  /// No description provided for @checkinCloseness.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlık'**
  String get checkinCloseness;

  /// No description provided for @checkinSupport.
  ///
  /// In tr, this message translates to:
  /// **'Destek'**
  String get checkinSupport;

  /// No description provided for @checkinTalking.
  ///
  /// In tr, this message translates to:
  /// **'İletişim'**
  String get checkinTalking;

  /// No description provided for @checkinTimeTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte zaman'**
  String get checkinTimeTogether;

  /// No description provided for @checkinFun.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get checkinFun;

  /// No description provided for @checkinSaveMyHearts.
  ///
  /// In tr, this message translates to:
  /// **'Kalplerimi kaydet'**
  String get checkinSaveMyHearts;

  /// No description provided for @checkinOptionalFiveThemesFew.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı: beş başlık, birkaç kalp. Partnerin de doldurunca birbirinizinkini görürsünüz.'**
  String get checkinOptionalFiveThemesFew;

  /// No description provided for @checkinFillIn.
  ///
  /// In tr, this message translates to:
  /// **'Doldur'**
  String get checkinFillIn;

  /// No description provided for @checkinNotThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay değil'**
  String get checkinNotThisMonth;

  /// No description provided for @checkinBothDone.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de doldurdunuz.'**
  String get checkinBothDone;

  /// No description provided for @checkinHeartsAreSavedThey.
  ///
  /// In tr, this message translates to:
  /// **'Kalplerin kaydedildi. Partnerin de doldurunca yan yana açılacak.'**
  String get checkinHeartsAreSavedThey;

  /// No description provided for @checkinChange.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get checkinChange;

  /// No description provided for @checkinLeftRightPartnerWorth.
  ///
  /// In tr, this message translates to:
  /// **'Solda sen, sağda partnerin. Şu konuyu konuşabilirsiniz: “{topic}”.'**
  String checkinLeftRightPartnerWorth(String topic);

  /// No description provided for @heartsTapHearts.
  ///
  /// In tr, this message translates to:
  /// **'Kalplere dokun'**
  String get heartsTapHearts;

  /// No description provided for @heartsHearts.
  ///
  /// In tr, this message translates to:
  /// **'{count} kalp'**
  String heartsHearts(int count);

  /// No description provided for @heartsNoHearts.
  ///
  /// In tr, this message translates to:
  /// **'Kalp yok'**
  String get heartsNoHearts;

  /// No description provided for @heartsNone.
  ///
  /// In tr, this message translates to:
  /// **'Hiç'**
  String get heartsNone;

  /// No description provided for @heartsText.
  ///
  /// In tr, this message translates to:
  /// **'{count} kalp'**
  String heartsText(int count);

  /// No description provided for @heartsMostImportantAtTop.
  ///
  /// In tr, this message translates to:
  /// **'En önemlisi en üstte'**
  String get heartsMostImportantAtTop;

  /// No description provided for @heartsMoveUp.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get heartsMoveUp;

  /// No description provided for @heartsMoveDown.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get heartsMoveDown;

  /// No description provided for @heartsThisMyOrder.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamam bu'**
  String get heartsThisMyOrder;

  /// No description provided for @resultAnswersSideBySide.
  ///
  /// In tr, this message translates to:
  /// **'İkinizin cevapları yan yana.'**
  String get resultAnswersSideBySide;

  /// No description provided for @resultAnswersAreReady.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevapların hazır.'**
  String get resultAnswersAreReady;

  /// No description provided for @resultFoundCommonGroundThis.
  ///
  /// In tr, this message translates to:
  /// **'Bu turda hep aynı yerdeydiniz.'**
  String get resultFoundCommonGroundThis;

  /// No description provided for @resultDifferentPerspectivesCanOpen.
  ///
  /// In tr, this message translates to:
  /// **'Farklı bakışlarınız yeni bir sohbet açabilir.'**
  String get resultDifferentPerspectivesCanOpen;

  /// No description provided for @resultSomeAnswersMatchedOthers.
  ///
  /// In tr, this message translates to:
  /// **'Bazı cevaplarda buluştunuz, bazılarında birbirinizi keşfedebilirsiniz.'**
  String get resultSomeAnswersMatchedOthers;

  /// No description provided for @resultBothKnewIt.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de bildiniz'**
  String get resultBothKnewIt;

  /// No description provided for @resultKnewIt.
  ///
  /// In tr, this message translates to:
  /// **'Sen bildin'**
  String get resultKnewIt;

  /// No description provided for @resultKnewIt2.
  ///
  /// In tr, this message translates to:
  /// **'{partnerName} bildi'**
  String resultKnewIt2(String partnerName);

  /// No description provided for @resultNeitherThisTime.
  ///
  /// In tr, this message translates to:
  /// **'Bu sefer ikiniz de bilemediniz'**
  String get resultNeitherThisTime;

  /// No description provided for @resultAnswer.
  ///
  /// In tr, this message translates to:
  /// **'Doğru cevap'**
  String get resultAnswer;

  /// No description provided for @resultExactlySameOrder.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamanız birebir aynı'**
  String get resultExactlySameOrder;

  /// No description provided for @resultDifferMostOn.
  ///
  /// In tr, this message translates to:
  /// **'En çok “{apart}” konusunda ayrıştınız'**
  String resultDifferMostOn(String apart);

  /// No description provided for @resultHeartsApartWorthTalking.
  ///
  /// In tr, this message translates to:
  /// **'{gap} kalp fark var: konuşmaya değer'**
  String resultHeartsApartWorthTalking(int gap);

  /// No description provided for @resultSameNumberHearts.
  ///
  /// In tr, this message translates to:
  /// **'Aynı sayıda kalp'**
  String get resultSameNumberHearts;

  /// No description provided for @resultClose.
  ///
  /// In tr, this message translates to:
  /// **'Birbirinize çok yakın'**
  String get resultClose;

  /// No description provided for @personalSaved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi.'**
  String get personalSaved;

  /// No description provided for @personalForTwoUs.
  ///
  /// In tr, this message translates to:
  /// **'Bizim için'**
  String get personalForTwoUs;

  /// No description provided for @personalNameForTwoOn.
  ///
  /// In tr, this message translates to:
  /// **'Biz ekranında ikinizin adı. İkiniz de görür, değiştirebilirsiniz.'**
  String get personalNameForTwoOn;

  /// No description provided for @personalOurNickname.
  ///
  /// In tr, this message translates to:
  /// **'Takma adımız'**
  String get personalOurNickname;

  /// No description provided for @personalEGTwoUs.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Biz ikimiz'**
  String get personalEGTwoUs;

  /// No description provided for @personalSaveForTwoUs.
  ///
  /// In tr, this message translates to:
  /// **'Bizim için kaydet'**
  String get personalSaveForTwoUs;

  /// No description provided for @convoTyping.
  ///
  /// In tr, this message translates to:
  /// **'{name} yazıyor'**
  String convoTyping(String name);

  /// No description provided for @threadWhatSaidEachOther.
  ///
  /// In tr, this message translates to:
  /// **'O gün birbirinize yazdıklarınız'**
  String get threadWhatSaidEachOther;

  /// No description provided for @weeklySharedAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Ortak cevap'**
  String get weeklySharedAnswers;

  /// No description provided for @weeklyGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get weeklyGames;

  /// No description provided for @weeklyJourneys.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get weeklyJourneys;

  /// No description provided for @weeklyColorsOurAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarımızın renkleri'**
  String get weeklyColorsOurAnswers;

  /// No description provided for @weeklySameDifferentOpenAnswers.
  ///
  /// In tr, this message translates to:
  /// **'{same} aynı, {different} farklı, {openText} açık uçlu cevap'**
  String weeklySameDifferentOpenAnswers(int same, int different, int openText);

  /// No description provided for @weeklySame.
  ///
  /// In tr, this message translates to:
  /// **'Aynı'**
  String get weeklySame;

  /// No description provided for @weeklyDifferent.
  ///
  /// In tr, this message translates to:
  /// **'Farklı'**
  String get weeklyDifferent;

  /// No description provided for @weeklyOpenAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Açık uçlu'**
  String get weeklyOpenAnswers;

  /// No description provided for @weeklyCanTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar deneyebilirsin.'**
  String get weeklyCanTryAgain;

  /// No description provided for @weeklyCouldNotLoadWeek.
  ///
  /// In tr, this message translates to:
  /// **'Haftanız yüklenemedi.'**
  String get weeklyCouldNotLoadWeek;

  /// No description provided for @weeklyOurWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta biz'**
  String get weeklyOurWeek;

  /// No description provided for @weeklyTopics.
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get weeklyTopics;

  /// No description provided for @weeklyDiscoveries.
  ///
  /// In tr, this message translates to:
  /// **'Öğrendiklerimiz'**
  String get weeklyDiscoveries;

  /// No description provided for @weeklyWeekTakesShapeHere.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştiğinizde haftanız burada birlikte şekillenecek.'**
  String get weeklyWeekTakesShapeHere;

  /// No description provided for @weeklyOurPastWeeks.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş haftalarımız'**
  String get weeklyOurPastWeeks;

  /// No description provided for @weeklyWhenWeekEndsThis.
  ///
  /// In tr, this message translates to:
  /// **'Hafta bitince bu küçük özet geçmişinizde kalacak.'**
  String get weeklyWhenWeekEndsThis;

  /// No description provided for @weeklyTopicsFromThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta konuştuğunuz konular'**
  String get weeklyTopicsFromThisWeek;

  /// No description provided for @weeklyNoTopicAnsweredBy.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta ikinizin de cevapladığı bir konu henüz yok.'**
  String get weeklyNoTopicAnsweredBy;

  /// No description provided for @weeklyQuestions.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorularınız'**
  String get weeklyQuestions;

  /// No description provided for @weeklyRecentOpenEndedAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Son açık uçlu paylaşımlarınız'**
  String get weeklyRecentOpenEndedAnswers;

  /// No description provided for @weeklyOpenQuestionsBothAnswer.
  ///
  /// In tr, this message translates to:
  /// **'İkinizin de cevapladığı açık uçlu sorular burada yer alacak.'**
  String get weeklyOpenQuestionsBothAnswer;

  /// No description provided for @usOurCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvimimiz'**
  String get usOurCalendar;

  /// No description provided for @calendarOurCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvimimiz'**
  String get calendarOurCalendar;

  /// No description provided for @calendarCouldNotLoadCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvim yüklenemedi'**
  String get calendarCouldNotLoadCalendar;

  /// No description provided for @calendarPleaseTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar deneyebilirsin.'**
  String get calendarPleaseTryAgain;

  /// No description provided for @calendarConnectWithPartnerSee.
  ///
  /// In tr, this message translates to:
  /// **'Takvim için partnerinle bağlan.'**
  String get calendarConnectWithPartnerSee;

  /// No description provided for @calendarDayStreak.
  ///
  /// In tr, this message translates to:
  /// **'Ritminiz: {streak} gün'**
  String calendarDayStreak(int streak);

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get calendarNextMonth;

  /// No description provided for @calendarDailyQuestionsCompletedActivity.
  ///
  /// In tr, this message translates to:
  /// **'Günün soruları tamamlandı   · Etkinlik var'**
  String get calendarDailyQuestionsCompletedActivity;

  /// No description provided for @calendarNoActivitiesOnThis.
  ///
  /// In tr, this message translates to:
  /// **'Bu gün henüz bir etkinlik yok.'**
  String get calendarNoActivitiesOnThis;

  /// No description provided for @calendarLoadMore.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazlası'**
  String get calendarLoadMore;

  /// No description provided for @calendarDailyQuestionsCompleted.
  ///
  /// In tr, this message translates to:
  /// **', günün soruları tamamlandı'**
  String get calendarDailyQuestionsCompleted;

  /// No description provided for @calendarAnsweredTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte cevapladık'**
  String get calendarAnsweredTogether;

  /// No description provided for @calendarAddedMemory.
  ///
  /// In tr, this message translates to:
  /// **'Anı ekledik'**
  String get calendarAddedMemory;

  /// No description provided for @calendarJourneyCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk tamamlandı'**
  String get calendarJourneyCompleted;

  /// No description provided for @calendarGameCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Oyun tamamlandı'**
  String get calendarGameCompleted;

  /// No description provided for @calendarRetry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get calendarRetry;

  /// No description provided for @calendarTodayDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün soruları tamamlandı'**
  String get calendarTodayDone;

  /// No description provided for @calendarRhythmContinues.
  ///
  /// In tr, this message translates to:
  /// **'Ritminiz sürüyor · bugün sırada'**
  String get calendarRhythmContinues;

  /// No description provided for @calendarRhythmStart.
  ///
  /// In tr, this message translates to:
  /// **'Bugün yeni bir ritim başlayabilir'**
  String get calendarRhythmStart;

  /// No description provided for @weeklyNoDistributionSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bu eski haftada dağılım kaydedilmemiş.'**
  String get weeklyNoDistributionSaved;

  /// No description provided for @weeklyNoSharedAnswersYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ortak cevap yok.'**
  String get weeklyNoSharedAnswersYet;

  /// No description provided for @weeklyTitleThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta biz'**
  String get weeklyTitleThisWeek;

  /// No description provided for @weeklyTitlePastWeek.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte geçen haftamız'**
  String get weeklyTitlePastWeek;

  /// No description provided for @historyAnswersAlikeDifferent.
  ///
  /// In tr, this message translates to:
  /// **'{structured} sorudan {same} tanesinde aynı, {different} tanesinde farklı düşündünüz.'**
  String historyAnswersAlikeDifferent(int structured, int same, int different);

  /// No description provided for @historyOpenedAnswersTogether.
  ///
  /// In tr, this message translates to:
  /// **'{answered} cevabı birlikte açtınız.'**
  String historyOpenedAnswersTogether(int answered);

  /// No description provided for @historyWhatLearned.
  ///
  /// In tr, this message translates to:
  /// **'Öğrendiğin: {text}'**
  String historyWhatLearned(String text);

  /// No description provided for @historyQuestionDay.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu'**
  String get historyQuestionDay;

  /// No description provided for @historyOnePhoneAlike.
  ///
  /// In tr, this message translates to:
  /// **'Tek telefondan · {same} aynı, {different} farklı'**
  String historyOnePhoneAlike(int same, int different);

  /// No description provided for @historyHowWas.
  ///
  /// In tr, this message translates to:
  /// **'“{title}” nasıldı?'**
  String historyHowWas(String title);

  /// No description provided for @historyAddMemory.
  ///
  /// In tr, this message translates to:
  /// **'Anı ekle'**
  String get historyAddMemory;

  /// No description provided for @historyNotNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get historyNotNow;

  /// No description provided for @historyLearnedAbout.
  ///
  /// In tr, this message translates to:
  /// **'{partnerName} hakkında öğrendiğin'**
  String historyLearnedAbout(String partnerName);

  /// No description provided for @nudgeCouldNotSendRight.
  ///
  /// In tr, this message translates to:
  /// **'Şu an gönderilemedi.'**
  String get nudgeCouldNotSendRight;

  /// No description provided for @nudgeNudged.
  ///
  /// In tr, this message translates to:
  /// **'Dürtüldü'**
  String get nudgeNudged;

  /// No description provided for @nudgePartnerSActivityNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Partnerinin etkinlik bildirimleri kapalı.'**
  String get nudgePartnerSActivityNotifications;

  /// No description provided for @nudgeCanNudgeAgainTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük bu kadar. Yarın tekrar dürtebilirsin.'**
  String get nudgeCanNudgeAgainTomorrow;

  /// No description provided for @nudgeCanNudgeAgainLater.
  ///
  /// In tr, this message translates to:
  /// **'Biraz sonra tekrar dürtebilirsin.'**
  String get nudgeCanNudgeAgainLater;

  /// No description provided for @nudgeNudge.
  ///
  /// In tr, this message translates to:
  /// **'Dürt'**
  String get nudgeNudge;

  /// No description provided for @themesAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get themesAll;

  /// No description provided for @themesQuestions.
  ///
  /// In tr, this message translates to:
  /// **'Sorular'**
  String get themesQuestions;

  /// No description provided for @themesGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get themesGames;

  /// No description provided for @themesNoTopicsInThis.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtrede konu yok.'**
  String get themesNoTopicsInThis;

  /// No description provided for @gameStartOurQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Quizimizi başlat'**
  String get gameStartOurQuiz;

  /// No description provided for @discussConversations.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmalarınız'**
  String get discussConversations;

  /// No description provided for @todayHLeft.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat kaldı'**
  String todayHLeft(int hours);

  /// No description provided for @settingsTopicsPreferences.
  ///
  /// In tr, this message translates to:
  /// **'Konular ve tercihler'**
  String get settingsTopicsPreferences;

  /// No description provided for @settingsSupport.
  ///
  /// In tr, this message translates to:
  /// **'Destek'**
  String get settingsSupport;

  /// No description provided for @settingsThanks.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkür'**
  String get settingsThanks;

  /// No description provided for @settingsSupportReveal.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız, ikiniz de cevapladıktan sonra birbirinize açılır. Bir etkinliği açmak cevaplamak anlamına gelmez.'**
  String get settingsSupportReveal;

  /// No description provided for @settingsSupportControls.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim iznini ve hatırlatma saatini Ayarlar’daki bildirim alanından yönetebilirsin. Verilerimi indir ile paylaşımlarının bir kopyasını alabilirsin.'**
  String get settingsSupportControls;

  /// No description provided for @settingsThanksBody.
  ///
  /// In tr, this message translates to:
  /// **'Atcha’yı birlikte büyüten çiftlere ve açık kaynak katkıcılarına teşekkür ederiz.'**
  String get settingsThanksBody;

  /// No description provided for @settingsOpenSystemSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları aç'**
  String get settingsOpenSystemSettings;

  /// No description provided for @personalHomeScreenWidget.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran widget’ı'**
  String get personalHomeScreenWidget;

  /// No description provided for @personalThisWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get personalThisWeek;

  /// No description provided for @personalOurDays.
  ///
  /// In tr, this message translates to:
  /// **'Gün sayımız'**
  String get personalOurDays;

  /// No description provided for @memoryEditorNoPlans.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaydettiğiniz bir plan yok.'**
  String get memoryEditorNoPlans;

  /// No description provided for @memoryEditorPlanPhotoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Plan bilgileri aktarıldı; fotoğraf aktarılamadı. Tekrar deneyebilir veya fotoğraf seçebilirsin.'**
  String get memoryEditorPlanPhotoFailed;

  /// No description provided for @timeJustNow.
  ///
  /// In tr, this message translates to:
  /// **'Az önce'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk önce'**
  String timeMinutesAgo(int minutes);

  /// No description provided for @timeYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get timeYesterday;

  /// No description provided for @timeHoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat önce'**
  String timeHoursAgo(int hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün önce'**
  String timeDaysAgo(int days);

  /// No description provided for @todaySummaryAllDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün turunu birlikte bitirdiniz.'**
  String get todaySummaryAllDone;

  /// No description provided for @todaySummaryWaitingFor.
  ///
  /// In tr, this message translates to:
  /// **'Senin tarafın tamam, {name} bekleniyor.'**
  String todaySummaryWaitingFor(String name);

  /// No description provided for @todaySummaryPartnerFallback.
  ///
  /// In tr, this message translates to:
  /// **'Partnerin'**
  String get todaySummaryPartnerFallback;

  /// No description provided for @todaySummaryQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu sizi bekliyor.'**
  String get todaySummaryQuestion;

  /// No description provided for @todaySummaryQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün quiz’i sizi bekliyor.'**
  String get todaySummaryQuiz;

  /// No description provided for @todaySummaryGame.
  ///
  /// In tr, this message translates to:
  /// **'Oyun sizi bekliyor.'**
  String get todaySummaryGame;

  /// No description provided for @todaySummaryQuizAndGame.
  ///
  /// In tr, this message translates to:
  /// **'Quiz ve oyun sizi bekliyor.'**
  String get todaySummaryQuizAndGame;

  /// No description provided for @todaySummaryQuestionAndQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu ve quiz sizi bekliyor.'**
  String get todaySummaryQuestionAndQuiz;

  /// No description provided for @todaySummaryQuestionAndGame.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu ve oyun sizi bekliyor.'**
  String get todaySummaryQuestionAndGame;

  /// No description provided for @settingsLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In tr, this message translates to:
  /// **'Telefon Varsayılanı'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçili'**
  String get settingsLanguageSelected;

  /// No description provided for @localReminderBody.
  ///
  /// In tr, this message translates to:
  /// **'Günün soruları için küçük bir zaman?'**
  String get localReminderBody;

  /// No description provided for @widgetStateBoth.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevapladınız'**
  String get widgetStateBoth;

  /// No description provided for @widgetStateMine.
  ///
  /// In tr, this message translates to:
  /// **'Sen cevapladın'**
  String get widgetStateMine;

  /// No description provided for @widgetStatePartner.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get widgetStatePartner;

  /// No description provided for @widgetStateOpen.
  ///
  /// In tr, this message translates to:
  /// **'Sizi bekliyor'**
  String get widgetStateOpen;

  /// No description provided for @widgetOpen.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get widgetOpen;

  /// No description provided for @widgetOpenSpace.
  ///
  /// In tr, this message translates to:
  /// **'Özel alanınızı açın'**
  String get widgetOpenSpace;

  /// No description provided for @widgetWeekLine.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta · {answers} cevap · {games} tur\n{same} aynı · {different} farklı'**
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  );

  /// No description provided for @widgetWeekShort.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta · {answers} cevap'**
  String widgetWeekShort(String answers);

  /// No description provided for @widgetDaysTogether.
  ///
  /// In tr, this message translates to:
  /// **'{days} gündür birlikte'**
  String widgetDaysTogether(int days);

  /// No description provided for @widgetActionLine.
  ///
  /// In tr, this message translates to:
  /// **'{name} {action}'**
  String widgetActionLine(String name, String action);

  /// No description provided for @widgetActionMessage.
  ///
  /// In tr, this message translates to:
  /// **'sana yazdı'**
  String get widgetActionMessage;

  /// No description provided for @widgetActionAnswered.
  ///
  /// In tr, this message translates to:
  /// **'soruyu cevapladı'**
  String get widgetActionAnswered;

  /// No description provided for @widgetActionGame.
  ///
  /// In tr, this message translates to:
  /// **'oyunda cevapladı'**
  String get widgetActionGame;

  /// No description provided for @widgetActionJourney.
  ///
  /// In tr, this message translates to:
  /// **'yolculukta ilerledi'**
  String get widgetActionJourney;

  /// No description provided for @widgetActionMemory.
  ///
  /// In tr, this message translates to:
  /// **'bir anı ekledi'**
  String get widgetActionMemory;

  /// No description provided for @widgetActionNudge.
  ///
  /// In tr, this message translates to:
  /// **'seni dürttü'**
  String get widgetActionNudge;

  /// No description provided for @widgetActionReveal.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız açıldı'**
  String get widgetActionReveal;

  /// No description provided for @widgetActionDefault.
  ///
  /// In tr, this message translates to:
  /// **'Ortak alanınız sizi bekliyor'**
  String get widgetActionDefault;

  /// No description provided for @widgetJustNow.
  ///
  /// In tr, this message translates to:
  /// **'Az önce'**
  String get widgetJustNow;

  /// No description provided for @widgetMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} dk önce'**
  String widgetMinutesAgo(String n);

  /// No description provided for @widgetHoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} sa önce'**
  String widgetHoursAgo(String n);

  /// No description provided for @widgetYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get widgetYesterday;

  /// No description provided for @widgetDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün önce'**
  String widgetDaysAgo(String n);

  /// No description provided for @rhythmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte ritim'**
  String get rhythmTitle;

  /// No description provided for @rhythmDays.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta {count} gün birlikte cevapladınız'**
  String rhythmDays(int count);

  /// No description provided for @rhythmFresh.
  ///
  /// In tr, this message translates to:
  /// **'Haftanız yeni başlıyor.'**
  String get rhythmFresh;

  /// No description provided for @rhythmDayMet.
  ///
  /// In tr, this message translates to:
  /// **'{day}: birlikte cevapladınız'**
  String rhythmDayMet(String day);

  /// No description provided for @rhythmDayQuiet.
  ///
  /// In tr, this message translates to:
  /// **'{day}: sessiz'**
  String rhythmDayQuiet(String day);

  /// No description provided for @personalizationEffect.
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimler günün sorusunu, Bugün\'deki quiz ve oyun turlarını ve Keşfet\'teki konu sırasını biraz etkiler. İkinizin seçimleri eşit sayılır; bazı günler herkes için aynı kalır. Yapay zekâ yok, takip yok.'**
  String get personalizationEffect;

  /// No description provided for @personalizationTopicCount.
  ///
  /// In tr, this message translates to:
  /// **'{count}/6 seçildi'**
  String personalizationTopicCount(int count);

  /// No description provided for @albumsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Albümler'**
  String get albumsTitle;

  /// No description provided for @albumAll.
  ///
  /// In tr, this message translates to:
  /// **'Hepsi'**
  String get albumAll;

  /// No description provided for @albumFirstYear.
  ///
  /// In tr, this message translates to:
  /// **'İlk yılımız'**
  String get albumFirstYear;

  /// No description provided for @albumYear.
  ///
  /// In tr, this message translates to:
  /// **'{year}. yılımız'**
  String albumYear(int year);

  /// No description provided for @albumTrips.
  ///
  /// In tr, this message translates to:
  /// **'Gezilerimiz'**
  String get albumTrips;

  /// No description provided for @albumDates.
  ///
  /// In tr, this message translates to:
  /// **'Buluşmalarımız'**
  String get albumDates;

  /// No description provided for @albumHome.
  ///
  /// In tr, this message translates to:
  /// **'Evimiz'**
  String get albumHome;

  /// No description provided for @albumMilestones.
  ///
  /// In tr, this message translates to:
  /// **'Dönüm noktaları'**
  String get albumMilestones;

  /// No description provided for @albumEveryday.
  ///
  /// In tr, this message translates to:
  /// **'Günlük anılar'**
  String get albumEveryday;

  /// No description provided for @albumOlderHint.
  ///
  /// In tr, this message translates to:
  /// **'Eski anıları da görmek için aşağıdan yükle.'**
  String get albumOlderHint;

  /// No description provided for @rewindTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yıldönümünüz: {years}. yıl'**
  String rewindTitle(int years);

  /// No description provided for @rewindBody.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Bu yılın ilk anısını eklemek için hiç geç değil.} other{Bu yıl {count} anı biriktirdiniz. Birlikte geri sarın.}}'**
  String rewindBody(int count);

  /// No description provided for @rewindAction.
  ///
  /// In tr, this message translates to:
  /// **'Yılı geri sar'**
  String get rewindAction;

  /// No description provided for @discussReply.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtla'**
  String get discussReply;

  /// No description provided for @discussReplyingTo.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtlıyorsun · {name}'**
  String discussReplyingTo(String name);

  /// No description provided for @discussCancelReply.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtlamaktan vazgeç'**
  String get discussCancelReply;

  /// No description provided for @discussQuotedPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get discussQuotedPhoto;

  /// No description provided for @discussQuoteSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtlanan · {name}: {text}'**
  String discussQuoteSemantics(String name, String text);

  /// No description provided for @discussReplyHint.
  ///
  /// In tr, this message translates to:
  /// **'Bir mesajı sağa çekerek yanıtlayabilir, basılı tutarak daha fazlasını görebilirsiniz.'**
  String get discussReplyHint;

  /// No description provided for @todayUnreadMessages.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 yeni mesaj} other{{count} yeni mesaj}}'**
  String todayUnreadMessages(int count);

  /// No description provided for @todayInviteStart.
  ///
  /// In tr, this message translates to:
  /// **'Bugün sizi üç küçük şey bekliyor.'**
  String get todayInviteStart;

  /// No description provided for @duelBothChose.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de bunu seçtiniz'**
  String get duelBothChose;

  /// No description provided for @duelChampionRounds.
  ///
  /// In tr, this message translates to:
  /// **'{count} tur boyunca yerini korudu'**
  String duelChampionRounds(int count);

  /// No description provided for @duelRunnersUp.
  ///
  /// In tr, this message translates to:
  /// **'Hemen ardından'**
  String get duelRunnersUp;

  /// No description provided for @checkinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay nasılız?'**
  String get checkinTitle;

  /// No description provided for @checkinSkipped.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayı geçtin. İstersen yine doldurabilirsin.'**
  String get checkinSkipped;

  /// No description provided for @checkinFillAnyway.
  ///
  /// In tr, this message translates to:
  /// **'Yine de doldur'**
  String get checkinFillAnyway;

  /// No description provided for @checkinPartnerDoneYourTurn.
  ///
  /// In tr, this message translates to:
  /// **'{partner} doldurdu. Seninki de gelince yan yana açılır.'**
  String checkinPartnerDoneYourTurn(String partner);

  /// No description provided for @discussCopy.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get discussCopy;

  /// No description provided for @discussCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get discussCopied;

  /// No description provided for @discussEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get discussEdit;

  /// No description provided for @discussDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get discussDelete;

  /// No description provided for @discussDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu mesaj silinsin mi?'**
  String get discussDeleteTitle;

  /// No description provided for @discussDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için de silinir. Geri alınamaz.'**
  String get discussDeleteBody;

  /// No description provided for @discussEditing.
  ///
  /// In tr, this message translates to:
  /// **'Mesajını düzenliyorsun'**
  String get discussEditing;

  /// No description provided for @discussCancelEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemeyi bırak'**
  String get discussCancelEdit;

  /// No description provided for @discussEdited.
  ///
  /// In tr, this message translates to:
  /// **'düzenlendi'**
  String get discussEdited;

  /// No description provided for @discussMessageActions.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj'**
  String get discussMessageActions;

  /// No description provided for @weeklyAuctionName.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Açık Artırması'**
  String get weeklyAuctionName;

  /// No description provided for @weeklyEntryAuctionLine.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta: aynı bütçeyle birer kadro, sonra hangisi daha iyi diye bir oylama.'**
  String get weeklyEntryAuctionLine;

  /// No description provided for @weeklyEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta için liste hazır değil. Birazdan tekrar bakabilirsiniz.'**
  String get weeklyEmpty;

  /// No description provided for @weeklyAnswerSealed.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın kilitlendi'**
  String get weeklyAnswerSealed;

  /// No description provided for @weeklyWaitingFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz cevaplamadı. İkiniz de cevaplayınca birlikte görürsünüz.'**
  String weeklyWaitingFor(String name);

  /// No description provided for @weeklyPartnerAnswered.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı. Sıra sende.'**
  String weeklyPartnerAnswered(String name);

  /// No description provided for @weeklyPoints.
  ///
  /// In tr, this message translates to:
  /// **'{points} puan'**
  String weeklyPoints(int points);

  /// No description provided for @weeklyAuctionBudget.
  ///
  /// In tr, this message translates to:
  /// **'Kalan puan: {left} / {total}'**
  String weeklyAuctionBudget(int left, int total);

  /// No description provided for @weeklyAuctionPicked.
  ///
  /// In tr, this message translates to:
  /// **'{n} / {max} seçildi'**
  String weeklyAuctionPicked(int n, int max);

  /// No description provided for @weeklyAuctionConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kadromu kur'**
  String get weeklyAuctionConfirm;

  /// No description provided for @weeklyAuctionOverBudget.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiklerin bütçeyi aşıyor.'**
  String get weeklyAuctionOverBudget;

  /// No description provided for @weeklyRosterOf.
  ///
  /// In tr, this message translates to:
  /// **'{name} kadrosu'**
  String weeklyRosterOf(String name);

  /// No description provided for @weeklyAuctionVoteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangi kadro daha iyi?'**
  String get weeklyAuctionVoteTitle;

  /// No description provided for @weeklyAuctionVoted.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu verdin. {name} da oy verince sonuç görünür.'**
  String weeklyAuctionVoted(String name);

  /// No description provided for @weeklyAuctionWinner.
  ///
  /// In tr, this message translates to:
  /// **'Kazanan kadro: <i>{name}</i>'**
  String weeklyAuctionWinner(String name);

  /// No description provided for @weeklyAuctionSplit.
  ///
  /// In tr, this message translates to:
  /// **'Oylar bölündü. Bu tartışma sizde kalsın.'**
  String get weeklyAuctionSplit;

  /// No description provided for @weeklySource.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak: {name} · {license}'**
  String weeklySource(String name, String license);

  /// No description provided for @weeklyNextWeek.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek hafta sıradaki oyun gelir.'**
  String get weeklyNextWeek;

  /// No description provided for @failureOverBudget.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiklerin bütçeyi aşıyor.'**
  String get failureOverBudget;

  /// No description provided for @capsuleEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için'**
  String get capsuleEyebrow;

  /// No description provided for @capsuleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman kapsülü'**
  String get capsuleTitle;

  /// No description provided for @capsuleLead.
  ///
  /// In tr, this message translates to:
  /// **'Gelecekteki ikinize bir mektup: en fazla 1.000 karakter ve bir fotoğraf. Mühürlenince kimse, siz bile okuyamaz. Gün gelince birlikte açarsınız ve Anılar’a geçer.'**
  String get capsuleLead;

  /// No description provided for @capsuleWrite.
  ///
  /// In tr, this message translates to:
  /// **'Bir kapsül hazırla'**
  String get capsuleWrite;

  /// No description provided for @capsuleBodyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gelecekteki sizlere'**
  String get capsuleBodyLabel;

  /// No description provided for @capsuleBodyHint.
  ///
  /// In tr, this message translates to:
  /// **'Bunu okurken neler olmuş olsun istersin?'**
  String get capsuleBodyHint;

  /// No description provided for @capsulePhotoAdd.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle (isteğe bağlı)'**
  String get capsulePhotoAdd;

  /// No description provided for @capsulePhotoRemove.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get capsulePhotoRemove;

  /// No description provided for @capsuleOpensLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman açılsın?'**
  String get capsuleOpensLabel;

  /// No description provided for @capsulePresetMonths.
  ///
  /// In tr, this message translates to:
  /// **'{n} ay sonra'**
  String capsulePresetMonths(int n);

  /// No description provided for @capsulePresetYear.
  ///
  /// In tr, this message translates to:
  /// **'1 yıl sonra'**
  String get capsulePresetYear;

  /// No description provided for @capsulePresetAnniversary.
  ///
  /// In tr, this message translates to:
  /// **'Yıldönümümüzde'**
  String get capsulePresetAnniversary;

  /// No description provided for @capsulePresetPick.
  ///
  /// In tr, this message translates to:
  /// **'Tarih seç'**
  String get capsulePresetPick;

  /// No description provided for @capsuleDatePickerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açılış tarihi'**
  String get capsuleDatePickerTitle;

  /// No description provided for @capsuleOpensOn.
  ///
  /// In tr, this message translates to:
  /// **'Açılış: {date}'**
  String capsuleOpensOn(String date);

  /// No description provided for @capsuleSealButton.
  ///
  /// In tr, this message translates to:
  /// **'Mühürle'**
  String get capsuleSealButton;

  /// No description provided for @capsuleSealConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kapsül mühürlensin mi?'**
  String get capsuleSealConfirmTitle;

  /// No description provided for @capsuleSealConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine kadar kimse okuyamaz, sen de. Mühürlendikten sonra düzenlenemez; yalnızca silebilirsin.'**
  String capsuleSealConfirmBody(String date);

  /// No description provided for @capsuleSealed.
  ///
  /// In tr, this message translates to:
  /// **'Mühürlendi'**
  String get capsuleSealed;

  /// No description provided for @capsuleDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{n} gün kaldı'**
  String capsuleDaysLeft(int n);

  /// No description provided for @capsuleHasPhoto.
  ///
  /// In tr, this message translates to:
  /// **'bir fotoğraf var'**
  String get capsuleHasPhoto;

  /// No description provided for @capsulePartnerSealed.
  ///
  /// In tr, this message translates to:
  /// **'{name} de bir kapsül mühürledi. Açılış: {date}'**
  String capsulePartnerSealed(String name, String date);

  /// No description provided for @capsulePartnerReady.
  ///
  /// In tr, this message translates to:
  /// **'{name} kapsülü bugün açılıyor.'**
  String capsulePartnerReady(String name);

  /// No description provided for @capsuleReadyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açılmaya hazır'**
  String get capsuleReadyTitle;

  /// No description provided for @capsuleReadyBody.
  ///
  /// In tr, this message translates to:
  /// **'Kapsülünün günü geldi. Birlikte açmaya ne dersiniz?'**
  String get capsuleReadyBody;

  /// No description provided for @capsuleOpenMine.
  ///
  /// In tr, this message translates to:
  /// **'Kapsülümü aç'**
  String get capsuleOpenMine;

  /// No description provided for @capsuleOpenPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name}: kapsülü aç'**
  String capsuleOpenPartner(String name);

  /// No description provided for @capsuleDelete.
  ///
  /// In tr, this message translates to:
  /// **'Kapsülü sil'**
  String get capsuleDelete;

  /// No description provided for @capsuleDeleteConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kapsül silinsin mi?'**
  String get capsuleDeleteConfirmTitle;

  /// No description provided for @capsuleDeleteConfirmBody.
  ///
  /// In tr, this message translates to:
  /// **'İçindekiler kalıcı olarak silinir. Bu geri alınamaz.'**
  String get capsuleDeleteConfirmBody;

  /// No description provided for @capsuleOpenedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Açılmış kapsüller'**
  String get capsuleOpenedTitle;

  /// No description provided for @capsuleOpenedMine.
  ///
  /// In tr, this message translates to:
  /// **'Senin kapsülün'**
  String get capsuleOpenedMine;

  /// No description provided for @capsuleOpenedPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} kapsülü'**
  String capsuleOpenedPartner(String name);

  /// No description provided for @capsuleOpenedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Anılar’da'**
  String get capsuleOpenedDetail;

  /// No description provided for @capsuleMemoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman kapsülü'**
  String get capsuleMemoryTitle;

  /// No description provided for @bizCapsuleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman kapsülü'**
  String get bizCapsuleTitle;

  /// No description provided for @bizCapsuleDetail.
  ///
  /// In tr, this message translates to:
  /// **'Gelecekteki ikinize bir mektup'**
  String get bizCapsuleDetail;

  /// No description provided for @bizCapsuleSealedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Mühürlü · {n} gün kaldı'**
  String bizCapsuleSealedDetail(int n);

  /// No description provided for @bizCapsuleReadyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Açılmaya hazır'**
  String get bizCapsuleReadyDetail;

  /// No description provided for @inboxCapsule.
  ///
  /// In tr, this message translates to:
  /// **'Zaman kapsülünüz bugün açılıyor.'**
  String get inboxCapsule;

  /// No description provided for @failureCapsuleExists.
  ///
  /// In tr, this message translates to:
  /// **'Zaten mühürlü bir kapsülün var.'**
  String get failureCapsuleExists;

  /// No description provided for @yearTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bizim yılımız'**
  String get yearTitle;

  /// No description provided for @yearEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Yılın özeti'**
  String get yearEyebrow;

  /// No description provided for @yearHeading.
  ///
  /// In tr, this message translates to:
  /// **'Bizim {year}'**
  String yearHeading(int year);

  /// No description provided for @yearEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıldan gösterilecek bir şey henüz birikmedi. Cevapladıkça ve oynadıkça burada görünür.'**
  String get yearEmpty;

  /// No description provided for @yearDaysTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte {n} gün'**
  String yearDaysTogether(int n);

  /// No description provided for @yearDaysThisYear.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl {n} gün birlikte geçti'**
  String yearDaysThisYear(int n);

  /// No description provided for @yearAnswersEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar'**
  String get yearAnswersEyebrow;

  /// No description provided for @yearAnswersLine.
  ///
  /// In tr, this message translates to:
  /// **'cevap verdiniz, ikiniz birlikte'**
  String get yearAnswersLine;

  /// No description provided for @yearRounds.
  ///
  /// In tr, this message translates to:
  /// **'{n} soru, quiz ve oyun açtınız'**
  String yearRounds(int n);

  /// No description provided for @yearGamesEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get yearGamesEyebrow;

  /// No description provided for @yearTopGame.
  ///
  /// In tr, this message translates to:
  /// **'en çok oynadığınız oyun, {n} kez'**
  String yearTopGame(int n);

  /// No description provided for @yearWeeklyGames.
  ///
  /// In tr, this message translates to:
  /// **'{n} haftalık oyun tamamladınız'**
  String yearWeeklyGames(int n);

  /// No description provided for @yearMemoriesEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Anılar'**
  String get yearMemoriesEyebrow;

  /// No description provided for @yearMemoriesLine.
  ///
  /// In tr, this message translates to:
  /// **'anı biriktirdiniz'**
  String get yearMemoriesLine;

  /// No description provided for @yearPhotos.
  ///
  /// In tr, this message translates to:
  /// **'{n} fotoğrafla'**
  String yearPhotos(int n);

  /// No description provided for @yearRhythmEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Ritminiz'**
  String get yearRhythmEyebrow;

  /// No description provided for @yearStreakLine.
  ///
  /// In tr, this message translates to:
  /// **'gün üst üste, en uzun seriniz'**
  String get yearStreakLine;

  /// No description provided for @yearActiveDays.
  ///
  /// In tr, this message translates to:
  /// **'{n} farklı gün'**
  String yearActiveDays(int n);

  /// No description provided for @yearBusiestDay.
  ///
  /// In tr, this message translates to:
  /// **'en çok {weekday} günleri'**
  String yearBusiestDay(String weekday);

  /// No description provided for @yearBusiestMonth.
  ///
  /// In tr, this message translates to:
  /// **'en yoğun ay {month}'**
  String yearBusiestMonth(String month);

  /// No description provided for @yearShare.
  ///
  /// In tr, this message translates to:
  /// **'Bu kartı paylaş'**
  String get yearShare;

  /// No description provided for @yearShareText.
  ///
  /// In tr, this message translates to:
  /// **'Atcha HS ile bizim yılımız'**
  String get yearShareText;

  /// No description provided for @yearSharePrivacy.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşılan görselde yalnızca bu kartın rakamları olur: isim, cevap ya da fotoğraf yok.'**
  String get yearSharePrivacy;

  /// No description provided for @yearToCapsule.
  ///
  /// In tr, this message translates to:
  /// **'Gelecek yıla bir kapsül bırak'**
  String get yearToCapsule;

  /// No description provided for @bizYearTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bizim yılımız'**
  String get bizYearTitle;

  /// No description provided for @bizYearDetail.
  ///
  /// In tr, this message translates to:
  /// **'{year} özetiniz hazır'**
  String bizYearDetail(int year);

  /// No description provided for @settingsVersion.
  ///
  /// In tr, this message translates to:
  /// **'Atcha HS {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsIntimate.
  ///
  /// In tr, this message translates to:
  /// **'Yakınlık paketi (18+)'**
  String get settingsIntimate;

  /// No description provided for @settingsIntimateDetail.
  ///
  /// In tr, this message translates to:
  /// **'Arzu, dokunuş ve cesur oyunlar üzerine açık sorular; her şey rıza ile. İkiniz de açarsanız görünür; diğerinin seçimini görmezsiniz.'**
  String get settingsIntimateDetail;

  /// No description provided for @settingsIntimateWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Senin tarafın açık. Paket, partnerin de açtığında görünür.'**
  String get settingsIntimateWaiting;

  /// No description provided for @settingsIntimateMutual.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de açtınız. Paket Keşfet ve Bugün’de görünür; kapatırsanız hemen kalkar.'**
  String get settingsIntimateMutual;

  /// No description provided for @premiumFreeToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün\'ün tamamı her gün: ısınma, günün sorusu ve bu akşam birlikte'**
  String get premiumFreeToday;

  /// No description provided for @premiumFreeWeekly.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın oyunu: düello, sıralama ve açık artırma'**
  String get premiumFreeWeekly;

  /// No description provided for @premiumFreeTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuş ve bütün sohbetleriniz'**
  String get premiumFreeTalk;

  /// No description provided for @premiumFreeMemories.
  ///
  /// In tr, this message translates to:
  /// **'Anılar ve fotoğraflar, Geçen yıl bugün'**
  String get premiumFreeMemories;

  /// No description provided for @premiumFreeDays.
  ///
  /// In tr, this message translates to:
  /// **'Önemli günler ve planlarınız'**
  String get premiumFreeDays;

  /// No description provided for @premiumFreeUs.
  ///
  /// In tr, this message translates to:
  /// **'Bizim yılımız ve Zaman kapsülü'**
  String get premiumFreeUs;

  /// No description provided for @premiumFreeYou.
  ///
  /// In tr, this message translates to:
  /// **'Kişiselleştirme, güvenlik, hesap ayarları ve verilerini dışa aktarma'**
  String get premiumFreeYou;

  /// No description provided for @authReviewSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza incelemesi girişi'**
  String get authReviewSignIn;

  /// No description provided for @authReviewTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mağaza incelemesi girişi'**
  String get authReviewTitle;

  /// No description provided for @authReviewBody.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca mağaza inceleyicilerinin iki demo hesabı içindir. {email} için inceleme parolasını gir.'**
  String authReviewBody(String email);

  /// No description provided for @authReviewPassphrase.
  ///
  /// In tr, this message translates to:
  /// **'İnceleme parolası'**
  String get authReviewPassphrase;

  /// No description provided for @authReviewContinue.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get authReviewContinue;

  /// No description provided for @todaySummaryBrowse.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün listesi burada.'**
  String get todaySummaryBrowse;

  /// No description provided for @presenceHere.
  ///
  /// In tr, this message translates to:
  /// **'{name} burada'**
  String presenceHere(Object name);

  /// No description provided for @presenceOnThis.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de şu an buradasınız'**
  String get presenceOnThis;

  /// No description provided for @togetherOpen.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açın'**
  String get togetherOpen;

  /// No description provided for @togetherOpenHint.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de buradasınız: ikinizin ekranında aynı anda açılır.'**
  String get togetherOpenHint;

  /// No description provided for @togetherOpenedBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} açtı'**
  String togetherOpenedBy(Object name);

  /// No description provided for @settingsPresenceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Buradayken göster'**
  String get settingsPresenceTitle;

  /// No description provided for @settingsPresenceBody.
  ///
  /// In tr, this message translates to:
  /// **'Atcha açıkken partnerin seni burada görür; kapatırsan sen de onu görmezsin. Saat ya da geçmiş tutulmaz.'**
  String get settingsPresenceBody;

  /// No description provided for @noteAdd.
  ///
  /// In tr, this message translates to:
  /// **'Not ekle'**
  String get noteAdd;

  /// No description provided for @noteEdit.
  ///
  /// In tr, this message translates to:
  /// **'Notu düzenle'**
  String get noteEdit;

  /// No description provided for @noteSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevabına bir not'**
  String get noteSheetTitle;

  /// No description provided for @noteHint.
  ///
  /// In tr, this message translates to:
  /// **'Neden bunu seçtin? Aklına gelen bir an?'**
  String get noteHint;

  /// No description provided for @noteSealed.
  ///
  /// In tr, this message translates to:
  /// **'Notun da cevabın gibi {name} cevaplayana kadar kapalı kalır.'**
  String noteSealed(Object name);

  /// No description provided for @noteVisible.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açık: {name} notunu hemen görür.'**
  String noteVisible(Object name);

  /// No description provided for @noteRemove.
  ///
  /// In tr, this message translates to:
  /// **'Notu kaldır'**
  String get noteRemove;

  /// No description provided for @noteSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Not: {note}'**
  String noteSemantics(Object note);

  /// No description provided for @noteAdded.
  ///
  /// In tr, this message translates to:
  /// **'Not eklendi'**
  String get noteAdded;

  /// No description provided for @talkTonight.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam konuşalım'**
  String get talkTonight;

  /// No description provided for @talkTonightSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşama ayrıldı'**
  String get talkTonightSaved;

  /// No description provided for @talkTonightTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam konuşalım'**
  String get talkTonightTitle;

  /// No description provided for @talkTonightByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} ayırdı'**
  String talkTonightByPartner(Object name);

  /// No description provided for @talkTonightByMe.
  ///
  /// In tr, this message translates to:
  /// **'Sen ayırdın'**
  String get talkTonightByMe;

  /// No description provided for @talkDone.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuk'**
  String get talkDone;

  /// No description provided for @talkDoneState.
  ///
  /// In tr, this message translates to:
  /// **'Bunu konuştunuz'**
  String get talkDoneState;

  /// No description provided for @talkLimit.
  ///
  /// In tr, this message translates to:
  /// **'En fazla üç konu ayırabilirsiniz.'**
  String get talkLimit;

  /// No description provided for @failureNotRevealed.
  ///
  /// In tr, this message translates to:
  /// **'Bu, ikiniz de cevaplayınca açılır.'**
  String get failureNotRevealed;

  /// No description provided for @localTonightBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam konuşmak için ayırdığınız bir konu var.'**
  String get localTonightBody;

  /// No description provided for @todayFocusReady.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevapladınız'**
  String get todayFocusReady;

  /// No description provided for @todayFocusQuestionOpen.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız birlikte açılır'**
  String get todayFocusQuestionOpen;

  /// No description provided for @todayPartnerWaitingOnYou.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı, sıra sende'**
  String todayPartnerWaitingOnYou(Object name);

  /// No description provided for @todayRoundPartnerProgress.
  ///
  /// In tr, this message translates to:
  /// **'{name} {done}/{total} cevapladı'**
  String todayRoundPartnerProgress(String name, int done, int total);

  /// No description provided for @todayRoundYourProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} kart'**
  String todayRoundYourProgress(int done, int total);

  /// No description provided for @todayOpenConversation.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı aç'**
  String get todayOpenConversation;

  /// No description provided for @todayClosureTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün <i>sohbeti</i>'**
  String get todayClosureTitle;

  /// No description provided for @todayClosureBody.
  ///
  /// In tr, this message translates to:
  /// **'Üçünü de bitirdiniz. Asıl güzel kısım, cevaplarınız üzerine konuşmak.'**
  String get todayClosureBody;

  /// No description provided for @deepAnniversaryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yıldönümünüz yaklaşıyor'**
  String get deepAnniversaryTitle;

  /// No description provided for @deepAnniversaryBody.
  ///
  /// In tr, this message translates to:
  /// **'Geleceğinize bir zaman kapsülü yazmak ister misiniz? Gün gelince birlikte açarsınız.'**
  String get deepAnniversaryBody;

  /// No description provided for @deepYearTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bizim yılımız'**
  String get deepYearTitle;

  /// No description provided for @deepYearBody.
  ///
  /// In tr, this message translates to:
  /// **'Bu yıl birlikte neler cevapladınız, neler yaşadınız.'**
  String get deepYearBody;

  /// No description provided for @deepTimeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte biraz vaktiniz mi var?'**
  String get deepTimeTitle;

  /// No description provided for @deepTimeBody.
  ///
  /// In tr, this message translates to:
  /// **'Uzun bir oyun, bir yolculuk ya da bir buluşma planı.'**
  String get deepTimeBody;

  /// No description provided for @exploreLead.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün üçü bittiyse ya da birlikte vaktiniz varsa.'**
  String get exploreLead;

  /// No description provided for @exploreQuickTitle.
  ///
  /// In tr, this message translates to:
  /// **'Etkinlik seç'**
  String get exploreQuickTitle;

  /// No description provided for @exploreQuickSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Üç dört soru, birkaç dakika.'**
  String get exploreQuickSubtitle;

  /// No description provided for @exploreAllGames.
  ///
  /// In tr, this message translates to:
  /// **'Tüm oyunlar ({count})'**
  String exploreAllGames(int count);

  /// No description provided for @exploreFewerGames.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get exploreFewerGames;

  /// No description provided for @exploreDeepTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte vaktiniz varsa'**
  String get exploreDeepTitle;

  /// No description provided for @exploreDeepSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir akşam ya da bir hafta sonu için.'**
  String get exploreDeepSubtitle;

  /// No description provided for @exploreCapsuleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman kapsülü'**
  String get exploreCapsuleTitle;

  /// No description provided for @exploreCapsuleBody.
  ///
  /// In tr, this message translates to:
  /// **'Geleceğinize bir mektup.'**
  String get exploreCapsuleBody;

  /// No description provided for @exploreAskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kendi sorunu sor'**
  String get exploreAskTitle;

  /// No description provided for @exploreAskBody.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de cevaplayınca açılır.'**
  String get exploreAskBody;

  /// No description provided for @konusTurnTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get konusTurnTitle;

  /// No description provided for @konusTonightTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam'**
  String get konusTonightTitle;

  /// No description provided for @konusAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm konuşmalar'**
  String get konusAllTitle;

  /// No description provided for @konusFilterUnread.
  ///
  /// In tr, this message translates to:
  /// **'Okunmamış'**
  String get konusFilterUnread;

  /// No description provided for @konusRowYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen: {text}'**
  String konusRowYou(Object text);

  /// No description provided for @konusRowPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {text}'**
  String konusRowPartner(Object name, Object text);

  /// No description provided for @konusRowPartnerNote.
  ///
  /// In tr, this message translates to:
  /// **'{name} bir not ekledi'**
  String konusRowPartnerNote(Object name);

  /// No description provided for @konusRowNoMessages.
  ///
  /// In tr, this message translates to:
  /// **'Henüz konuşmadınız'**
  String get konusRowNoMessages;

  /// No description provided for @settingsReminderAuto.
  ///
  /// In tr, this message translates to:
  /// **'Ritmime göre'**
  String get settingsReminderAuto;

  /// No description provided for @settingsReminderAutoHint.
  ///
  /// In tr, this message translates to:
  /// **'Genelde cevapladığın saatte, günde en fazla bir kez.'**
  String get settingsReminderAutoHint;

  /// No description provided for @konusStartersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı başlat'**
  String get konusStartersTitle;

  /// No description provided for @konusStarterWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden bunu seçtin?'**
  String get konusStarterWhy;

  /// No description provided for @konusStarterDidntKnow.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bilmiyordum.'**
  String get konusStarterDidntKnow;

  /// No description provided for @konusStarterRemind.
  ///
  /// In tr, this message translates to:
  /// **'Bu bana bir şey hatırlattı…'**
  String get konusStarterRemind;

  /// No description provided for @bizHistoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get bizHistoryTitle;

  /// No description provided for @bizHistoryDetail.
  ///
  /// In tr, this message translates to:
  /// **'Anılarınız, birlikte verdiğiniz cevaplar ve konuştuklarınız.'**
  String get bizHistoryDetail;

  /// No description provided for @todayClosureTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın sizi yeni bir soru bekliyor.'**
  String get todayClosureTomorrow;

  /// No description provided for @exploreHeroEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam için'**
  String get exploreHeroEyebrow;

  /// No description provided for @weeklyInsightAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta {answers, plural, other{{answers} soruyu birlikte cevapladınız.}}'**
  String weeklyInsightAnswers(int answers);

  /// No description provided for @weeklyInsightSame.
  ///
  /// In tr, this message translates to:
  /// **'{same, plural, other{{same} tanesinde aynı yerdeydiniz.}}'**
  String weeklyInsightSame(int same);

  /// No description provided for @weeklyInsightPlay.
  ///
  /// In tr, this message translates to:
  /// **'{games, plural, other{Bu hafta birlikte {games} oyun oynadınız.}}'**
  String weeklyInsightPlay(int games);

  /// No description provided for @usCalendarDetail.
  ///
  /// In tr, this message translates to:
  /// **'Ritminiz, önemli günler ve planlar'**
  String get usCalendarDetail;

  /// No description provided for @discussNewMessages.
  ///
  /// In tr, this message translates to:
  /// **'Yeni mesajlar'**
  String get discussNewMessages;

  /// No description provided for @discussJumpLatest.
  ///
  /// In tr, this message translates to:
  /// **'En yeni mesaja git'**
  String get discussJumpLatest;

  /// No description provided for @profilePickCharacter.
  ///
  /// In tr, this message translates to:
  /// **'Ya da bir karakter seç'**
  String get profilePickCharacter;

  /// No description provided for @profileUseCharacter.
  ///
  /// In tr, this message translates to:
  /// **'{name} karakterini kullan'**
  String profileUseCharacter(String name);

  /// No description provided for @reactionGroupSpicy.
  ///
  /// In tr, this message translates to:
  /// **'Ateşli'**
  String get reactionGroupSpicy;

  /// No description provided for @reactionMore.
  ///
  /// In tr, this message translates to:
  /// **'Tüm emojiler'**
  String get reactionMore;

  /// No description provided for @bondStageCuriosity.
  ///
  /// In tr, this message translates to:
  /// **'Merak'**
  String get bondStageCuriosity;

  /// No description provided for @bondStageCloseness.
  ///
  /// In tr, this message translates to:
  /// **'Aşinalık'**
  String get bondStageCloseness;

  /// No description provided for @bondStageTrust.
  ///
  /// In tr, this message translates to:
  /// **'Anlayış'**
  String get bondStageTrust;

  /// No description provided for @bondStageSecureBase.
  ///
  /// In tr, this message translates to:
  /// **'Güven'**
  String get bondStageSecureBase;

  /// No description provided for @bondStageDeepBond.
  ///
  /// In tr, this message translates to:
  /// **'Derinlik'**
  String get bondStageDeepBond;

  /// No description provided for @bondStageLine.
  ///
  /// In tr, this message translates to:
  /// **'{stage} aşaması'**
  String bondStageLine(String stage);

  /// No description provided for @bondNextLine.
  ///
  /// In tr, this message translates to:
  /// **'{stage} aşamasına {n} soru kaldı'**
  String bondNextLine(int n, String stage);

  /// No description provided for @bondDeepest.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuda en derin aşamadasınız'**
  String get bondDeepest;

  /// No description provided for @bondHeroEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki adım'**
  String get bondHeroEyebrow;

  /// No description provided for @bondPlayNow.
  ///
  /// In tr, this message translates to:
  /// **'Hemen oyna'**
  String get bondPlayNow;

  /// No description provided for @bondAnother.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir konu'**
  String get bondAnother;

  /// No description provided for @bondPlaying.
  ///
  /// In tr, this message translates to:
  /// **'{game} · {n} soru'**
  String bondPlaying(String game, int n);

  /// No description provided for @bondKeepGoing.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek isterseniz'**
  String get bondKeepGoing;

  /// No description provided for @bondNextTopic.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki konu: {topic}'**
  String bondNextTopic(String topic);

  /// No description provided for @bondCoverSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{topic}, {stage}'**
  String bondCoverSemantics(String stage, String topic);

  /// No description provided for @journeyProgress.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total}'**
  String journeyProgress(int done, int total);

  /// No description provided for @journeyProgressSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Devam ediyor. Yanıtlanan soru: {done}, toplam: {total}'**
  String journeyProgressSemantics(int done, int total);

  /// No description provided for @guideHowIntro.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk, bir konuya tek soruyla değil, birkaç adımla birlikte bakmaktır.'**
  String get guideHowIntro;

  /// No description provided for @bondWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden bu?'**
  String get bondWhy;

  /// No description provided for @bondWhyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuyu neden önerdik?'**
  String get bondWhyTitle;

  /// No description provided for @bondWhyLead.
  ///
  /// In tr, this message translates to:
  /// **'Bir not ya da puan değil; yalnızca Atcha\'da birlikte yaptıklarınıza bakıyoruz.'**
  String get bondWhyLead;

  /// No description provided for @bondWhyKinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Az önce {topic} konusuna baktınız'**
  String bondWhyKinTitle(String topic);

  /// No description provided for @bondWhyKinDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu konu ona yakın duruyor.'**
  String get bondWhyKinDetail;

  /// No description provided for @bondWhyNearTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir sonraki aşamaya yakınsınız'**
  String get bondWhyNearTitle;

  /// No description provided for @bondWhyStartedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuya başlamıştınız'**
  String get bondWhyStartedTitle;

  /// No description provided for @bondWhyStartedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Şu an {stage} aşamasındasınız.'**
  String bondWhyStartedDetail(String stage);

  /// No description provided for @bondWhyFreshTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuya henüz bakmadınız'**
  String get bondWhyFreshTitle;

  /// No description provided for @bondWhyFreshDetail.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir konuyla başlamak da iyi gelebilir.'**
  String get bondWhyFreshDetail;

  /// No description provided for @bondWhyDeepestTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuda en derin aşamadasınız'**
  String get bondWhyDeepestTitle;

  /// No description provided for @bondWhyDeepestDetail.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz yine de dönüp bakabilirsiniz.'**
  String get bondWhyDeepestDetail;

  /// No description provided for @bondWhyVarietyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Öneri gün içinde değişir'**
  String get bondWhyVarietyTitle;

  /// No description provided for @bondWhyVarietyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Aklınıza yatmadıysa başka bir konuya geçebilirsiniz.'**
  String get bondWhyVarietyDetail;

  /// No description provided for @bondWhyClose.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get bondWhyClose;

  /// No description provided for @themesQuizzes.
  ///
  /// In tr, this message translates to:
  /// **'Quiz\'ler'**
  String get themesQuizzes;

  /// No description provided for @bondStarsNote.
  ///
  /// In tr, this message translates to:
  /// **'Yıldızlar, bu konuda birlikte ne kadar yol aldığınızı gösterir; bir not değildir.'**
  String get bondStarsNote;

  /// No description provided for @weeklyRankingName.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Sıralama Oyunu'**
  String get weeklyRankingName;

  /// No description provided for @weeklyEntryRankingLine.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta bir listeyi doğru sıraya dizmek ister misiniz? Sonra sonucu birlikte görürsünüz.'**
  String get weeklyEntryRankingLine;

  /// No description provided for @weeklyRankingHint.
  ///
  /// In tr, this message translates to:
  /// **'Sürükleyerek ya da oklarla sıralayabilirsiniz. En üstte, sizce listenin başında olan yer alsın.'**
  String get weeklyRankingHint;

  /// No description provided for @weeklyRankingExact.
  ///
  /// In tr, this message translates to:
  /// **'{count} tanesi tam yerinde'**
  String weeklyRankingExact(int count);

  /// No description provided for @weeklyRankingTruth.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek sıra'**
  String get weeklyRankingTruth;

  /// No description provided for @roundsAbout.
  ///
  /// In tr, this message translates to:
  /// **'{partnerName} hakkında'**
  String roundsAbout(String partnerName);

  /// No description provided for @todayRoundSize.
  ///
  /// In tr, this message translates to:
  /// **'{count} kart'**
  String todayRoundSize(int count);

  /// No description provided for @todayAnswerKept.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın saklandı'**
  String get todayAnswerKept;

  /// No description provided for @talkSheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konuşalım mı?'**
  String get talkSheetTitle;

  /// No description provided for @talkSheetLead.
  ///
  /// In tr, this message translates to:
  /// **'Bir konu yazabilir ya da bir saat seçebilirsin. {name} de görür.'**
  String talkSheetLead(String name);

  /// No description provided for @talkFieldTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get talkFieldTopic;

  /// No description provided for @talkFieldTime.
  ///
  /// In tr, this message translates to:
  /// **'Zaman'**
  String get talkFieldTime;

  /// No description provided for @talkTopicHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Hafta sonunu konuşalım'**
  String get talkTopicHint;

  /// No description provided for @talkWhenTonight.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam'**
  String get talkWhenTonight;

  /// No description provided for @talkWhenTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get talkWhenTomorrow;

  /// No description provided for @talkWhenPick.
  ///
  /// In tr, this message translates to:
  /// **'Saat seç'**
  String get talkWhenPick;

  /// No description provided for @talkSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get talkSave;

  /// No description provided for @talkAddSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak istediğin bir şey ekle'**
  String get talkAddSemantics;

  /// No description provided for @talkLaterChip.
  ///
  /// In tr, this message translates to:
  /// **'Sonra konuşalım mı?'**
  String get talkLaterChip;

  /// No description provided for @talkLaterSaved.
  ///
  /// In tr, this message translates to:
  /// **'Sonraya ayrıldı'**
  String get talkLaterSaved;

  /// No description provided for @talkCardTonight.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam'**
  String get talkCardTonight;

  /// No description provided for @talkCardToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get talkCardToday;

  /// No description provided for @talkCardTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get talkCardTomorrow;

  /// No description provided for @talkCardWanted.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak istediğiniz'**
  String get talkCardWanted;

  /// No description provided for @talkCardBackTo.
  ///
  /// In tr, this message translates to:
  /// **'Sonra dönelim dediğiniz'**
  String get talkCardBackTo;

  /// No description provided for @talkAtQuestion.
  ///
  /// In tr, this message translates to:
  /// **'{at} konuşalım mı?'**
  String talkAtQuestion(String at);

  /// No description provided for @talkRemove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get talkRemove;

  /// No description provided for @talkSaveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. Bir daha dener misin?'**
  String get talkSaveFailed;

  /// No description provided for @inboxTalkTopic.
  ///
  /// In tr, this message translates to:
  /// **'{name} konuşmak istediği bir konu bıraktı'**
  String inboxTalkTopic(String name);

  /// No description provided for @convoGuideLater.
  ///
  /// In tr, this message translates to:
  /// **'Bütün adımları bitirince burada konuşabilirsiniz.'**
  String get convoGuideLater;

  /// No description provided for @bondInvite.
  ///
  /// In tr, this message translates to:
  /// **'Birbirinizi bu konuda biraz daha tanımak ister misiniz?'**
  String get bondInvite;

  /// No description provided for @monthlyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz'**
  String get monthlyTitle;

  /// No description provided for @monthlyEntryEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz'**
  String get monthlyEntryEyebrow;

  /// No description provided for @monthlyEntryInviteBody.
  ///
  /// In tr, this message translates to:
  /// **'Sekiz kısa adım; önce ayrı ayrı, sonra birlikte. İsterseniz bir adımı atlayabilirsiniz.'**
  String get monthlyEntryInviteBody;

  /// No description provided for @monthlyEntryStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get monthlyEntryStart;

  /// No description provided for @monthlyEntryResumeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığınız yerden <i>devam</i> edebilirsiniz'**
  String get monthlyEntryResumeTitle;

  /// No description provided for @monthlyEntryResumeBody.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız kaydedildi; acele yok.'**
  String get monthlyEntryResumeBody;

  /// No description provided for @monthlyEntryResume.
  ///
  /// In tr, this message translates to:
  /// **'Devam edelim'**
  String get monthlyEntryResume;

  /// No description provided for @monthlyEntryWaitingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız <i>kapalı zarfta</i>'**
  String get monthlyEntryWaitingTitle;

  /// No description provided for @monthlyEntryWaitingBody.
  ///
  /// In tr, this message translates to:
  /// **'{partner} de bitirince birlikte açarsınız.'**
  String monthlyEntryWaitingBody(String partner);

  /// No description provided for @monthlyEntryOpenedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar <i>açıldı</i>'**
  String get monthlyEntryOpenedTitle;

  /// No description provided for @monthlyEntryOpenedBody.
  ///
  /// In tr, this message translates to:
  /// **'Aynı ayı iki bakıştan gördünüz.'**
  String get monthlyEntryOpenedBody;

  /// No description provided for @monthlyEntryOpened.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplara bakalım'**
  String get monthlyEntryOpened;

  /// No description provided for @monthlyEntryTalkTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte <i>konuşmak</i> ister misiniz?'**
  String get monthlyEntryTalkTitle;

  /// No description provided for @monthlyEntryTalkBody.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunuzda buradan devam edebilirsiniz.'**
  String get monthlyEntryTalkBody;

  /// No description provided for @monthlyEntryQuiet.
  ///
  /// In tr, this message translates to:
  /// **'{monthTo} dönüp bakmak için biraz daha vaktiniz var'**
  String monthlyEntryQuiet(String monthTo);

  /// No description provided for @monthlyEntryNotNow.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay değil'**
  String get monthlyEntryNotNow;

  /// No description provided for @monthlyIntroTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} nasıl <i>geçti?</i>'**
  String monthlyIntroTitle(String month);

  /// No description provided for @monthlyIntroBody.
  ///
  /// In tr, this message translates to:
  /// **'Her soruyu önce kendi başınıza yanıtlarsınız. Sonunda ikiniz birlikte açarsınız.'**
  String get monthlyIntroBody;

  /// No description provided for @monthlyIntroOpenUntil.
  ///
  /// In tr, this message translates to:
  /// **'{dateTo} kadar açık.'**
  String monthlyIntroOpenUntil(String dateTo);

  /// No description provided for @monthlyIntroStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get monthlyIntroStart;

  /// No description provided for @monthlyIntroLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra devam ederim'**
  String get monthlyIntroLater;

  /// No description provided for @monthlyIntroWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden bu?'**
  String get monthlyIntroWhy;

  /// No description provided for @monthlyWhyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neden bunu soruyoruz?'**
  String get monthlyWhyTitle;

  /// No description provided for @monthlyWhyHonest.
  ///
  /// In tr, this message translates to:
  /// **'Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil.'**
  String get monthlyWhyHonest;

  /// No description provided for @monthlyWhyIntro.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz, ayı birlikte hatırlamanız, birbirinizi dinlemeniz ve gelecek ay için küçük bir şey bulmanız için. Puan vermez, kimseyi kıyaslamaz; yalnızca ikinizin sözcükleri kalır.'**
  String get monthlyWhyIntro;

  /// No description provided for @monthlyWhyClose.
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get monthlyWhyClose;

  /// No description provided for @monthlyChapterAnswers.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar'**
  String get monthlyChapterAnswers;

  /// No description provided for @monthlyChapterEnvelope.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı zarf'**
  String get monthlyChapterEnvelope;

  /// No description provided for @monthlyChapterOpening.
  ///
  /// In tr, this message translates to:
  /// **'Açılış'**
  String get monthlyChapterOpening;

  /// No description provided for @monthlyChapterTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma'**
  String get monthlyChapterTalk;

  /// No description provided for @monthlyChapterSeal.
  ///
  /// In tr, this message translates to:
  /// **'Mühür'**
  String get monthlyChapterSeal;

  /// No description provided for @monthlyPathStep.
  ///
  /// In tr, this message translates to:
  /// **'{chapter} · {n} / {total}'**
  String monthlyPathStep(int n, int total, String chapter);

  /// No description provided for @monthlyPathSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz yolu: {chapter}'**
  String monthlyPathSemantics(String chapter);

  /// No description provided for @monthlyHeartHint.
  ///
  /// In tr, this message translates to:
  /// **'Doğru ya da yanlış yok; yalnızca bu ay nasıl hissettiğiniz.'**
  String get monthlyHeartHint;

  /// No description provided for @monthlyWordHint.
  ///
  /// In tr, this message translates to:
  /// **'Tek bir kelime'**
  String get monthlyWordHint;

  /// No description provided for @monthlyTextHint.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç kelime yeter'**
  String get monthlyTextHint;

  /// No description provided for @monthlyStarLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bunu konuşmak isterim'**
  String get monthlyStarLabel;

  /// No description provided for @monthlyPrivateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bende kalsın'**
  String get monthlyPrivateLabel;

  /// No description provided for @monthlyPrivateHint.
  ///
  /// In tr, this message translates to:
  /// **'Cevabınız açılışta görünmez.'**
  String get monthlyPrivateHint;

  /// No description provided for @monthlySkip.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruyu atla'**
  String get monthlySkip;

  /// No description provided for @monthlyNext.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get monthlyNext;

  /// No description provided for @monthlySend.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get monthlySend;

  /// No description provided for @monthlyStartersLabel.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz bunlardan biriyle başlayabilirsiniz:'**
  String get monthlyStartersLabel;

  /// No description provided for @monthlyStarter1.
  ///
  /// In tr, this message translates to:
  /// **'Bana çay yaptı'**
  String get monthlyStarter1;

  /// No description provided for @monthlyStarter2.
  ///
  /// In tr, this message translates to:
  /// **'Beni güldürdü'**
  String get monthlyStarter2;

  /// No description provided for @monthlyStarter3.
  ///
  /// In tr, this message translates to:
  /// **'Beni dinledi'**
  String get monthlyStarter3;

  /// No description provided for @monthlyStarter4.
  ///
  /// In tr, this message translates to:
  /// **'Bir şey fark etti'**
  String get monthlyStarter4;

  /// No description provided for @monthlyWaitTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız <i>kapalı zarfta</i>'**
  String get monthlyWaitTitle;

  /// No description provided for @monthlyWaitBody.
  ///
  /// In tr, this message translates to:
  /// **'{partner} de bitirince ikiniz birlikte açarsınız. Acele yok.'**
  String monthlyWaitBody(String partner);

  /// No description provided for @monthlyWaitPartner.
  ///
  /// In tr, this message translates to:
  /// **'{partner} yanıtlıyor'**
  String monthlyWaitPartner(String partner);

  /// No description provided for @monthlyWaitSteps.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} adım'**
  String monthlyWaitSteps(int done, int total);

  /// No description provided for @monthlyWaitLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra bakarım'**
  String get monthlyWaitLater;

  /// No description provided for @monthlyRevealTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar açıldı'**
  String get monthlyRevealTitle;

  /// No description provided for @monthlyGroupWord.
  ///
  /// In tr, this message translates to:
  /// **'Tek kelime'**
  String get monthlyGroupWord;

  /// No description provided for @monthlyGroupAppreciation.
  ///
  /// In tr, this message translates to:
  /// **'Takdir'**
  String get monthlyGroupAppreciation;

  /// No description provided for @monthlyGroupMoment.
  ///
  /// In tr, this message translates to:
  /// **'En güzel an'**
  String get monthlyGroupMoment;

  /// No description provided for @monthlyGroupPositions.
  ///
  /// In tr, this message translates to:
  /// **'İki bakış'**
  String get monthlyGroupPositions;

  /// No description provided for @monthlyGroupStress.
  ///
  /// In tr, this message translates to:
  /// **'Sizi yoranlar'**
  String get monthlyGroupStress;

  /// No description provided for @monthlyGroupOther.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın başka yanları'**
  String get monthlyGroupOther;

  /// No description provided for @monthlyVantageNear.
  ///
  /// In tr, this message translates to:
  /// **'Burada yakın duruyorsunuz.'**
  String get monthlyVantageNear;

  /// No description provided for @monthlyVantageApart.
  ///
  /// In tr, this message translates to:
  /// **'Burada farklı yerlerde duruyorsunuz.'**
  String get monthlyVantageApart;

  /// No description provided for @monthlyVantageHint.
  ///
  /// In tr, this message translates to:
  /// **'“Senin tarafında nasıldı?” diye sorabilirsiniz.'**
  String get monthlyVantageHint;

  /// No description provided for @monthlySameChoice.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de aynısını seçtiniz.'**
  String get monthlySameChoice;

  /// No description provided for @monthlyStarredBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} bunu konuşmak istiyor'**
  String monthlyStarredBy(String name);

  /// No description provided for @monthlyRevealNext.
  ///
  /// In tr, this message translates to:
  /// **'Bir konu seçin'**
  String get monthlyRevealNext;

  /// No description provided for @monthlyRevealEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay yan yana açılan cevap yok. İsterseniz yine de birlikte bir şey konuşabilirsiniz.'**
  String get monthlyRevealEmpty;

  /// No description provided for @monthlyYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get monthlyYou;

  /// No description provided for @monthlyTopicEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get monthlyTopicEyebrow;

  /// No description provided for @monthlyTopicTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay üzerine <i>konuşmak</i> ister misiniz?'**
  String get monthlyTopicTitle;

  /// No description provided for @monthlyTopicLead.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınızdan birkaç öneri; hiçbirini seçmeyebilirsiniz.'**
  String get monthlyTopicLead;

  /// No description provided for @monthlyReasonStarred.
  ///
  /// In tr, this message translates to:
  /// **'İşaretlediğiniz bir şey'**
  String get monthlyReasonStarred;

  /// No description provided for @monthlyReasonApart.
  ///
  /// In tr, this message translates to:
  /// **'Burada farklı yerlerde duruyorsunuz'**
  String get monthlyReasonApart;

  /// No description provided for @monthlyReasonTogether.
  ///
  /// In tr, this message translates to:
  /// **'Burada yakın duruyorsunuz'**
  String get monthlyReasonTogether;

  /// No description provided for @monthlyReasonMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın cevaplarından'**
  String get monthlyReasonMonth;

  /// No description provided for @monthlyTopicConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bunu konuşalım'**
  String get monthlyTopicConfirm;

  /// No description provided for @monthlyTopicNone.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay konuşmayalım'**
  String get monthlyTopicNone;

  /// No description provided for @monthlyTopicEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay için önerilecek bir konu yok. İsterseniz yine de oturup sohbet edebilirsiniz.'**
  String get monthlyTopicEmpty;

  /// No description provided for @monthlyTopicContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get monthlyTopicContinue;

  /// No description provided for @monthlyPauseEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte zaman'**
  String get monthlyPauseEyebrow;

  /// No description provided for @monthlyPauseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir yere <i>oturup</i> konuşmak ister misiniz?'**
  String get monthlyPauseTitle;

  /// No description provided for @monthlyPauseLead.
  ///
  /// In tr, this message translates to:
  /// **'Çözmek gerekmiyor. Birbirinizi duymak yeter.'**
  String get monthlyPauseLead;

  /// No description provided for @monthlyPauseTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konu: {topic}'**
  String monthlyPauseTopic(String topic);

  /// No description provided for @monthlyPauseNoTopic.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay bir konu seçmediniz. İsterseniz serbestçe sohbet edebilirsiniz.'**
  String get monthlyPauseNoTopic;

  /// No description provided for @monthlyPauseStarters.
  ///
  /// In tr, this message translates to:
  /// **'Buradan başlayabilirsiniz'**
  String get monthlyPauseStarters;

  /// No description provided for @monthlyPauseDone.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuk'**
  String get monthlyPauseDone;

  /// No description provided for @monthlyPauseLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get monthlyPauseLater;

  /// No description provided for @monthlyAfterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuktan <i>sonra</i>'**
  String get monthlyAfterTitle;

  /// No description provided for @monthlyAfterLead.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz küçük bir dilek ve küçük bir niyet bırakabilirsiniz. İkisi de boş kalabilir.'**
  String get monthlyAfterLead;

  /// No description provided for @monthlyAfterWish.
  ///
  /// In tr, this message translates to:
  /// **'Küçük bir dilek'**
  String get monthlyAfterWish;

  /// No description provided for @monthlyAfterWishHint.
  ///
  /// In tr, this message translates to:
  /// **'Eğer … olursa, … yaparız.'**
  String get monthlyAfterWishHint;

  /// No description provided for @monthlyAfterOffer.
  ///
  /// In tr, this message translates to:
  /// **'Küçük bir niyet'**
  String get monthlyAfterOffer;

  /// No description provided for @monthlyAfterOfferHint.
  ///
  /// In tr, this message translates to:
  /// **'Önümüzdeki ay onun için yapmak istediğim küçük bir şey'**
  String get monthlyAfterOfferHint;

  /// No description provided for @monthlyAfterShare.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostala eklensin'**
  String get monthlyAfterShare;

  /// No description provided for @monthlyAfterShareHint.
  ///
  /// In tr, this message translates to:
  /// **'Kapatırsanız yalnızca sizde kalır.'**
  String get monthlyAfterShareHint;

  /// No description provided for @monthlyAfterContinue.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostala geç'**
  String get monthlyAfterContinue;

  /// No description provided for @monthlyCardEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayın kartpostalı'**
  String get monthlyCardEyebrow;

  /// No description provided for @monthlyCardTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} <i>sizinle</i> geçti'**
  String monthlyCardTitle(String month);

  /// No description provided for @monthlyCardMonth.
  ///
  /// In tr, this message translates to:
  /// **'{month} kartpostalı'**
  String monthlyCardMonth(String month);

  /// No description provided for @monthlyCardKeep.
  ///
  /// In tr, this message translates to:
  /// **'Saklayın'**
  String get monthlyCardKeep;

  /// No description provided for @monthlyCardShare.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşın'**
  String get monthlyCardShare;

  /// No description provided for @monthlyCardPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Kelimeleriniz ve ayın bir sahnesi. Yalnızca ikinizin görebileceği bir yerde saklanır.'**
  String get monthlyCardPrivate;

  /// No description provided for @monthlyCardShareNote.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşırsanız yalnızca kartpostalda görünen sözcükler gider.'**
  String get monthlyCardShareNote;

  /// No description provided for @monthlyCardPromise.
  ///
  /// In tr, this message translates to:
  /// **'Söz'**
  String get monthlyCardPromise;

  /// No description provided for @monthlyCardTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuğunuz: {topic}'**
  String monthlyCardTopic(String topic);

  /// No description provided for @monthlyCardShareText.
  ///
  /// In tr, this message translates to:
  /// **'{month} kartpostalımız'**
  String monthlyCardShareText(String month);

  /// No description provided for @monthlySealNone.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuktan sonra mühürlenir.'**
  String get monthlySealNone;

  /// No description provided for @monthlySealHalf.
  ///
  /// In tr, this message translates to:
  /// **'Mührünüzün yarısı hazır. Mühür, ikiniz de konuştuğunuzu söylediğinizde tamamlanır.'**
  String get monthlySealHalf;

  /// No description provided for @monthlySealFull.
  ///
  /// In tr, this message translates to:
  /// **'Mühürlendi.'**
  String get monthlySealFull;

  /// No description provided for @monthlySealSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Mühür: {state}'**
  String monthlySealSemantics(String state);

  /// No description provided for @monthlySealStateNone.
  ///
  /// In tr, this message translates to:
  /// **'boş'**
  String get monthlySealStateNone;

  /// No description provided for @monthlySealStateHalf.
  ///
  /// In tr, this message translates to:
  /// **'yarım'**
  String get monthlySealStateHalf;

  /// No description provided for @monthlySealStateFull.
  ///
  /// In tr, this message translates to:
  /// **'tam'**
  String get monthlySealStateFull;

  /// No description provided for @monthlySumWords.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayı şöyle gördünüz'**
  String get monthlySumWords;

  /// No description provided for @monthlySumApart.
  ///
  /// In tr, this message translates to:
  /// **'Burada farklı yerlerde durmuş olabilirsiniz'**
  String get monthlySumApart;

  /// No description provided for @monthlySumMoment.
  ///
  /// In tr, this message translates to:
  /// **'En sevdiğiniz ortak an'**
  String get monthlySumMoment;

  /// No description provided for @monthlySumContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek istediğiniz'**
  String get monthlySumContinue;

  /// No description provided for @monthlySumReturn.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dönmek istediğiniz'**
  String get monthlySumReturn;

  /// No description provided for @monthlyBizEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay'**
  String get monthlyBizEyebrow;

  /// No description provided for @monthlyBizSealedTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} kartpostalınız <i>hazır</i>'**
  String monthlyBizSealedTitle(String month);

  /// No description provided for @monthlyBizSealedBody.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte baktığınız bir ay daha.'**
  String get monthlyBizSealedBody;

  /// No description provided for @monthlyBizHalfTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} kartpostalınız <i>hazır</i>'**
  String monthlyBizHalfTitle(String month);

  /// No description provided for @monthlyBizHalfBody.
  ///
  /// In tr, this message translates to:
  /// **'Mühür, ikiniz de konuştuğunuzda tamamlanır.'**
  String get monthlyBizHalfBody;

  /// No description provided for @monthlyBizOpenTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} kartpostalınız <i>açıldı</i>'**
  String monthlyBizOpenTitle(String month);

  /// No description provided for @monthlyBizOpenBody.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuğunuzda mühürlenir.'**
  String get monthlyBizOpenBody;

  /// No description provided for @monthlyBizDeck.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostallarımız'**
  String get monthlyBizDeck;

  /// No description provided for @monthlyBizDeckAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get monthlyBizDeckAll;

  /// No description provided for @monthlyBizMementosTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hatıralarımız'**
  String get monthlyBizMementosTitle;

  /// No description provided for @monthlyBizMementosDetail.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostallar, tamamladığınız yolculuklar ve özel günler.'**
  String get monthlyBizMementosDetail;

  /// No description provided for @monthlyMementosTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hatıralarımız'**
  String get monthlyMementosTitle;

  /// No description provided for @monthlyMementosLead.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte biriktirdiğiniz kartpostallar, yolculuklar ve özel günler.'**
  String get monthlyMementosLead;

  /// No description provided for @monthlyMementosEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hatıralarınız burada birikecek'**
  String get monthlyMementosEmptyTitle;

  /// No description provided for @monthlyMementosEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir ayı birlikte değerlendirdiğinizde ya da bir yolculuğu tamamladığınızda burada saklanır.'**
  String get monthlyMementosEmptyBody;

  /// No description provided for @monthlyMementoJourney.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğu tamamladınız'**
  String get monthlyMementoJourney;

  /// No description provided for @monthlyMementoJourneyBody.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte tamamladınız.'**
  String get monthlyMementoJourneyBody;

  /// No description provided for @monthlyMementoSealHalf.
  ///
  /// In tr, this message translates to:
  /// **'Mührün yarısı hazır'**
  String get monthlyMementoSealHalf;

  /// No description provided for @monthlyMementoSealOpen.
  ///
  /// In tr, this message translates to:
  /// **'Konuştuğunuzda mühürlenir'**
  String get monthlyMementoSealOpen;

  /// No description provided for @monthlyErrorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz açılamadı'**
  String get monthlyErrorTitle;

  /// No description provided for @monthlyNeedPartnerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz ikiniz için'**
  String get monthlyNeedPartnerTitle;

  /// No description provided for @monthlyNeedPartnerBody.
  ///
  /// In tr, this message translates to:
  /// **'Partneriniz bağlandığında ayı birlikte değerlendirebilirsiniz.'**
  String get monthlyNeedPartnerBody;

  /// No description provided for @monthlyClosedNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz, her ayın son günlerinde açılır.'**
  String get monthlyClosedNote;

  /// No description provided for @monthlyClosedAction.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get monthlyClosedAction;

  /// No description provided for @monthlySavedToast.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostal Biz’de saklandı'**
  String get monthlySavedToast;

  /// No description provided for @talkMoreSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Seçenekler'**
  String get talkMoreSemantics;

  /// No description provided for @monthlyWaitPrivate.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız yalnızca ikiniz de bitirince açılır'**
  String get monthlyWaitPrivate;

  /// No description provided for @weeklyQuietWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın ilk ortak anı burada görünecek.'**
  String get weeklyQuietWeek;

  /// No description provided for @monthlyBizIdleTitle.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın son günlerinde birlikte <i>dönüp bakabilirsiniz</i>'**
  String get monthlyBizIdleTitle;

  /// No description provided for @monthlyBizIdleBody.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınızdan ve iki kelimenizden bir kartpostal çıkar.'**
  String get monthlyBizIdleBody;

  /// No description provided for @memoriesSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte biriktirdikleriniz.'**
  String get memoriesSubtitle;

  /// No description provided for @memoriesPromptEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bir an ekleyin'**
  String get memoriesPromptEyebrow;

  /// No description provided for @memoriesEmptyHeadline.
  ///
  /// In tr, this message translates to:
  /// **'İlk anınızı birlikte <i>saklamak</i> ister misiniz?'**
  String get memoriesEmptyHeadline;

  /// No description provided for @konusLead.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınızın üzerine, kendi hızınızda.'**
  String get konusLead;

  /// No description provided for @konusEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Henüz konuşmadınız'**
  String get konusEmptyTitle;

  /// No description provided for @konusEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir cevabı açtığınızda, üzerine konuşmak için burada bir yer olur.'**
  String get konusEmptyBody;

  /// No description provided for @konusEmptyAction.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusuna git'**
  String get konusEmptyAction;

  /// No description provided for @konusPickedByPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} bu saati seçti'**
  String konusPickedByPartner(String name);

  /// No description provided for @konusPickedByMe.
  ///
  /// In tr, this message translates to:
  /// **'Bu saati siz seçtiniz'**
  String get konusPickedByMe;

  /// No description provided for @konusThreadMore.
  ///
  /// In tr, this message translates to:
  /// **'Seçenekler'**
  String get konusThreadMore;

  /// No description provided for @konusThreadBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get konusThreadBack;

  /// No description provided for @konusSendSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get konusSendSemantics;

  /// No description provided for @konusSavedLink.
  ///
  /// In tr, this message translates to:
  /// **'Kaydettiğiniz cevaplar'**
  String get konusSavedLink;

  /// No description provided for @konusFilterEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Bu türden bir konuşmanız henüz yok.'**
  String get konusFilterEmpty;

  /// No description provided for @welcomeAtTitle1.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için,\n<i>sakin</i> bir yer'**
  String get welcomeAtTitle1;

  /// No description provided for @welcomeAtBody1.
  ///
  /// In tr, this message translates to:
  /// **'Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.'**
  String get welcomeAtBody1;

  /// No description provided for @welcomeAtTitle2.
  ///
  /// In tr, this message translates to:
  /// **'Önce <i>kendi</i>\ncevabınız'**
  String get welcomeAtTitle2;

  /// No description provided for @welcomeAtBody2.
  ///
  /// In tr, this message translates to:
  /// **'Siz yazarken eşiniz göremez. Cevabınız mühürlü kalır.'**
  String get welcomeAtBody2;

  /// No description provided for @welcomeAtTitle3.
  ///
  /// In tr, this message translates to:
  /// **'Sonra <i>birlikte</i>\naçılır'**
  String get welcomeAtTitle3;

  /// No description provided for @welcomeAtBody3.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de yazınca cevaplar aynı anda açılır. Gülmek, şaşırmak, konuşmak size kalmış.'**
  String get welcomeAtBody3;

  /// No description provided for @welcomeAtTitle4.
  ///
  /// In tr, this message translates to:
  /// **'Hikâyeniz\n<i>birikir</i>'**
  String get welcomeAtTitle4;

  /// No description provided for @welcomeAtBody4.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplar, anılar ve önemli günler ikinize ait tek bir yerde toplanır.'**
  String get welcomeAtBody4;

  /// No description provided for @welcomeAtStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get welcomeAtStart;

  /// No description provided for @welcomeAtHaveAccount.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabım var'**
  String get welcomeAtHaveAccount;

  /// No description provided for @authCodeEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Giriş kodunuz'**
  String get authCodeEyebrow;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adınız'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingInviteBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir bağlantı paylaşın; o da katılınca sorular başlar. Beklerken tek başınıza da başlayabilirsiniz.'**
  String get onboardingInviteBody;

  /// No description provided for @connectEnterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Davet <i>kodunuzu</i> girin'**
  String get connectEnterTitle;

  /// No description provided for @connectLinkEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Davet bağlantınız'**
  String get connectLinkEyebrow;

  /// No description provided for @connectCopyLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kopyala'**
  String get connectCopyLink;

  /// No description provided for @connectValidUntilShort.
  ///
  /// In tr, this message translates to:
  /// **'Son gün: {date}'**
  String connectValidUntilShort(String date);

  /// No description provided for @connectSkipAlone.
  ///
  /// In tr, this message translates to:
  /// **'Önce tek başıma bakayım'**
  String get connectSkipAlone;

  /// No description provided for @connectHaveCode.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodum var'**
  String get connectHaveCode;

  /// No description provided for @connectShowInvite.
  ///
  /// In tr, this message translates to:
  /// **'Eşimi ben davet edeyim'**
  String get connectShowInvite;

  /// No description provided for @connectInviterEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Davet eden'**
  String get connectInviterEyebrow;

  /// No description provided for @exploreSearchLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get exploreSearchLabel;

  /// No description provided for @exploreSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Konu, oyun, yolculuk ya da buluşma fikri'**
  String get exploreSearchHint;

  /// No description provided for @exploreSearchEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Buna uyan bir şey bulamadık.'**
  String get exploreSearchEmpty;

  /// No description provided for @exploreSearchTopics.
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get exploreSearchTopics;

  /// No description provided for @exploreSearchGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get exploreSearchGames;

  /// No description provided for @exploreSearchJourneys.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar'**
  String get exploreSearchJourneys;

  /// No description provided for @exploreSearchIdeas.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma fikirleri'**
  String get exploreSearchIdeas;

  /// No description provided for @exploreTimeQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Bugün birbiriniz için ne kadar vaktiniz var?'**
  String get exploreTimeQuestion;

  /// No description provided for @exploreTimeEvening.
  ///
  /// In tr, this message translates to:
  /// **'Bir akşam'**
  String get exploreTimeEvening;

  /// No description provided for @exploreTimeSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü vakit: {label}'**
  String exploreTimeSemantics(String label);

  /// No description provided for @exploreQuickMeta.
  ///
  /// In tr, this message translates to:
  /// **'Üç dört soru, birkaç dakika'**
  String get exploreQuickMeta;

  /// No description provided for @exploreQuickMore.
  ///
  /// In tr, this message translates to:
  /// **'Tüm oyunlar'**
  String get exploreQuickMore;

  /// No description provided for @exploreTogetherTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get exploreTogetherTitle;

  /// No description provided for @exploreTogetherLead.
  ///
  /// In tr, this message translates to:
  /// **'Acele etmeden; canınız isteyince.'**
  String get exploreTogetherLead;

  /// No description provided for @exploreIdeaHours.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat'**
  String exploreIdeaHours(String hours);

  /// No description provided for @exploreIdeaMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String exploreIdeaMinutes(int count);

  /// No description provided for @bondRemaining.
  ///
  /// In tr, this message translates to:
  /// **'Birbirinizi bu konuda tanımak için {n} soru kaldı.'**
  String bondRemaining(int n);

  /// No description provided for @bondLess.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get bondLess;

  /// No description provided for @bondWhySheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Size bunu <i>önerdik</i>'**
  String get bondWhySheetTitle;

  /// No description provided for @bondWhyTimeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğiniz süreye uygun'**
  String get bondWhyTimeTitle;

  /// No description provided for @bondWhyTimeDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu tur yaklaşık {n} dakika sürer.'**
  String bondWhyTimeDetail(int n);

  /// No description provided for @bondStarsCaption.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte ne kadar yol aldığınızı gösterir; bir not değildir.'**
  String get bondStarsCaption;

  /// No description provided for @bondStagesSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Aşamalar: {stages}'**
  String bondStagesSemantics(String stages);

  /// No description provided for @themeEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get themeEyebrow;

  /// No description provided for @themeMoreLabel.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get themeMoreLabel;

  /// No description provided for @themesFilterTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neye bakmak istersiniz?'**
  String get themesFilterTitle;

  /// No description provided for @themesFilterLabel.
  ///
  /// In tr, this message translates to:
  /// **'Filtre'**
  String get themesFilterLabel;

  /// No description provided for @resultHeadlineSome.
  ///
  /// In tr, this message translates to:
  /// **'{total} sorunun <i>{same}</i>\naynı yerdeydiniz'**
  String resultHeadlineSome(String total, String same);

  /// No description provided for @resultHeadlineAll.
  ///
  /// In tr, this message translates to:
  /// **'<i>Hepsinde</i> aynı yerdeydiniz;\nnedenleri de aynı mı?'**
  String resultHeadlineAll(String total);

  /// No description provided for @resultHeadlineNone.
  ///
  /// In tr, this message translates to:
  /// **'Bu turda <i>farklı yerlerdeydiniz</i>'**
  String get resultHeadlineNone;

  /// No description provided for @resultHeadlineOneSame.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruda <i>aynı yerdeydiniz</i>'**
  String get resultHeadlineOneSame;

  /// No description provided for @resultHeadlineOneDiff.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruda <i>farklı yerlerdeydiniz</i>'**
  String get resultHeadlineOneDiff;

  /// No description provided for @resultHeadlineWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevapların <i>hazır</i>'**
  String get resultHeadlineWaiting;

  /// No description provided for @resultHeadlineOpen.
  ///
  /// In tr, this message translates to:
  /// **'İkinizin cevapları <i>yan yana</i>'**
  String get resultHeadlineOpen;

  /// No description provided for @resultLead.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir uyum puanı değil. Farklı cevaplar, birbirinizi tanımanın en kısa yolu.'**
  String get resultLead;

  /// No description provided for @resultLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get resultLater;

  /// No description provided for @resultMarkSame.
  ///
  /// In tr, this message translates to:
  /// **'Aynı yerdeydiniz'**
  String get resultMarkSame;

  /// No description provided for @resultMarkDifferent.
  ///
  /// In tr, this message translates to:
  /// **'Farklı yerdeydiniz'**
  String get resultMarkDifferent;

  /// No description provided for @resultNoteFrom.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {note}'**
  String resultNoteFrom(String name, String note);

  /// No description provided for @answerHint.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç cümle yeter; istersen tek bir kelime de olur.'**
  String get answerHint;

  /// No description provided for @answerLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra devam ederim'**
  String get answerLater;

  /// No description provided for @answerMoreWhy.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru neden burada?'**
  String get answerMoreWhy;

  /// No description provided for @answerSealedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cevabınız <i>kapalı zarfta</i>'**
  String get answerSealedTitle;

  /// No description provided for @answerSealedBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevaplayınca ikiniz birlikte açarsınız. Acele yok.'**
  String answerSealedBody(String name);

  /// No description provided for @answerSealedPanelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın mühürlendi'**
  String get answerSealedPanelTitle;

  /// No description provided for @answerSealedPanelBody.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca ikiniz açabilirsiniz'**
  String get answerSealedPanelBody;

  /// No description provided for @answerReadyTitle.
  ///
  /// In tr, this message translates to:
  /// **'İki zarf da <i>hazır</i>'**
  String get answerReadyTitle;

  /// No description provided for @revealStarterWhy.
  ///
  /// In tr, this message translates to:
  /// **'Neden bunu seçtin?'**
  String get revealStarterWhy;

  /// No description provided for @revealStarterRemind.
  ///
  /// In tr, this message translates to:
  /// **'Bana bir şey hatırlattı'**
  String get revealStarterRemind;

  /// No description provided for @revealReactHeart.
  ///
  /// In tr, this message translates to:
  /// **'Kalp bırak'**
  String get revealReactHeart;

  /// No description provided for @revealReactHand.
  ///
  /// In tr, this message translates to:
  /// **'Eller havada'**
  String get revealReactHand;

  /// No description provided for @revealReactBulb.
  ///
  /// In tr, this message translates to:
  /// **'Aklımda kaldı'**
  String get revealReactBulb;

  /// No description provided for @revealReactTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuşalım'**
  String get revealReactTalk;

  /// No description provided for @revealReactMore.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir tepki'**
  String get revealReactMore;

  /// No description provided for @revealReactPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} bu tepkiyi bıraktı'**
  String revealReactPartner(String name);

  /// No description provided for @monthlyEntryMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık 6 dakika'**
  String get monthlyEntryMinutes;

  /// No description provided for @monthlyTodayTitleReady.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz hazır'**
  String get monthlyTodayTitleReady;

  /// No description provided for @monthlyTodayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Biz'**
  String get monthlyTodayTitle;

  /// No description provided for @monthlyTodayMetaReady.
  ///
  /// In tr, this message translates to:
  /// **'6 dk · ayrı ayrı'**
  String get monthlyTodayMetaReady;

  /// No description provided for @monthlyTodayMetaContinue.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığınız yerden'**
  String get monthlyTodayMetaContinue;

  /// No description provided for @monthlyTodayMetaOpened.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte bakabilirsiniz'**
  String get monthlyTodayMetaOpened;

  /// No description provided for @monthlyTodayMetaTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma sizi bekliyor'**
  String get monthlyTodayMetaTalk;

  /// No description provided for @monthlyEyebrowWord.
  ///
  /// In tr, this message translates to:
  /// **'Tek kelime'**
  String get monthlyEyebrowWord;

  /// No description provided for @monthlyWordTitle.
  ///
  /// In tr, this message translates to:
  /// **'{month} tek kelimeyle <i>anlatsan?</i>'**
  String monthlyWordTitle(String month);

  /// No description provided for @monthlyWordNote.
  ///
  /// In tr, this message translates to:
  /// **'Sonra kartpostalınıza birlikte yazılır.'**
  String get monthlyWordNote;

  /// No description provided for @monthlyScaleNone.
  ///
  /// In tr, this message translates to:
  /// **'Cevabınız'**
  String get monthlyScaleNone;

  /// No description provided for @monthlySealedNote.
  ///
  /// In tr, this message translates to:
  /// **'Bu cevap yalnızca ikiniz de bitirince açılır.'**
  String get monthlySealedNote;

  /// No description provided for @monthlyWhyShort.
  ///
  /// In tr, this message translates to:
  /// **'Neden bunu soruyoruz?'**
  String get monthlyWhyShort;

  /// No description provided for @monthlyRevealStar.
  ///
  /// In tr, this message translates to:
  /// **'Aynı ayı iki <i>bakıştan</i> gördünüz'**
  String get monthlyRevealStar;

  /// No description provided for @monthlyRevealSame.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de aynı <i>kelimeyi</i> seçtiniz'**
  String get monthlyRevealSame;

  /// No description provided for @monthlyPrevCards.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kartpostallar'**
  String get monthlyPrevCards;

  /// No description provided for @monthlyDeckLead.
  ///
  /// In tr, this message translates to:
  /// **'Her ayın bir sahnesi ve iki kelime. Yukarı kaydırarak eskilere dönebilirsiniz.'**
  String get monthlyDeckLead;

  /// No description provided for @monthlyDeckEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostallarınız burada üst üste birikecek. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.'**
  String get monthlyDeckEmpty;

  /// No description provided for @yearBookTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bizim <i>yılımız</i>'**
  String get yearBookTitle;

  /// No description provided for @yearBookLead.
  ///
  /// In tr, this message translates to:
  /// **'Yılın sonunda kartpostallarınız küçük bir kitapta toplanır.'**
  String get yearBookLead;

  /// No description provided for @yearBookCount.
  ///
  /// In tr, this message translates to:
  /// **'{n} kartpostal'**
  String yearBookCount(int n);

  /// No description provided for @yearBookOpen.
  ///
  /// In tr, this message translates to:
  /// **'Aralık’ta tamamlanır'**
  String get yearBookOpen;

  /// No description provided for @yearBookClosed.
  ///
  /// In tr, this message translates to:
  /// **'Yıl tamamlandı'**
  String get yearBookClosed;

  /// No description provided for @yearBookPreview.
  ///
  /// In tr, this message translates to:
  /// **'Önizleyin'**
  String get yearBookPreview;

  /// No description provided for @yearBookEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Kartpostallarınız burada toplanacak. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.'**
  String get yearBookEmpty;

  /// No description provided for @yearBookFigures.
  ///
  /// In tr, this message translates to:
  /// **'Yılın rakamları'**
  String get yearBookFigures;

  /// No description provided for @yearBookPreviewEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Kitap önizlemesi'**
  String get yearBookPreviewEyebrow;

  /// No description provided for @yearBookPage.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa {n} / {total}'**
  String yearBookPage(int n, int total);

  /// No description provided for @yearBookPreviewNote.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca uygulamada, ikinizin görebileceği bir yerde durur.'**
  String get yearBookPreviewNote;

  /// No description provided for @yearBookCover.
  ///
  /// In tr, this message translates to:
  /// **'Kapak'**
  String get yearBookCover;

  /// No description provided for @jestEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Küçük bir jest'**
  String get jestEyebrow;

  /// No description provided for @jestTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün <i>küçük</i> bir şey?'**
  String get jestTitle;

  /// No description provided for @jestPaperEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz'**
  String get jestPaperEyebrow;

  /// No description provided for @jestFromWish.
  ///
  /// In tr, this message translates to:
  /// **'{name} bunu kartpostalınıza yazmıştı.'**
  String jestFromWish(String name);

  /// No description provided for @jestFromOffer.
  ///
  /// In tr, this message translates to:
  /// **'{name} bunu sizin için yapmak istemişti.'**
  String jestFromOffer(String name);

  /// No description provided for @jestDone.
  ///
  /// In tr, this message translates to:
  /// **'Yaptım'**
  String get jestDone;

  /// No description provided for @jestOther.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir fikir'**
  String get jestOther;

  /// No description provided for @jestNotToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün olmasın'**
  String get jestNotToday;

  /// No description provided for @jestDoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük <i>bu kadar</i> yeter'**
  String get jestDoneTitle;

  /// No description provided for @jestDoneBody.
  ///
  /// In tr, this message translates to:
  /// **'Bunu yalnızca siz bilirsiniz.'**
  String get jestDoneBody;

  /// No description provided for @jestEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün için bir <i>istek</i> yok'**
  String get jestEmptyTitle;

  /// No description provided for @jestEmptyBody.
  ///
  /// In tr, this message translates to:
  /// **'Bir ayı birlikte değerlendirdiğinizde, yazdığınız küçük istekler burada görünür.'**
  String get jestEmptyBody;

  /// No description provided for @jestTodayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Küçük bir jest'**
  String get jestTodayTitle;

  /// No description provided for @jestTodayMeta.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz · bir dakika'**
  String get jestTodayMeta;

  /// No description provided for @jestClose.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get jestClose;

  /// No description provided for @calBoardStreak.
  ///
  /// In tr, this message translates to:
  /// **'Ritminiz: <i>{streak}</i> gün'**
  String calBoardStreak(int streak);

  /// No description provided for @paywallBoardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte <i>daha fazlası</i>.'**
  String get paywallBoardTitle;

  /// No description provided for @paywallBoardActiveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atcha+ <i>açık</i>.'**
  String get paywallBoardActiveTitle;

  /// No description provided for @capsuleBoardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Zaman <i>kapsülü</i>'**
  String get capsuleBoardTitle;

  /// No description provided for @monthlyTalkStarter1.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay en çok hangi anımız aklında kaldı?'**
  String get monthlyTalkStarter1;

  /// No description provided for @monthlyTalkStarter2.
  ///
  /// In tr, this message translates to:
  /// **'Birbirimize daha çok vakit ayırmak için küçük bir şey ne olur?'**
  String get monthlyTalkStarter2;

  /// No description provided for @monthlyTalkStarter3.
  ///
  /// In tr, this message translates to:
  /// **'Seni en çok hangi anda yakın hissettim?'**
  String get monthlyTalkStarter3;

  /// No description provided for @monthlyWhySheetTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bunu <i>neden</i> soruyoruz?'**
  String get monthlyWhySheetTitle;

  /// No description provided for @bizCoupleNames.
  ///
  /// In tr, this message translates to:
  /// **'{me} <i>&</i> {partner}'**
  String bizCoupleNames(String me, String partner);

  /// No description provided for @todayGreetingName.
  ///
  /// In tr, this message translates to:
  /// **'{greeting}, <i>{name}</i>'**
  String todayGreetingName(String greeting, String name);

  /// No description provided for @todayHeadWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın <i>zarfta</i>'**
  String get todayHeadWaiting;

  /// No description provided for @todayHeadWaitingBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} de cevaplayınca ikiniz birlikte açarsınız. Acele yok.'**
  String todayHeadWaitingBody(String name);

  /// No description provided for @todayHeadPartner.
  ///
  /// In tr, this message translates to:
  /// **'<i>{name}</i> cevapladı'**
  String todayHeadPartner(String name);

  /// No description provided for @todayHeadPartnerBody.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende. İstediğin zaman.'**
  String get todayHeadPartnerBody;

  /// No description provided for @todayHeadReady.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de <i>cevapladınız</i>'**
  String get todayHeadReady;

  /// No description provided for @todayHeadReadyBody.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açmaya hazır. Acele yok.'**
  String get todayHeadReadyBody;

  /// No description provided for @todayInviteCaption.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarınız ikiniz de bitirince açılır'**
  String get todayInviteCaption;

  /// No description provided for @todayNext.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün devamı'**
  String get todayNext;

  /// No description provided for @todayDoneList.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamladıklarınız'**
  String get todayDoneList;

  /// No description provided for @todaySealedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın mühürlendi'**
  String get todaySealedTitle;

  /// No description provided for @todaySealedBody.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca ikiniz açabilirsiniz'**
  String get todaySealedBody;

  /// No description provided for @todayStartersEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmaya bir yerden başlamak için'**
  String get todayStartersEyebrow;

  /// No description provided for @todayStarterRemind.
  ///
  /// In tr, this message translates to:
  /// **'Bu bana bir şey hatırlattı'**
  String get todayStarterRemind;

  /// No description provided for @settingsGroupForYou.
  ///
  /// In tr, this message translates to:
  /// **'Sizin için'**
  String get settingsGroupForYou;

  /// No description provided for @settingsGroupData.
  ///
  /// In tr, this message translates to:
  /// **'Verileriniz'**
  String get settingsGroupData;

  /// No description provided for @settingsGroupHelp.
  ///
  /// In tr, this message translates to:
  /// **'Yardım'**
  String get settingsGroupHelp;

  /// No description provided for @settingsGroupPrefs.
  ///
  /// In tr, this message translates to:
  /// **'Tercihleriniz'**
  String get settingsGroupPrefs;

  /// No description provided for @settingsHelpRow.
  ///
  /// In tr, this message translates to:
  /// **'Destek ve geri bildirim'**
  String get settingsHelpRow;

  /// No description provided for @settingsSafetyRow.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik ve bildirme'**
  String get settingsSafetyRow;

  /// No description provided for @settingsStateOn.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get settingsStateOn;

  /// No description provided for @settingsStateOff.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get settingsStateOff;

  /// No description provided for @settingsReminderValue.
  ///
  /// In tr, this message translates to:
  /// **'{part} {time}'**
  String settingsReminderValue(String part, String time);

  /// No description provided for @settingsDayMorning.
  ///
  /// In tr, this message translates to:
  /// **'Sabah'**
  String get settingsDayMorning;

  /// No description provided for @settingsDayAfternoon.
  ///
  /// In tr, this message translates to:
  /// **'Öğleden sonra'**
  String get settingsDayAfternoon;

  /// No description provided for @settingsDayEvening.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get settingsDayEvening;

  /// No description provided for @askHeadline.
  ///
  /// In tr, this message translates to:
  /// **'Hangi <i>soruyu</i> sormak istersiniz?'**
  String get askHeadline;

  /// No description provided for @exploreTimeBusyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün yoğunum'**
  String get exploreTimeBusyTitle;

  /// No description provided for @exploreTimeBusyBody.
  ///
  /// In tr, this message translates to:
  /// **'Kısa, hafif bir şey yeter'**
  String get exploreTimeBusyBody;

  /// No description provided for @exploreTimeBalancedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli bir gün'**
  String get exploreTimeBalancedTitle;

  /// No description provided for @exploreTimeBalancedBody.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç dakikamızı ayırabiliriz'**
  String get exploreTimeBalancedBody;

  /// No description provided for @exploreTimeFreeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün tamamen partnerimin olabilirim'**
  String get exploreTimeFreeTitle;

  /// No description provided for @exploreTimeFreeBody.
  ///
  /// In tr, this message translates to:
  /// **'Uzun, derin bir şey olsun'**
  String get exploreTimeFreeBody;

  /// No description provided for @exploreJourneysDetail.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte, adım adım. Canınız isteyince'**
  String get exploreJourneysDetail;

  /// No description provided for @exploreIdeasDetail.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma ve gün fikirleri. İsterseniz bakın'**
  String get exploreIdeasDetail;

  /// No description provided for @guidesDoneSection.
  ///
  /// In tr, this message translates to:
  /// **'Tamamladıklarınız'**
  String get guidesDoneSection;

  /// No description provided for @deckQuizTitle.
  ///
  /// In tr, this message translates to:
  /// **'Quizler'**
  String get deckQuizTitle;

  /// No description provided for @deckGamesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get deckGamesTitle;

  /// No description provided for @deckJourneysTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar'**
  String get deckJourneysTitle;

  /// No description provided for @deckCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} seçenek'**
  String deckCount(int count);

  /// No description provided for @deckRandomStart.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele başla'**
  String get deckRandomStart;

  /// No description provided for @deckNextUp.
  ///
  /// In tr, this message translates to:
  /// **'Bu sefer: {name}'**
  String deckNextUp(String name);

  /// No description provided for @deckChoose.
  ///
  /// In tr, this message translates to:
  /// **'Kendim seçeyim'**
  String get deckChoose;

  /// No description provided for @deckChooseTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hangisini oynayalım?'**
  String get deckChooseTitle;

  /// No description provided for @deckChooseJourney.
  ///
  /// In tr, this message translates to:
  /// **'Hangi yolculuk?'**
  String get deckChooseJourney;

  /// No description provided for @celebrateStreakDays.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün üst üste'**
  String celebrateStreakDays(int count);

  /// No description provided for @celebrateStreakFirst.
  ///
  /// In tr, this message translates to:
  /// **'Seriniz bugün başladı'**
  String get celebrateStreakFirst;

  /// No description provided for @celebrateWellDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün de birlikteydiniz'**
  String get celebrateWellDone;

  /// No description provided for @celebrateLevelUp.
  ///
  /// In tr, this message translates to:
  /// **'Yeni yıldız: {stage}'**
  String celebrateLevelUp(String stage);

  /// No description provided for @celebrateLevelUpTopic.
  ///
  /// In tr, this message translates to:
  /// **'{topic} konusunda'**
  String celebrateLevelUpTopic(String topic);

  /// No description provided for @celebrateContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get celebrateContinue;

  /// No description provided for @celebrateSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Tebrikler. {line}'**
  String celebrateSemantics(String line);

  /// No description provided for @celebrateStreakUnit.
  ///
  /// In tr, this message translates to:
  /// **'gün üst üste'**
  String get celebrateStreakUnit;

  /// No description provided for @explorePlacesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar ve buluşma fikirleri'**
  String get explorePlacesTitle;

  /// No description provided for @explorePlacesButton.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuklar ve buluşma fikirleri'**
  String get explorePlacesButton;

  /// No description provided for @exploreSuggestEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Size bir öneri'**
  String get exploreSuggestEyebrow;

  /// No description provided for @exploreSuggestResumeEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığınız yer'**
  String get exploreSuggestResumeEyebrow;

  /// No description provided for @exploreSuggestStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get exploreSuggestStart;

  /// No description provided for @exploreSuggestIdea.
  ///
  /// In tr, this message translates to:
  /// **'Bir göz atalım'**
  String get exploreSuggestIdea;

  /// No description provided for @explorePlacesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Burada henüz bir şey yok.'**
  String get explorePlacesEmpty;

  /// No description provided for @explorePlacesOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer fikirler'**
  String get explorePlacesOther;

  /// No description provided for @answerDepthIdle.
  ///
  /// In tr, this message translates to:
  /// **'Yazdıkça yıldızlar dolar'**
  String get answerDepthIdle;

  /// No description provided for @answerDepthStars.
  ///
  /// In tr, this message translates to:
  /// **'{count} yıldızlı cevap'**
  String answerDepthStars(int count);

  /// No description provided for @answerDepthSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Cevabın ne kadar dolu olduğu'**
  String get answerDepthSemantics;

  /// No description provided for @flowBridgeEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Isınma tamam'**
  String get flowBridgeEyebrow;

  /// No description provided for @flowBridgeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sırada <i>günün sorusu</i>'**
  String get flowBridgeTitle;

  /// No description provided for @flowBridgeBody.
  ///
  /// In tr, this message translates to:
  /// **'Isınma cevapların mühürlendi. İstersen şimdi günün sorusuna geçebilirsin; cevaplarınız ikiniz de bitirince birlikte açılır.'**
  String get flowBridgeBody;

  /// No description provided for @flowBridgeNext.
  ///
  /// In tr, this message translates to:
  /// **'Soruya geç'**
  String get flowBridgeNext;

  /// No description provided for @flowBridgeLater.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get flowBridgeLater;

  /// No description provided for @todayFlowEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün turu'**
  String get todayFlowEyebrow;

  /// No description provided for @todayFlowMeta.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} adım · acele yok}}'**
  String todayFlowMeta(int count);

  /// No description provided for @todayFlowWarmup.
  ///
  /// In tr, this message translates to:
  /// **'Isınma · {game}'**
  String todayFlowWarmup(String game);

  /// No description provided for @todayFlowQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu'**
  String get todayFlowQuestion;

  /// No description provided for @todayFlowReveal.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açılış'**
  String get todayFlowReveal;

  /// No description provided for @todayFlowRevealWaiting.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de bitirince açılır'**
  String get todayFlowRevealWaiting;

  /// No description provided for @todayFlowRevealReady.
  ///
  /// In tr, this message translates to:
  /// **'Açılmaya hazır'**
  String get todayFlowRevealReady;

  /// No description provided for @todayFlowStart.
  ///
  /// In tr, this message translates to:
  /// **'Isınmayla başla'**
  String get todayFlowStart;

  /// No description provided for @todayFlowToQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Soruya geç'**
  String get todayFlowToQuestion;

  /// No description provided for @todayFlowBackToWarmup.
  ///
  /// In tr, this message translates to:
  /// **'Isınmaya dön'**
  String get todayFlowBackToWarmup;

  /// No description provided for @todayFlowClosureBody.
  ///
  /// In tr, this message translates to:
  /// **'Turu birlikte bitirdiniz. Asıl güzel kısım şimdi: cevaplarınız üzerine konuşmak.'**
  String get todayFlowClosureBody;

  /// No description provided for @todayRevealEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Günün sorusu · açıldı'**
  String get todayRevealEyebrow;

  /// No description provided for @todayEncore.
  ///
  /// In tr, this message translates to:
  /// **'İsterseniz bir tur daha'**
  String get todayEncore;

  /// No description provided for @todayThemeLine.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {theme} günü.'**
  String todayThemeLine(String theme);

  /// No description provided for @todayThemeMon.
  ///
  /// In tr, this message translates to:
  /// **'destek'**
  String get todayThemeMon;

  /// No description provided for @todayThemeTue.
  ///
  /// In tr, this message translates to:
  /// **'merak'**
  String get todayThemeTue;

  /// No description provided for @todayThemeWed.
  ///
  /// In tr, this message translates to:
  /// **'oyun'**
  String get todayThemeWed;

  /// No description provided for @todayThemeThu.
  ///
  /// In tr, this message translates to:
  /// **'takdir'**
  String get todayThemeThu;

  /// No description provided for @todayThemeFri.
  ///
  /// In tr, this message translates to:
  /// **'iyi haber'**
  String get todayThemeFri;

  /// No description provided for @todayThemeSat.
  ///
  /// In tr, this message translates to:
  /// **'yenilik'**
  String get todayThemeSat;

  /// No description provided for @todayThemeSun.
  ///
  /// In tr, this message translates to:
  /// **'anlam'**
  String get todayThemeSun;

  /// No description provided for @todayTomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın <i>{theme}</i> günü. Yeni bir tur sizi bekliyor.'**
  String todayTomorrow(String theme);

  /// No description provided for @todayWeekDays.
  ///
  /// In tr, this message translates to:
  /// **'P,S,Ç,P,C,C,P'**
  String get todayWeekDays;

  /// No description provided for @todayWeekSemantics.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta birlikte bir şey yaptığınız günler: {days}'**
  String todayWeekSemantics(String days);

  /// No description provided for @todayWeekSemanticsNone.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta yeni başlıyor.'**
  String get todayWeekSemanticsNone;

  /// No description provided for @todayFlowShortWarmup.
  ///
  /// In tr, this message translates to:
  /// **'Isınma'**
  String get todayFlowShortWarmup;

  /// No description provided for @todayFlowShortQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Soru'**
  String get todayFlowShortQuestion;

  /// No description provided for @todayFlowShortReveal.
  ///
  /// In tr, this message translates to:
  /// **'Açılış'**
  String get todayFlowShortReveal;

  /// No description provided for @echoEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Sözlerinizden'**
  String get echoEyebrow;

  /// No description provided for @echoOpen.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuşmayı yeniden aç'**
  String get echoOpen;

  /// No description provided for @echoLead.
  ///
  /// In tr, this message translates to:
  /// **'Bir zamanlar böyle demiştiniz. Bugün olsa ne derdiniz?'**
  String get echoLead;

  /// No description provided for @weeklyInsightDifferent.
  ///
  /// In tr, this message translates to:
  /// **'{different, plural, other{{different} tanesinde farklı yerdeydiniz; en güzel sohbetler orada.}}'**
  String weeklyInsightDifferent(int different);

  /// No description provided for @exploreContinueTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün sorusu {topic} konusundandı'**
  String exploreContinueTitle(String topic);

  /// No description provided for @exploreContinueMeta.
  ///
  /// In tr, this message translates to:
  /// **'Bu konuda bir tur daha ister misiniz?'**
  String get exploreContinueMeta;

  /// No description provided for @todayFullTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bugün <i>tam gün</i>'**
  String get todayFullTitle;

  /// No description provided for @todayFullBody.
  ///
  /// In tr, this message translates to:
  /// **'Üçünü de birlikte yaptınız. Bugün ikiniz için güzel bir gündü.'**
  String get todayFullBody;

  /// No description provided for @todayCountedBody.
  ///
  /// In tr, this message translates to:
  /// **'Bugün birlikte bir şey yaptınız, ritminiz sürüyor. Gerisi isterseniz burada.'**
  String get todayCountedBody;

  /// No description provided for @todayRhythm.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{Ritminiz: {count} gün}}'**
  String todayRhythm(int count);

  /// No description provided for @togetherEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam birlikte'**
  String get togetherEyebrow;

  /// No description provided for @togetherMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String togetherMinutes(int minutes);

  /// No description provided for @togetherAtHome.
  ///
  /// In tr, this message translates to:
  /// **'evde'**
  String get togetherAtHome;

  /// No description provided for @togetherOutside.
  ///
  /// In tr, this message translates to:
  /// **'dışarıda'**
  String get togetherOutside;

  /// No description provided for @togetherRemote.
  ///
  /// In tr, this message translates to:
  /// **'uzaktan da olur'**
  String get togetherRemote;

  /// No description provided for @togetherAnywhere.
  ///
  /// In tr, this message translates to:
  /// **'her yerde'**
  String get togetherAnywhere;

  /// No description provided for @togetherDone.
  ///
  /// In tr, this message translates to:
  /// **'Yaptık'**
  String get togetherDone;

  /// No description provided for @togetherSwap.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir fikir'**
  String get togetherSwap;

  /// No description provided for @togetherDidLine.
  ///
  /// In tr, this message translates to:
  /// **'Yaptınız. Bugün birlikte bir şey daha biriktirdiniz.'**
  String get togetherDidLine;

  /// No description provided for @togetherPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafını Geçmiş\'e ekle'**
  String get togetherPhoto;

  /// No description provided for @togetherUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get togetherUndo;

  /// No description provided for @todayFlowShortTogether.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam'**
  String get todayFlowShortTogether;

  /// No description provided for @todayFlowTogether.
  ///
  /// In tr, this message translates to:
  /// **'Bu akşam · {title}'**
  String todayFlowTogether(String title);

  /// No description provided for @togetherDoneShort.
  ///
  /// In tr, this message translates to:
  /// **'Yaptınız'**
  String get togetherDoneShort;

  /// No description provided for @todayFlowQuestionSealed.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın mühürlendi · {name} bekleniyor'**
  String todayFlowQuestionSealed(String name);

  /// No description provided for @todayFlowWarmupOptional.
  ///
  /// In tr, this message translates to:
  /// **'Isınmayı bitir, istersen'**
  String get todayFlowWarmupOptional;

  /// No description provided for @todayMonthDays.
  ///
  /// In tr, this message translates to:
  /// **'Bu ay birlikte {count} gün'**
  String todayMonthDays(int count);

  /// No description provided for @togetherOnCall.
  ///
  /// In tr, this message translates to:
  /// **'telefonda da olur'**
  String get togetherOnCall;

  /// No description provided for @flagHintRed.
  ///
  /// In tr, this message translates to:
  /// **'Olmaz'**
  String get flagHintRed;

  /// No description provided for @flagHintGrey.
  ///
  /// In tr, this message translates to:
  /// **'Duruma göre'**
  String get flagHintGrey;

  /// No description provided for @flagHintGreen.
  ///
  /// In tr, this message translates to:
  /// **'Çok iyi'**
  String get flagHintGreen;

  /// No description provided for @stageLivesApart.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı evlerde yaşıyoruz'**
  String get stageLivesApart;

  /// No description provided for @todayThemeTonight.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {theme} günü. Bu akşam: {title}.'**
  String todayThemeTonight(String theme, String title);

  /// No description provided for @todayFlowSeeTonight.
  ///
  /// In tr, this message translates to:
  /// **'Bu arada bu akşama göz at'**
  String get todayFlowSeeTonight;

  /// No description provided for @todayFlowShortJourney.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get todayFlowShortJourney;

  /// No description provided for @todayFlowJourney.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk · {title}'**
  String todayFlowJourney(String title);

  /// No description provided for @todayFlowSeeJourney.
  ///
  /// In tr, this message translates to:
  /// **'Bu arada yolculuk adımına göz at'**
  String get todayFlowSeeJourney;

  /// No description provided for @todayTopicLine.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün konusu: {topic}'**
  String todayTopicLine(String topic);

  /// No description provided for @todayJourneyEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuktan bir adım'**
  String get todayJourneyEyebrow;

  /// No description provided for @todayJourneyStart.
  ///
  /// In tr, this message translates to:
  /// **'Adıma geç'**
  String get todayJourneyStart;

  /// No description provided for @todayJourneyFresh.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk · tek soru'**
  String todayJourneyFresh(int minutes);

  /// No description provided for @todayJourneyOpened.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte açtınız'**
  String get todayJourneyOpened;

  /// No description provided for @todayJourneyPartner.
  ///
  /// In tr, this message translates to:
  /// **'{name} cevapladı · sıra sende'**
  String todayJourneyPartner(String name);

  /// No description provided for @quizTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Quizi'**
  String get quizTitle;

  /// No description provided for @quizUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın quizi henüz hazır değil. Biraz sonra yeniden bakabilirsiniz.'**
  String get quizUnavailable;

  /// No description provided for @quizAnother.
  ///
  /// In tr, this message translates to:
  /// **'Bir quiz daha'**
  String get quizAnother;

  /// No description provided for @quizPartnerReady.
  ///
  /// In tr, this message translates to:
  /// **'{name} hazır'**
  String quizPartnerReady(String name);

  /// No description provided for @quizArrived.
  ///
  /// In tr, this message translates to:
  /// **'{name} geldi'**
  String quizArrived(String name);

  /// No description provided for @quizMeta.
  ///
  /// In tr, this message translates to:
  /// **'{size} seçenek · {total} eşleşme'**
  String quizMeta(int size, int total);

  /// No description provided for @quizProgress.
  ///
  /// In tr, this message translates to:
  /// **'{played}/{total} eşleşme'**
  String quizProgress(int played, int total);

  /// No description provided for @quizFinal.
  ///
  /// In tr, this message translates to:
  /// **'Final'**
  String get quizFinal;

  /// No description provided for @quizSemi.
  ///
  /// In tr, this message translates to:
  /// **'Yarı final'**
  String get quizSemi;

  /// No description provided for @quizQuarter.
  ///
  /// In tr, this message translates to:
  /// **'Çeyrek final'**
  String get quizQuarter;

  /// No description provided for @quizLast.
  ///
  /// In tr, this message translates to:
  /// **'Son {size}'**
  String quizLast(int size);

  /// No description provided for @quizStatusReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get quizStatusReady;

  /// No description provided for @quizStatusHere.
  ///
  /// In tr, this message translates to:
  /// **'Burada'**
  String get quizStatusHere;

  /// No description provided for @quizStatusInvited.
  ///
  /// In tr, this message translates to:
  /// **'Davet gitti'**
  String get quizStatusInvited;

  /// No description provided for @quizStatusAway.
  ///
  /// In tr, this message translates to:
  /// **'Henüz gelmedi'**
  String get quizStatusAway;

  /// No description provided for @quizHow.
  ///
  /// In tr, this message translates to:
  /// **'Her eşleşmede iki seçenek var. İkiniz aynısını seçince o seçenek bir sonraki tura geçer; ayrı düşerseniz biraz konuşup birlikte karar verirsiniz.'**
  String get quizHow;

  /// No description provided for @quizReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get quizReady;

  /// No description provided for @quizReadyWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Sen hazırsın; {name} hazır olunca başlıyor.'**
  String quizReadyWaiting(String name);

  /// No description provided for @quizApart.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı düştünüz. Biraz konuşunca biriniz fikrini değiştirebilir; isterseniz yazı tura da olur.'**
  String get quizApart;

  /// No description provided for @quizWaitingPick.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz seçmedi…'**
  String quizWaitingPick(String name);

  /// No description provided for @quizPartnerPicked.
  ///
  /// In tr, this message translates to:
  /// **'{name} seçimini yaptı. Sıra sende.'**
  String quizPartnerPicked(String name);

  /// No description provided for @quizPickHint.
  ///
  /// In tr, this message translates to:
  /// **'Hangisi sizin için daha önemli? Seçtiğin kartta yüzün belirir.'**
  String get quizPickHint;

  /// No description provided for @quizVs.
  ///
  /// In tr, this message translates to:
  /// **'ya da'**
  String get quizVs;

  /// No description provided for @quizChampionEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın kazananı'**
  String get quizChampionEyebrow;

  /// No description provided for @quizChampionBody.
  ///
  /// In tr, this message translates to:
  /// **'İkinizin birlikte seçtiği. Neden bu olduğunu konuşmak ister misiniz?'**
  String get quizChampionBody;

  /// No description provided for @quizEntryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın quizi bitti. Bir tane daha ister misiniz?'**
  String get quizEntryAgain;

  /// No description provided for @quizEntryDone.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın kazananı: {champion}. Bir tane daha?'**
  String quizEntryDone(String champion);

  /// No description provided for @quizEntryContinue.
  ///
  /// In tr, this message translates to:
  /// **'Yarım kalan quiziniz kaldığı yerden devam ediyor.'**
  String get quizEntryContinue;

  /// No description provided for @quizEntryLine.
  ///
  /// In tr, this message translates to:
  /// **'İki seçenek, tek kazanan. Her turu ikiniz birlikte seçiyorsunuz.'**
  String get quizEntryLine;

  /// No description provided for @quizInvitedBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni Haftanın Quizi’ne çağırıyor'**
  String quizInvitedBy(String name);

  /// No description provided for @quizJoin.
  ///
  /// In tr, this message translates to:
  /// **'Geliyorum'**
  String get quizJoin;

  /// No description provided for @inboxQuizInvite.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni Haftanın Quizi’ne çağırdı'**
  String inboxQuizInvite(String name);

  /// No description provided for @capsuleNudgeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bir zaman kapsülüne koymak ister misin?'**
  String get capsuleNudgeTitle;

  /// No description provided for @capsuleNudgeQuiz.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın seçimini kapsülü açtığınız gün okumak çok tatlı olur.'**
  String get capsuleNudgeQuiz;

  /// No description provided for @capsuleNudgeBody.
  ///
  /// In tr, this message translates to:
  /// **'Az önce paylaştıklarınız tazeyken gelecekteki ikinize birkaç satır yazmaya ne dersin?'**
  String get capsuleNudgeBody;

  /// No description provided for @capsuleNudgeTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konu önerisi: {title}'**
  String capsuleNudgeTopic(String title);

  /// No description provided for @capsuleNudgeButton.
  ///
  /// In tr, this message translates to:
  /// **'Kapsüle yazayım'**
  String get capsuleNudgeButton;

  /// No description provided for @capsuleTopicLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ne hakkında yazmak istersin?'**
  String get capsuleTopicLabel;

  /// No description provided for @capsuleTopicOwn.
  ///
  /// In tr, this message translates to:
  /// **'Kendi konum'**
  String get capsuleTopicOwn;

  /// No description provided for @capsuleTopicOwnHint.
  ///
  /// In tr, this message translates to:
  /// **'Konun ne olsun?'**
  String get capsuleTopicOwnHint;

  /// No description provided for @todayTomorrowTopic.
  ///
  /// In tr, this message translates to:
  /// **'Yarın <i>yeni bir konu</i>. Yeni bir tur sizi bekliyor.'**
  String get todayTomorrowTopic;

  /// No description provided for @quizCoin.
  ///
  /// In tr, this message translates to:
  /// **'Yazı tura atalım'**
  String get quizCoin;

  /// No description provided for @capsuleMomentQuizTitle.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Quizi’nden'**
  String get capsuleMomentQuizTitle;

  /// No description provided for @capsuleMomentQuizPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta quizde birlikte “{champion}” seçtik; bunu açtığımızda…'**
  String capsuleMomentQuizPrompt(String champion);

  /// No description provided for @todayQuizWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Haftanın Quizi bu hafta sizi bekliyor'**
  String get todayQuizWaiting;

  /// No description provided for @todayQuizWaitingCta.
  ///
  /// In tr, this message translates to:
  /// **'Quize göz at'**
  String get todayQuizWaitingCta;

  /// No description provided for @quizReactionSerious.
  ///
  /// In tr, this message translates to:
  /// **'Ciddi misin?'**
  String get quizReactionSerious;

  /// No description provided for @quizReactionConvince.
  ///
  /// In tr, this message translates to:
  /// **'İkna et beni'**
  String get quizReactionConvince;

  /// No description provided for @quizReactionYours.
  ///
  /// In tr, this message translates to:
  /// **'Tamam, seninki olsun'**
  String get quizReactionYours;

  /// No description provided for @quizReactionFrom.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {text}'**
  String quizReactionFrom(String name, String text);

  /// No description provided for @quizReactionSent.
  ///
  /// In tr, this message translates to:
  /// **'Gönderildi'**
  String get quizReactionSent;

  /// No description provided for @quizApartHint.
  ///
  /// In tr, this message translates to:
  /// **'Ayrı yerlerdeyseniz telefonda konuşarak oynamak çok daha keyifli.'**
  String get quizApartHint;

  /// No description provided for @todayFlowWarmupContinue.
  ///
  /// In tr, this message translates to:
  /// **'Isınmayı bitir · {done}/{total}'**
  String todayFlowWarmupContinue(int done, int total);

  /// No description provided for @todayNextJourney.
  ///
  /// In tr, this message translates to:
  /// **'Sırada: yolculuktan bir adım'**
  String get todayNextJourney;

  /// No description provided for @settingsSceneFigures.
  ///
  /// In tr, this message translates to:
  /// **'Sahnelerde Hilo & Selo'**
  String get settingsSceneFigures;

  /// No description provided for @settingsSceneFiguresDetail.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken sahnelerde bir çift yerine küçük kâğıt nesneler görünür. Yalnızca bu telefonda.'**
  String get settingsSceneFiguresDetail;

  /// No description provided for @quizChampionCoin.
  ///
  /// In tr, this message translates to:
  /// **'Finali yazı tura seçti. Sizce doğru mu seçti?'**
  String get quizChampionCoin;

  /// No description provided for @boardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atchapoly'**
  String get boardTitle;

  /// No description provided for @boardEntryLine.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz için bir masa oyunu: zar, kart ve biraz cesaret.'**
  String get boardEntryLine;

  /// No description provided for @boardLockedLineMine.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkinler için; Yakınlık paketi ikinizde de açık olunca başlar.'**
  String get boardLockedLineMine;

  /// No description provided for @boardLockedLinePartner.
  ///
  /// In tr, this message translates to:
  /// **'Senin tarafın açık; {name} da Yakınlık paketini açınca başlar.'**
  String boardLockedLinePartner(String name);

  /// No description provided for @boardLockedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Atchapoly 18+'**
  String get boardLockedTitle;

  /// No description provided for @boardLockedBodyMine.
  ///
  /// In tr, this message translates to:
  /// **'Oyunda yakın kartlar ve pozisyon çizimleri var. Ayarlar’daki “Yakınlık paketi (18+)” ikinizde de açık olunca buradan başlar.'**
  String get boardLockedBodyMine;

  /// No description provided for @boardLockedBodyPartner.
  ///
  /// In tr, this message translates to:
  /// **'Senin tarafın açık. {name} da Ayarlar’dan “Yakınlık paketi (18+)”i açınca oyun buradan başlar.'**
  String boardLockedBodyPartner(String name);

  /// No description provided for @boardLockedSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlara git'**
  String get boardLockedSettings;

  /// No description provided for @boardIntro.
  ///
  /// In tr, this message translates to:
  /// **'Zar atılır, taş ilerler. Her karede iki seçenek çıkar; biri seçilir, yapılır, puanı yazılır.'**
  String get boardIntro;

  /// No description provided for @boardLength.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar sürsün?'**
  String get boardLength;

  /// No description provided for @boardLengthShort.
  ///
  /// In tr, this message translates to:
  /// **'Kısa · 20 puan'**
  String get boardLengthShort;

  /// No description provided for @boardLengthMid.
  ///
  /// In tr, this message translates to:
  /// **'Orta · 30 puan'**
  String get boardLengthMid;

  /// No description provided for @boardLengthLong.
  ///
  /// In tr, this message translates to:
  /// **'Uzun · 45 puan'**
  String get boardLengthLong;

  /// No description provided for @boardOpen.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu kur'**
  String get boardOpen;

  /// No description provided for @boardConsent.
  ///
  /// In tr, this message translates to:
  /// **'Pas her zaman var; oyun istendiği an biter.'**
  String get boardConsent;

  /// No description provided for @boardTurnNow.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get boardTurnNow;

  /// No description provided for @boardAlev.
  ///
  /// In tr, this message translates to:
  /// **'{alev}/{target} puan'**
  String boardAlev(int alev, int target);

  /// No description provided for @boardLobbyLine.
  ///
  /// In tr, this message translates to:
  /// **'İkiniz de hazır olunca başlıyor.'**
  String get boardLobbyLine;

  /// No description provided for @boardReadyYes.
  ///
  /// In tr, this message translates to:
  /// **'hazır'**
  String get boardReadyYes;

  /// No description provided for @boardReadyNo.
  ///
  /// In tr, this message translates to:
  /// **'bekleniyor'**
  String get boardReadyNo;

  /// No description provided for @boardReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get boardReady;

  /// No description provided for @boardNotReady.
  ///
  /// In tr, this message translates to:
  /// **'Hazır değilim'**
  String get boardNotReady;

  /// No description provided for @boardInvite.
  ///
  /// In tr, this message translates to:
  /// **'{name} oyuna çağır'**
  String boardInvite(String name);

  /// No description provided for @boardInviteSent.
  ///
  /// In tr, this message translates to:
  /// **'Davet gitti'**
  String get boardInviteSent;

  /// No description provided for @boardInvitedBy.
  ///
  /// In tr, this message translates to:
  /// **'{name} seni Atchapoly’ye çağırıyor'**
  String boardInvitedBy(String name);

  /// No description provided for @boardRoll.
  ///
  /// In tr, this message translates to:
  /// **'Zarı at'**
  String get boardRoll;

  /// No description provided for @boardWaitingRoll.
  ///
  /// In tr, this message translates to:
  /// **'Sıra {name} için'**
  String boardWaitingRoll(String name);

  /// No description provided for @boardWaitingResolve.
  ///
  /// In tr, this message translates to:
  /// **'{name} seçiyor…'**
  String boardWaitingResolve(String name);

  /// No description provided for @boardGained.
  ///
  /// In tr, this message translates to:
  /// **'{name} +{gain} puan'**
  String boardGained(String name, int gain);

  /// No description provided for @boardAgainLine.
  ///
  /// In tr, this message translates to:
  /// **'{name} bir kez daha atıyor'**
  String boardAgainLine(String name);

  /// No description provided for @boardDeckAtes.
  ///
  /// In tr, this message translates to:
  /// **'Ateş kartı'**
  String get boardDeckAtes;

  /// No description provided for @boardDeckSoru.
  ///
  /// In tr, this message translates to:
  /// **'Soru kartı'**
  String get boardDeckSoru;

  /// No description provided for @boardDeckCesaret.
  ///
  /// In tr, this message translates to:
  /// **'Cesaret kartı'**
  String get boardDeckCesaret;

  /// No description provided for @boardDeckPoz.
  ///
  /// In tr, this message translates to:
  /// **'Yakın poz'**
  String get boardDeckPoz;

  /// No description provided for @boardCage.
  ///
  /// In tr, this message translates to:
  /// **'Kafes'**
  String get boardCage;

  /// No description provided for @boardCageWait.
  ///
  /// In tr, this message translates to:
  /// **'{name} Kafes’te: bir çift atarsa çıkar, değilse bir tur daha bekler.'**
  String boardCageWait(String name);

  /// No description provided for @boardFirstEyebrow.
  ///
  /// In tr, this message translates to:
  /// **'İlk zar'**
  String get boardFirstEyebrow;

  /// No description provided for @boardFirst.
  ///
  /// In tr, this message translates to:
  /// **'Oyun başladı. İlk zar {name} için.'**
  String boardFirst(String name);

  /// No description provided for @boardMovedBack.
  ///
  /// In tr, this message translates to:
  /// **'{steps} kare geri gittin'**
  String boardMovedBack(int steps);

  /// No description provided for @boardMovedForward.
  ///
  /// In tr, this message translates to:
  /// **'{steps} kare ileri gittin'**
  String boardMovedForward(int steps);

  /// No description provided for @boardStartBonus.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç’tan geçtin: +{bonus} puan'**
  String boardStartBonus(int bonus);

  /// No description provided for @boardMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dakika'**
  String boardMinutes(int minutes);

  /// No description provided for @boardAltLabel.
  ///
  /// In tr, this message translates to:
  /// **'İçkisiz'**
  String get boardAltLabel;

  /// No description provided for @boardDone.
  ///
  /// In tr, this message translates to:
  /// **'Yaptık'**
  String get boardDone;

  /// No description provided for @boardSip.
  ///
  /// In tr, this message translates to:
  /// **'Yerine {sip} yudum'**
  String boardSip(int sip);

  /// No description provided for @boardSkip.
  ///
  /// In tr, this message translates to:
  /// **'Pas'**
  String get boardSkip;

  /// No description provided for @boardOk.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get boardOk;

  /// No description provided for @boardWinner.
  ///
  /// In tr, this message translates to:
  /// **'{name} kazandı'**
  String boardWinner(String name);

  /// No description provided for @boardFinalCard.
  ///
  /// In tr, this message translates to:
  /// **'Final kartı'**
  String get boardFinalCard;

  /// No description provided for @boardNewGame.
  ///
  /// In tr, this message translates to:
  /// **'Yeni oyun'**
  String get boardNewGame;

  /// No description provided for @boardLeaveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Oyunu bitir?'**
  String get boardLeaveTitle;

  /// No description provided for @boardLeaveBody.
  ///
  /// In tr, this message translates to:
  /// **'Oyun ikiniz için de biter. İstediğiniz zaman yenisini kurabilirsiniz.'**
  String get boardLeaveBody;

  /// No description provided for @boardLeaveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get boardLeaveConfirm;

  /// No description provided for @boardJoin.
  ///
  /// In tr, this message translates to:
  /// **'Geliyorum'**
  String get boardJoin;

  /// No description provided for @boardMinimize.
  ///
  /// In tr, this message translates to:
  /// **'Tahtaya bak'**
  String get boardMinimize;

  /// No description provided for @boardOpenCard.
  ///
  /// In tr, this message translates to:
  /// **'Seçeneklere dön · {label}'**
  String boardOpenCard(String label);

  /// No description provided for @boardYourTurn.
  ///
  /// In tr, this message translates to:
  /// **'Sıra sende'**
  String get boardYourTurn;

  /// No description provided for @boardTurnOf.
  ///
  /// In tr, this message translates to:
  /// **'Sıra {name} için'**
  String boardTurnOf(String name);

  /// No description provided for @boardTheirTurn.
  ///
  /// In tr, this message translates to:
  /// **'Sırası'**
  String get boardTheirTurn;

  /// No description provided for @boardChoose.
  ///
  /// In tr, this message translates to:
  /// **'Hangisi?'**
  String get boardChoose;

  /// No description provided for @boardPoints.
  ///
  /// In tr, this message translates to:
  /// **'+{points} puan'**
  String boardPoints(int points);

  /// No description provided for @boardPickedDone.
  ///
  /// In tr, this message translates to:
  /// **'Yaptık'**
  String get boardPickedDone;

  /// No description provided for @boardPickFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir seçenek'**
  String get boardPickFirst;

  /// No description provided for @boardOptionDare.
  ///
  /// In tr, this message translates to:
  /// **'Cesaret'**
  String get boardOptionDare;

  /// No description provided for @boardTileStart.
  ///
  /// In tr, this message translates to:
  /// **'BAŞLA'**
  String get boardTileStart;

  /// No description provided for @boardTileCage.
  ///
  /// In tr, this message translates to:
  /// **'KAFES'**
  String get boardTileCage;

  /// No description provided for @boardTileRest.
  ///
  /// In tr, this message translates to:
  /// **'MOLA'**
  String get boardTileRest;

  /// No description provided for @boardTileGoCage.
  ///
  /// In tr, this message translates to:
  /// **'KAFESE'**
  String get boardTileGoCage;

  /// No description provided for @boardTileAtes.
  ///
  /// In tr, this message translates to:
  /// **'ATEŞ'**
  String get boardTileAtes;

  /// No description provided for @boardTileSoru.
  ///
  /// In tr, this message translates to:
  /// **'SORU'**
  String get boardTileSoru;

  /// No description provided for @boardTileCesaret.
  ///
  /// In tr, this message translates to:
  /// **'CESARET'**
  String get boardTileCesaret;

  /// No description provided for @boardTilePoz.
  ///
  /// In tr, this message translates to:
  /// **'POZ'**
  String get boardTilePoz;

  /// No description provided for @boardTileTask.
  ///
  /// In tr, this message translates to:
  /// **'GÖREV'**
  String get boardTileTask;

  /// No description provided for @boardTileAgain.
  ///
  /// In tr, this message translates to:
  /// **'TEKRAR'**
  String get boardTileAgain;

  /// No description provided for @boardTileSwap.
  ///
  /// In tr, this message translates to:
  /// **'DEĞİŞ'**
  String get boardTileSwap;

  /// No description provided for @boardTileBack.
  ///
  /// In tr, this message translates to:
  /// **'GERİ {steps}'**
  String boardTileBack(int steps);

  /// No description provided for @boardTileForward.
  ///
  /// In tr, this message translates to:
  /// **'İLERİ {steps}'**
  String boardTileForward(int steps);

  /// No description provided for @boardPozLabel.
  ///
  /// In tr, this message translates to:
  /// **'Pozisyon {n}'**
  String boardPozLabel(int n);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'pt',
    'tr',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
