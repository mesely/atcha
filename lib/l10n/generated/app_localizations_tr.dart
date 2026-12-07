// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Atcha HS';

  @override
  String usCoupleNames(String me, String partner) {
    return '$me & $partner';
  }

  @override
  String usDaysTogetherLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gündür birlikte',
      one: 'Hikâyenizin ilk günü',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gündür birlikte',
      one: 'Hikâyenizin ilk günü',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return '$number. gününüze $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return '$number. yılınıza $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return '$number. gününüz yarın';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return '$number. yılınız yarın';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Burası ikinizin.';

  @override
  String get usSoloMessage => 'Partnerin katılınca anılarınız burada olacak.';

  @override
  String get usSoloAction => 'Partnerini davet et';

  @override
  String get timelineDailyQuestion => 'Günün sorusu';

  @override
  String get timelineToneLight => 'Hafif';

  @override
  String get timelineToneDeep => 'Derin';

  @override
  String get timelineToneFlirty => 'Flörtöz';

  @override
  String get timelineGame => 'Oyun';

  @override
  String get timelineMemoryTrip => 'Seyahat';

  @override
  String get timelineMemoryDate => 'Buluşma';

  @override
  String get timelineMemoryHome => 'Ev';

  @override
  String get timelineMemoryMilestone => 'Dönüm noktası';

  @override
  String timelineMemoryByPartner(String name) {
    return '$name ekledi';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soruyu birlikte cevapladınız.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'En çok $pack hakkında konuştunuz.';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'Seçmeli sorularda $same/$total aynı şeyi seçtiniz.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anı eklediniz.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oyun tamamladınız.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number.';
  }

  @override
  String get milestoneStoryStartLabel => 'gün · Hikâyeniz başladı';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gün · Atcha\'da buluştunuz',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'Atcha\'da buluştunuz';

  @override
  String get milestoneDayLabel => 'gününüz';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'yılınız',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'soruyu birlikte cevapladınız',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'İlk';

  @override
  String get milestoneFirstAnswerLabel => 'cevabınız';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yıl',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'önce bugün';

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
  String get answerHiddenAnswered => 'Cevaplandı';

  @override
  String get revealCompleted => 'Cevaplar açıldı';

  @override
  String get statusSending => 'Gönderiliyor';

  @override
  String get statusSent => 'Gönderildi';

  @override
  String get statusWaiting => 'Bağlantı bekleniyor';

  @override
  String get statusFailed => 'Gönderilemedi';

  @override
  String get statusOffline => 'Çevrimdışı';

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
  String get failureAlreadyConnected => 'Zaten bir partnerle bağlısın.';

  @override
  String get failureAlreadyRevealed => 'Cevaplar açıldı, artık değiştirilemez.';

  @override
  String get failurePremiumRequired => 'Bu, Atcha+ ile açılıyor.';

  @override
  String get failureFreeLimitReached => 'Bugünlük ücretsiz turlar bitti.';

  @override
  String get failurePartnerRequired =>
      'Bunun için partnerinin de katılması gerekiyor.';

  @override
  String get failureToneNotEnabled =>
      'Flörtöz içerikler şu an kapalı. Ayarlar\'dan açabilirsin.';

  @override
  String get failureTooManyPhotos => 'Fotoğraf sınırına ulaştınız.';

  @override
  String get failureRateLimited => 'Birkaç dakika sonra tekrar dene.';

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
  String get authEmailTitle => 'E-posta ile <i>başlayalım</i>';

  @override
  String get authEmailBody => 'Sana 6 haneli bir kod göndereceğiz. Şifre yok.';

  @override
  String get authEmailLabel => 'E-posta adresin';

  @override
  String get authEmailHint => 'ad@ornek.com';

  @override
  String get authEmailInvalid => 'Bu adres eksik görünüyor.';

  @override
  String get authSendCode => 'Kodu gönder';

  @override
  String get authOrDivider => 'ya da';

  @override
  String get authContinueApple => 'Apple ile devam et';

  @override
  String get authContinueGoogle => 'Google ile devam et';

  @override
  String get authPrivacyNote => 'Adresini yalnızca giriş için kullanırız.';

  @override
  String get authRateLimited =>
      'Kısa sürede birkaç kez kod istendi. Bir dakika sonra yeniden deneyebilirsiniz.';

  @override
  String get authProviderFailed =>
      'Giriş tamamlanamadı. Tekrar deneyebilir ya da e-postanızla devam edebilirsiniz.';

  @override
  String get authCodeTitle => 'Kodun <i>yolda</i>';

  @override
  String get authCodeSentTo => '6 haneli kodu bu adrese gönderdik:';

  @override
  String get authCodeFieldLabel => '6 haneli giriş kodu';

  @override
  String get authCodeWrong => 'Bu kod tutmadı ya da süresi doldu.';

  @override
  String get authVerify => 'Doğrula';

  @override
  String get authResend => 'Yeni kod gönder';

  @override
  String authResendIn(int seconds) {
    return 'Yeni kod $seconds sn sonra';
  }

  @override
  String get authCodeResent => 'Yeni kodu gönderdik.';

  @override
  String get authChangeEmail => 'E-postayı değiştir';

  @override
  String get authCodeSpamHint => 'Gelmediyse spam klasörüne de bakabilirsin.';

  @override
  String get onboardingBack => 'Geri';

  @override
  String get onboardingNameTitle => 'Sana nasıl <i>seslenelim</i>?';

  @override
  String get onboardingNameBody => 'Partnerin seni bu adla görecek.';

  @override
  String get onboardingNameHint => 'Adın';

  @override
  String get onboardingUsTitle => 'Ne zamandır <i>birliktesiniz</i>?';

  @override
  String get onboardingUsBody =>
      'Özel günlerinizi biz hatırlatalım. Bu tarihi yalnızca ikiniz görürsünüz.';

  @override
  String get onboardingDateLabel => 'Başlangıç tarihiniz';

  @override
  String get onboardingDatePlaceholder => 'Bir tarih seçin';

  @override
  String onboardingDateValue(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String onboardingDaysTogether(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gün',
      zero: 'Bugün',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'Ne zaman başladı?';

  @override
  String get onboardingLongDistance => 'Uzak mesafe ilişkisi';

  @override
  String get onboardingLongDistanceDetail =>
      'Farklı şehirlerde ya da ülkelerde yaşıyorsanız.';

  @override
  String get onboardingLater => 'Tarihi sonra eklerim';

  @override
  String get onboardingConnectTitle => 'Partnerini <i>davet</i> et';

  @override
  String get connectTitle => 'Partnerini <i>davet</i> et';

  @override
  String get connectInviteBody => 'Partnerin katılınca burada görünür.';

  @override
  String get connectEnterBody => 'Partnerinin gönderdiği kodu yaz.';

  @override
  String connectCodeSemantics(String code) {
    return 'Davet kodu $code';
  }

  @override
  String get connectCopied => 'Kopyalandı';

  @override
  String get connectShare => 'Bağlantıyı paylaş';

  @override
  String get connectShareAgain => 'Yeniden paylaş';

  @override
  String get connectShareSubject => 'Atcha HS daveti';

  @override
  String connectShareMessage(String link, String code) {
    return 'Sana Atcha HS\'te bir soru bıraktım. Sen de cevaplayınca ikimizinki birlikte açılacak: $link\nKodumuz: $code';
  }

  @override
  String get connectRegenerate => 'Yeni bağlantı oluştur';

  @override
  String get connectRegenerated =>
      'Yeni bağlantınız hazır. Öncekiyle artık katılınamaz.';

  @override
  String get connectCancelInvite => 'Daveti iptal et';

  @override
  String get connectCancelTitle => 'Davet iptal edilsin mi?';

  @override
  String get connectCancelBody =>
      'Bu bağlantıyla artık kimse katılamaz. İstediğiniz zaman yenisini oluşturabilirsiniz.';

  @override
  String get connectCancelKeep => 'Kalsın';

  @override
  String get connectCancelled => 'Davet iptal edildi.';

  @override
  String get connectNoInvite => 'Şu an açık bir davetiniz yok.';

  @override
  String get connectCreate => 'Davet bağlantısı oluştur';

  @override
  String get connectViewInvite => 'Daveti gör';

  @override
  String get connectCodeFieldLabel => 'Davet kodu';

  @override
  String connectInvitedYou(String name) {
    return '<i>$name</i> sana bir soru bıraktı.';
  }

  @override
  String get connectInvitedYouAnonymous => 'Sana bir soru bırakıldı.';

  @override
  String get connectJoinBody =>
      'Sen de cevaplayınca ikinizin cevabı birlikte açılır.';

  @override
  String get connectJoin => 'Katıl';

  @override
  String get connectOtherCode => 'Başka bir kod gir';

  @override
  String get joinProblemInvalidTitle => 'Bu davet artık geçerli değil.';

  @override
  String get joinProblemInvalidBody => 'Yeni bir kod isteyebilirsiniz.';

  @override
  String get joinProblemMalformedTitle => 'Bu bir davet kodu değil.';

  @override
  String get joinProblemMalformedBody =>
      'Kodlar 8 karakterdir; 0, O, 1 ve I harflerini içermez. Kodu bir kez daha kontrol eder misiniz?';

  @override
  String get joinProblemExpiredTitle => 'Bu davetin süresi dolmuş.';

  @override
  String get joinAskNewCode => 'Eşinizden yeni bir kod isteyebilirsiniz.';

  @override
  String get joinProblemOwnTitle => 'Bu sizin davetiniz.';

  @override
  String get joinProblemOwnBody =>
      'Bu bağlantıyı eşinize gönderin; katıldığında bağlanacaksınız.';

  @override
  String get joinProblemOwnAction => 'Davetimi göster';

  @override
  String get joinProblemConnectedTitle => 'Zaten bağlısınız.';

  @override
  String get joinProblemConnectedBody =>
      'Yeni bir davete katılmak için önce Ayarlar\'dan mevcut bağlantıyı sonlandırmanız gerekir.';

  @override
  String get joinProblemUnavailableTitle => 'Bu kod başka bir çifte ait.';

  @override
  String get joinProblemRateLimitedTitle => 'Biraz ara verelim.';

  @override
  String get joinProblemRateLimitedBody =>
      'Kısa sürede çok sayıda kod denendi. Biraz sonra yeniden deneyebilirsiniz.';

  @override
  String get joinProblemOfflineTitle => 'Bağlantı yok.';

  @override
  String get joinProblemOfflineBody =>
      'İnternete bağlanınca tekrar deneyebilirsiniz.';

  @override
  String get joinBackToToday => 'Bugün\'e dön';

  @override
  String get joinSignedOutTitle => 'Bir davetle <i>geldiniz</i>';

  @override
  String get joinSignedOutBody =>
      'Önce giriş yapın. Ardından kimin davet ettiğini görüp tek dokunuşla katılabilirsiniz.';

  @override
  String get joinSignIn => 'Giriş yap';

  @override
  String get joinChecking => 'Davet kontrol ediliyor';

  @override
  String get connectedTitle => '<i>Bağlandınız</i>.';

  @override
  String connectedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String connectedDaysTogether(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gündür birliktesiniz.',
      zero: 'Hikâyeniz bugün başlıyor.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Eski alanınız <i>geri geldi</i>';

  @override
  String get connectedRestoredBody =>
      'Birlikte biriktirdikleriniz kaldığı yerde duruyor.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you ve $partner';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get placeholderBody => 'Bu sayfa hazırlanıyor.';

  @override
  String get todayEyebrowToday => 'Bugün';

  @override
  String get answerToneLight => 'Hafif';

  @override
  String get answerToneDeep => 'Derin';

  @override
  String get answerToneFlirty => 'Flörtöz';

  @override
  String get todayAnswer => 'Cevapla';

  @override
  String lockedPartnerToo(String name, String too) {
    return '$name $too cevapladı.';
  }

  @override
  String get answerScaleMiddle => 'Tam ortada';

  @override
  String get todayReveal => 'Cevapları aç';

  @override
  String get todayInvite => 'Partnerini davet et';

  @override
  String get todayEmptyTitle => 'Bugünün sorusu yolda.';

  @override
  String get todayEmptyBody => 'Biraz sonra burada olacak.';

  @override
  String get answerTextHint => 'Aklından geçeni yaz…';

  @override
  String get answerWhoMe => 'Ben';

  @override
  String get answerEdit => 'Düzenle';

  @override
  String get answerSaveEdit => 'Kaydet';

  @override
  String get answerDiscardTitle => 'Değişiklikler silinsin mi?';

  @override
  String get answerDiscardBody => 'Önceki cevabın kalır.';

  @override
  String get answerDiscardConfirm => 'Değişiklikleri sil';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get openTitle => 'Açık sorular';

  @override
  String get openSubtitle =>
      'Son 30 günden, henüz birlikte açmadığınız sorular.';

  @override
  String openStatusPartner(String name) {
    return '$name cevapladı';
  }

  @override
  String get openStatusMine => 'Cevabın hazır';

  @override
  String get openStatusNone => 'Henüz cevap yok';

  @override
  String get openEmptyTitle => 'Hepsi açıldı.';

  @override
  String get openEmptyBody => 'Son 30 günün bütün sorularını birlikte açtınız.';

  @override
  String get answerNotFoundTitle => 'Bu soru açılamıyor.';

  @override
  String get answerNotFoundBody =>
      'Bağlantı eskimiş ya da hatalı olabilir. Bugünün sorusu seni bekliyor.';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get playSoloTitle => 'Oyunlar ikiniz için.';

  @override
  String get playSoloMessage =>
      'Partnerin katılınca birlikte oynayabilirsiniz.';

  @override
  String get playSoloAction => 'Partnerini davet et';

  @override
  String get playStart => 'Oyna';

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'Ücretsiz planda günde $count tur oynayabilirsiniz.';
  }

  @override
  String get playLoadErrorTitle => 'Oyunlar yüklenemedi.';

  @override
  String get playModeMatch => 'Aynı soru, iki cevap';

  @override
  String get playModeWho => 'İkinizden biri';

  @override
  String get gamePackMixed => 'Karışık';

  @override
  String get gamePackLockedHint => 'Atcha+ ile açılır';

  @override
  String get gameLinePredict =>
      'İkiniz de kendinizi anlatırsınız; farklar sohbeti açar.';

  @override
  String get gameLineWhoMore =>
      'Sen mi, o mu? İkiniz de seçersiniz, sonra yan yana bakarsınız.';

  @override
  String get gameLineThisOrThat => 'Hızlı ikilikler. Aynı tarafta mısınız?';

  @override
  String get gameLineWouldYouRather =>
      'İki seçenek, bir tercih. Asıl sohbet, nedeninde.';

  @override
  String get gameLineWhatWouldYouDo =>
      'Küçük senaryolar. İkiniz de kendi yolunuzu seçersiniz, sonra karşılaştırırsınız.';

  @override
  String get gameLineHizliTur =>
      'Hızlı ikilikler; ilk aklınıza gelen en doğrusu.';

  @override
  String get gameLineRedGreen =>
      'Durumlar ve bayraklar: kırmızı, gri ya da yeşil. Asıl mesele, nedeni.';

  @override
  String get gameLineBizeGore =>
      'Her durum için karar sizin: bize uyar mı, konuşalım mı, yoksa bize göre değil mi?';

  @override
  String get gameLineFarkEttim =>
      'Onda fark ettiğin güzel bir şey ve bunun onun hakkında söyledikleri.';

  @override
  String get gameFreeLimitAction => 'Atcha+\'a bakın';

  @override
  String get gameInviteAction => 'Partnerini davet et';

  @override
  String get gameNotFoundTitle => 'Bu oyun artık yok.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return '$total sorudan $index. soru';
  }

  @override
  String get sessionNext => 'Devam';

  @override
  String get sessionSend => 'Gönder';

  @override
  String get sessionWaitingTitle => 'Senin turun tamam.';

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Oyna\'ya dön';

  @override
  String get sessionSending => 'Gönderiliyor';

  @override
  String get answerQueuedOffline => 'Bağlantı gelince gönderilir';

  @override
  String get sessionNotFoundTitle => 'Bu tur açılamıyor.';

  @override
  String get sessionNotFoundBody => 'Bağlantı eskimiş ya da hatalı olabilir.';

  @override
  String get sessionLoadErrorTitle => 'Tur yüklenemedi.';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get ideasTitle => 'Buluşma fikirleri';

  @override
  String get ideasPlaceAll => 'Hepsi';

  @override
  String get ideasSavedFilter => 'Kaydedilenler';

  @override
  String get ideasSave => 'Kaydet';

  @override
  String get ideasSavedState => 'Kaydedildi';

  @override
  String get ideasEmptyTitle => 'Bu seçimle fikir yok.';

  @override
  String get ideasEmptyMessage =>
      'Bir filtreyi kaldırınca daha fazlası görünür.';

  @override
  String get ideasClearFilters => 'Filtreleri temizle';

  @override
  String get ideasSavedEmptyTitle => 'Henüz kaydettiğiniz bir fikir yok.';

  @override
  String get ideasSavedEmptyMessage =>
      'Beğendiğiniz fikri kaydedin; ikiniz de burada ve Biz\'de görürsünüz.';

  @override
  String get ideasLoadErrorTitle => 'Fikirler yüklenemedi.';

  @override
  String get ideasTagEvde => 'Evde';

  @override
  String get ideasTagDisarida => 'Dışarıda';

  @override
  String get ideasTagUcretsiz => 'Ücretsiz';

  @override
  String get ideasTagDusukButce => 'Düşük bütçe';

  @override
  String get ideasTagOrtaButce => 'Orta bütçe';

  @override
  String get ideasTagKisa => 'Kısa';

  @override
  String get ideasTagSpontane => 'Spontane';

  @override
  String get ideasTagRomantik => 'Romantik';

  @override
  String get ideasTagEglenceli => 'Eğlenceli';

  @override
  String get ideasTagYemek => 'Yemek';

  @override
  String get ideasTagKultur => 'Kültür';

  @override
  String get ideasTagUzakMesafe => 'Uzak mesafe';

  @override
  String get timelineIdeaSavedByMe => 'Sen kaydettin';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return '$name kaydetti';
  }

  @override
  String get memoryNewTitle => 'Yeni anı';

  @override
  String get memoryEditTitle => 'Anıyı düzenle';

  @override
  String get memoryFieldTitle => 'Başlık';

  @override
  String get memoryTitleHint => 'İlk konserimiz';

  @override
  String get memoryFieldDate => 'Ne zaman';

  @override
  String get memoryDateSheetTitle => 'Ne zaman oldu?';

  @override
  String get memoryFieldCategory => 'Ne tür bir anı?';

  @override
  String get memoryCategoryMoment => 'An';

  @override
  String get memoryCategoryOther => 'Diğer';

  @override
  String get memoryFieldLocation => 'Yer (isteğe bağlı)';

  @override
  String get memoryLocationHint => 'Kadıköy rıhtımı';

  @override
  String get memoryLocationNote =>
      'Sadece yazdığın kadarı kaydedilir; konum bilgisi alınmaz.';

  @override
  String get memoryFieldBody => 'Hikâyesi (isteğe bağlı)';

  @override
  String get memoryBodyHint => 'O gün aklınızda kalanlar…';

  @override
  String get memoryPhotosTitle => 'Fotoğraflar';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Fotoğraf ekle';

  @override
  String get memoryRemovePhoto => 'Fotoğrafı kaldır';

  @override
  String get memoryPhotoPrivacy =>
      'Fotoğraflar sadece ikinize görünür. Yüklemeden önce konum ve cihaz bilgileri silinir.';

  @override
  String get memoryPhotoUploading => 'Yükleniyor';

  @override
  String get memoryPhotoFailed => 'Yüklenemedi';

  @override
  String get memoryPhotoRetry => 'Tekrar dene';

  @override
  String get memoryPhotoUnreadable =>
      'Bu fotoğraf açılamadı. Başka bir tane dene.';

  @override
  String get memoryPhotoTooLarge => 'Bu fotoğraf çok büyük.';

  @override
  String get memoryPhotoPermission =>
      'Fotoğraflarına erişim izni yok. Ayarlar\'dan Atcha HS için fotoğraf iznini açabilirsin.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anı kaydedildi; $count fotoğraf yüklenemedi.',
      one: 'Anı kaydedildi; 1 fotoğraf yüklenemedi.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Kaydet';

  @override
  String get memoryDone => 'Bitti';

  @override
  String get memorySaved => 'Anı kaydedildi.';

  @override
  String get memoryDiscardTitle => 'Değişiklikler silinsin mi?';

  @override
  String get memoryDiscardBody => 'Kaydetmediğin değişiklikler kaybolacak.';

  @override
  String get memoryDiscardConfirm => 'Değişiklikleri sil';

  @override
  String get memoryDeleteTitle => 'Bu anı silinsin mi?';

  @override
  String get memoryDeleteBody =>
      'Fotoğraflarıyla birlikte ikiniz için de silinir. Geri alınamaz.';

  @override
  String get memoryDeleteConfirm => 'Anıyı sil';

  @override
  String get memoryEditAction => 'Düzenle';

  @override
  String get memoryDeleteAction => 'Sil';

  @override
  String get memoryNotFoundTitle => 'Bu anı artık yok.';

  @override
  String get memoryNotFoundBody => 'Silinmiş ya da bu alana ait olmayabilir.';

  @override
  String get memoryLoadErrorTitle => 'Anı yüklenemedi.';

  @override
  String memoryPhotoOf(int index) {
    return '$index. fotoğraf';
  }

  @override
  String get datesTitle => 'Önemli günler';

  @override
  String get datesAdd => 'Gün ekle';

  @override
  String get datesEmptyTitle => 'Henüz bir gün eklemediniz.';

  @override
  String get datesEmptyMessage =>
      'Doğum günleri, ilk buluşmanız… Yaklaşınca hatırlatırız.';

  @override
  String get datesKindAnniversary => 'Yıldönümü';

  @override
  String get datesKindBirthday => 'Doğum günü';

  @override
  String get datesKindCustom => 'Özel gün';

  @override
  String get datesEveryYear => 'Her yıl';

  @override
  String get datesOnce => 'Bir kez';

  @override
  String get datesToday => 'Bugün';

  @override
  String get datesTomorrow => 'Yarın';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün sonra',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafta sonra',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ay sonra',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Geçti';

  @override
  String get datesSheetNew => 'Yeni gün';

  @override
  String get datesSheetEdit => 'Günü düzenle';

  @override
  String get datesFieldTitle => 'Adı';

  @override
  String get datesTitleHint => 'İlk buluşmamız';

  @override
  String get datesFieldDate => 'Tarih';

  @override
  String get datesRecurring => 'Her yıl tekrarlansın';

  @override
  String get datesDeleteTitle => 'Bu gün silinsin mi?';

  @override
  String get datesDeleteBody => 'İkiniz için de listeden kalkar.';

  @override
  String get datesDeleteConfirm => 'Günü sil';

  @override
  String get datesLoadErrorTitle => 'Günler yüklenemedi.';

  @override
  String get usDatesLink => 'Önemli günler';

  @override
  String get datesStoryAnniversary => 'Yıldönümünüz';

  @override
  String datesStorySince(String date) {
    return 'Başlangıç · $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumLead =>
      'Bugün\'ün tamamı, Anılar, Konuş ve Haftanın oyunu hep ücretsiz. Atcha+ Keşfet\'in tamamını ikinize birden açar.';

  @override
  String get premiumPlansTitle => 'Planını seç';

  @override
  String get premiumMonthly => 'Aylık';

  @override
  String get premiumYearly => 'Yıllık';

  @override
  String get premiumContinue => 'Devam et';

  @override
  String get premiumRestore => 'Satın alımları geri yükle';

  @override
  String get premiumTerms =>
      'Abonelik, iptal edilene kadar her dönemin sonunda yenilenir. İstediğin zaman App Store ya da Google Play ayarlarından iptal edebilirsin; dönem sonuna kadar açık kalır.';

  @override
  String get premiumStoreUnavailable =>
      'Mağaza şu anda yanıt vermiyor. Fiyatları görebilmek için birazdan tekrar dene.';

  @override
  String get premiumStoreUnavailableShort => 'Mağazaya ulaşılamıyor';

  @override
  String get premiumPending =>
      'Ödemen mağazada işleniyor. Onaylanınca Atcha+ kendiliğinden açılacak.';

  @override
  String get premiumReceiptInUse =>
      'Bu mağaza hesabındaki abonelik başka bir Atcha HS hesabına bağlı.';

  @override
  String get premiumInvalid =>
      'Satın alım doğrulanamadı. Ücret alındıysa destekle iletişime geç.';

  @override
  String get premiumTryLater =>
      'Satın alım şu anda doğrulanamıyor. Ücret alındıysa endişelenme; birazdan otomatik olarak yeniden denenecek.';

  @override
  String get premiumUnknownError => 'Satın alım tamamlanamadı. Ücret alınmadı.';

  @override
  String get premiumNothingToRestore =>
      'Geri yüklenecek bir abonelik bulunamadı.';

  @override
  String get premiumActiveByMe => 'Atcha+\'ı ikiniz için sen açtın.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name Atcha+\'ı ikiniz için açtı.';
  }

  @override
  String premiumRenews(String date) {
    return '$date tarihinde yenilenecek.';
  }

  @override
  String premiumEnds(String date) {
    return 'Yenileme kapalı; $date tarihine kadar açık.';
  }

  @override
  String get premiumManage => 'Aboneliği yönet';

  @override
  String get premiumWelcome => 'Atcha+ ikiniz için açıldı.';

  @override
  String get settingsName => 'Adın';

  @override
  String get settingsNameSheet => 'Sana nasıl seslenelim?';

  @override
  String get settingsStartDate => 'Birlikte başladığınız gün';

  @override
  String get settingsStartDateEmpty => 'Eklenmedi';

  @override
  String get settingsLongDistance => 'Uzak mesafe';

  @override
  String get settingsLongDistanceDetail =>
      'Uzak mesafe soruları ve fikirleri öne çıkar.';

  @override
  String settingsConnectedWith(String name) {
    return '$name ile bağlısınız';
  }

  @override
  String get settingsUnlink => 'Bağlantıyı kaldır';

  @override
  String get settingsUnlinkTitle => 'Bağlantıyı kaldırmak üzeresin';

  @override
  String get settingsUnlinkBody =>
      'Ortak alanınız ikiniz için de hemen kapanır: cevaplar, oyunlar, anılar ve fotoğraflar artık görünmez. Aynı ikiniz 30 gün içinde yeniden bağlanırsanız her şey geri gelir; sonra kalıcı olarak silinir.';

  @override
  String get settingsUnlinkExportFirst => 'Önce verilerimi indir';

  @override
  String get settingsUnlinkConfirmTitle => 'Bağlantı kaldırılsın mı?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Partnerin de ortak alana erişemeyecek.';

  @override
  String get settingsUnlinkWord => 'kaldır';

  @override
  String get settingsUnlinked => 'Bağlantı kaldırıldı.';

  @override
  String get settingsFlirty => 'Flörtöz sorular';

  @override
  String get settingsSectionNotifications => 'Bildirimler';

  @override
  String get settingsPushAllow => 'Bildirimlere izin ver';

  @override
  String get settingsPushAllowDetail =>
      'Partnerin cevapladığında ve yazdığında haber veririz. Günde en fazla iki hatırlatma.';

  @override
  String get settingsPushDenied => 'Bildirimler kapalı';

  @override
  String get settingsPushDeniedDetail =>
      'Telefonunun ayarlarından Atcha HS için açabilirsin.';

  @override
  String get settingsPushUnavailable => 'Bildirim bağlantısı kurulamadı';

  @override
  String get settingsPushUnavailableDetail =>
      'Bağlantını kontrol edip tekrar dene. Bildirim tercihlerin hesabında saklanır.';

  @override
  String get settingsNotifReminder => 'Günlük hatırlatmalar';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Açık';

  @override
  String get settingsExport => 'Verilerimi dışa aktar';

  @override
  String get settingsExportReady => 'Verilerin hazır.';

  @override
  String get settingsSignOut => 'Çıkış yap';

  @override
  String get settingsSignOutTitle => 'Çıkış yapılsın mı?';

  @override
  String get settingsSignOutBody =>
      'Hiçbir şey silinmez; tekrar giriş yaptığında her şey burada.';

  @override
  String get settingsDeleteAccount => 'Hesabı sil';

  @override
  String get settingsDeleteTitle => 'Hesabın silinsin mi?';

  @override
  String get settingsDeleteBody =>
      'Hesabın ve ortak alanınız kalıcı olarak silinir: cevaplar, oyunlar, anılar ve fotoğraflar. Partnerin alanın kapatıldığını görür. Aboneliğin varsa mağaza ayarlarından ayrıca iptal etmelisin. Bu işlem geri alınamaz.';

  @override
  String get settingsDeleteWord => 'sil';

  @override
  String get settingsDeleteConfirm => 'Hesabımı kalıcı olarak sil';

  @override
  String get pushPromptTitle => 'Partnerin cevaplayınca haber verelim mi?';

  @override
  String get pushPromptBody =>
      'Partnerin cevaplayınca ya da yazınca haber veririz. Günde en fazla iki hatırlatma.';

  @override
  String get pushPromptAllow => 'Bildirimleri aç';

  @override
  String get pushPromptLater => 'Şimdi değil';

  @override
  String get commonSeeAll => 'Tümü';

  @override
  String get faceQuestion => 'Günün sorusu';

  @override
  String get faceWouldYouRather => 'Hangisi?';

  @override
  String get faceCheckIn => 'Nasılsın?';

  @override
  String get faceTinyChallenge => 'Minik görev';

  @override
  String get faceMemory => 'Bir anı';

  @override
  String get faceConversation => 'Sohbet';

  @override
  String get faceActionPick => 'Seçimini yap';

  @override
  String get faceActionCheckIn => 'Yerini işaretle';

  @override
  String get faceActionChallenge => 'Yaptım, yazayım';

  @override
  String get faceActionMemory => 'Anlat';

  @override
  String get faceOr => 'ya da';

  @override
  String get todayGreetingMorning => 'Günaydın';

  @override
  String get todayGreetingDay => 'İyi günler';

  @override
  String get todayGreetingEvening => 'İyi akşamlar';

  @override
  String get todayGreetingNight => 'İyi geceler';

  @override
  String get voicesSame => 'Aynı şeyi seçtiniz';

  @override
  String get voicesDiffer => 'Farklı seçtiniz';

  @override
  String get revealSave => 'Kaydet';

  @override
  String get revealSaved => 'Kaydedildi';

  @override
  String get roundOr => 'ya da';

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name bitirdi';
  }

  @override
  String get roundStepYou => 'Senin hakkında';

  @override
  String get roundTotHint => 'Dokun ya da kaydır';

  @override
  String get roundFlagAsk => 'Sence bu hangisi?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Senaryo $index';
  }

  @override
  String get roundScenarioYou => 'Sen ne yapardın?';

  @override
  String get scalePickHint => 'Kendine en yakın yeri seç';

  @override
  String get scaleMiddle => 'Tam ortada';

  @override
  String get answerSeal => 'Gönder';

  @override
  String get lockedYourCopy => 'Senin cevabın';

  @override
  String get askTitle => 'Kendi sorunu sor';

  @override
  String get introHowTitle => 'Nasıl oynanır';

  @override
  String introWithPartner(String name) {
    return '$name ile birlikte';
  }

  @override
  String get introStepYouAnswer => 'Önce sen';

  @override
  String get introStepYouPick => 'Önce sen';

  @override
  String introStepThenPartner(String name) {
    return 'Sonra $name';
  }

  @override
  String get introStepReveal => 'Birlikte açılır';

  @override
  String get askLead => 'İkiniz de cevaplayınca birlikte açılır.';

  @override
  String get askText => 'Yazılı cevap';

  @override
  String get askChoice => 'Seçenekler';

  @override
  String get askBinary => 'İkisinden biri';

  @override
  String askOption(int number) {
    return 'Seçenek $number';
  }

  @override
  String get askAddOption => 'Seçenek ekle';

  @override
  String get askRemoveOption => 'Son seçeneği kaldır';

  @override
  String get askSend => 'Soruyu gönder';

  @override
  String get askRecent => 'Aranızdaki sorular';

  @override
  String get askEmpty => 'İlk soru senden gelsin.';

  @override
  String get askInvalid =>
      'Sorunu ve seçeneklerini kontrol et. Seçenekler farklı olmalı.';

  @override
  String get askPartnerRequired =>
      'Bu soruyu paylaşmak için önce partnerinle bağlan.';

  @override
  String get askPremium => 'Kendi sorularınızı sormak Atcha+\'a dahil.';

  @override
  String get askExplorePremium => 'Atcha+\'a bakın';

  @override
  String get askYourTurn => 'Sıra sende';

  @override
  String get askWaiting => 'Partnerinin cevabı bekleniyor';

  @override
  String get askRevealed => 'Birlikte açıldı';

  @override
  String get savedTitle => 'Kaydedilenler';

  @override
  String get savedLead => 'Birlikte saklamak istediğiniz cevaplar.';

  @override
  String get savedEmptyTitle => 'Burada yerini bulacak.';

  @override
  String get savedEmptyBody =>
      'Açtığınız bir cevaptaki yer imine dokun. İkinizin cevapları burada birlikte kalır.';

  @override
  String get savedMore => 'Daha fazlasını göster';

  @override
  String get playHubGuidesTitle => 'Yolculuklar';

  @override
  String get playHubSoloEyebrow => 'Önce davet';

  @override
  String get guideCategoryConversation => 'Sohbet';

  @override
  String get guideCategoryAppreciation => 'Teşekkür';

  @override
  String get guideCategoryCommunication => 'İletişim';

  @override
  String get guideCategoryTrust => 'Güven';

  @override
  String get guideCategoryRepair => 'Onarım';

  @override
  String get guideCategoryRitual => 'Ritüel';

  @override
  String get guideCompletedBadge => 'Tamamladınız';

  @override
  String get guideInProgressBadge => 'Devam ediyor';

  @override
  String get guidesTitle => 'Yolculuklar';

  @override
  String get guidesFeaturedEyebrow => 'Bu akşam için';

  @override
  String get guidesContinueEyebrow => 'Kaldığınız yerden';

  @override
  String get guidesLoadErrorTitle => 'Yolculuklar yüklenemedi.';

  @override
  String get guidesEmptyTitle => 'Henüz yolculuk yok.';

  @override
  String get guidesEmptyMessage =>
      'Yeni yolculuklar eklendikçe burada görünecek.';

  @override
  String get guideStepsTitle => 'Adımlar';

  @override
  String get guideStepRead => 'Birlikte okuyun';

  @override
  String get guideStepTogether => 'Birlikte';

  @override
  String get guideStepAnswer => 'İkiniz de cevaplıyorsunuz';

  @override
  String get guideStepAnswerMore => 'Cevaplar birlikte açılır';

  @override
  String get guideStepReadHint => 'Kısa bir yazı';

  @override
  String guideStepQuestion(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'İlk soru',
      '2': 'İkinci soru',
      '3': 'Üçüncü soru',
      '4': 'Dördüncü soru',
      '5': 'Beşinci soru',
      'other': 'Bir soru daha',
    });
    return '$_temp0';
  }

  @override
  String guideSealedTurn(String nameAt) {
    return 'Sıra $nameAt';
  }

  @override
  String get guideStart => 'Yolculuğa başla';

  @override
  String get guideContinue => 'Devam et';

  @override
  String get guideUnlock => 'Atcha+ ile aç';

  @override
  String get guideToneTitle => 'Flörtöz içerikler şu an kapalı.';

  @override
  String get guideToneMessage =>
      'Biriniz Ayarlar\'dan kapattığı için bu yolculuk gizli. İkiniz de açık tutarsanız yeniden görünür.';

  @override
  String get guideToneAction => 'Ayarlara git';

  @override
  String get guideNotFoundTitle => 'Bu yolculuk artık yok.';

  @override
  String get guideLoadErrorTitle => 'Yolculuk yüklenemedi.';

  @override
  String get guideBackToGuides => 'Yolculuklara dön';

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Adım $index / $total';
  }

  @override
  String get guideReadEyebrow => 'Okumak için';

  @override
  String get guideTogetherEyebrow => 'Birlikte';

  @override
  String get guideAnswerEyebrow => 'Senin cevabın';

  @override
  String get guideNext => 'Devam';

  @override
  String get guideFinish => 'Bitir';

  @override
  String get guideTimerStart => 'Süreyi başlat';

  @override
  String get guideTimerPause => 'Duraklat';

  @override
  String get guideTimerResume => 'Sürdür';

  @override
  String get guideTimerDone => 'Süre doldu';

  @override
  String guideTimerSemantics(String time) {
    return 'Kalan süre $time';
  }

  @override
  String get guideSealedTitle => '<i>Cevapladın</i>';

  @override
  String get guideReadyTitle => 'İkiniz de <i>cevapladınız</i>';

  @override
  String get guideReveal => 'Cevapları aç';

  @override
  String get guideDoneTitle => 'Birlikte <i>tamamladınız</i>';

  @override
  String get guideWaitingTitle => 'Senin kısmın <i>tamam</i>';

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideAnswersTitle => 'Cevaplarınız';

  @override
  String get themesTitle => 'Konular';

  @override
  String get themesLoadErrorTitle => 'Konular yüklenemedi.';

  @override
  String get themeLockedTitle => 'Bu konu Atcha+\'ta.';

  @override
  String get themeNotFoundTitle => 'Bu konu artık yok.';

  @override
  String get gameLimitTitle => 'Bugünlük bu kadar.';

  @override
  String get ideasFeaturedEyebrow => 'Bu hafta için';

  @override
  String get ideasShortShelf => 'Kısa olanlar';

  @override
  String get ideasSavedShelf => 'Kaydettikleriniz';

  @override
  String get ideasAllTitle => 'Tüm fikirler';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fikir',
    );
    return '$_temp0';
  }

  @override
  String get ideasBudgetFree => 'Ücretsiz';

  @override
  String get ideasBudgetLow => 'Düşük bütçe';

  @override
  String get ideasBudgetMid => 'Orta bütçe';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Atcha+ ile $count fikir daha',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody => 'Hafta sonu kaçamaklarından evde sürprizlere.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Kaydet: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Kaydedildi: $title. Kaldırmak için dokun.';
  }

  @override
  String get ideasFiltersLabel => 'Filtreler';

  @override
  String askFor(String name) {
    return '$name için';
  }

  @override
  String get askFormatLabel => 'Nasıl cevaplansın?';

  @override
  String get askLockedSample =>
      'Birlikte yaşlandığımızı düşününce aklına ilk ne geliyor?';

  @override
  String get askAskedByYou => 'Sen sordun';

  @override
  String askAskedByPartner(String name) {
    return '$name sordu';
  }

  @override
  String get askSoloLead => 'Partnerin katılınca sorabilirsin.';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anı',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotoğraf',
    );
    return '$_temp0';
  }

  @override
  String get memoriesAdd => 'Anı ekle';

  @override
  String get memoriesEmptyBody =>
      'Buraya eklediklerinizi yalnızca ikiniz görürsünüz.';

  @override
  String get memoriesEmptyAction => 'İlk anıyı ekle';

  @override
  String get memoriesLoadErrorTitle => 'Anılar yüklenemedi.';

  @override
  String memoriesTileLabel(String title, String date) {
    return '$title, $date';
  }

  @override
  String memoryViewerCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String memoryViewerPhotoLabel(int index, int total) {
    return 'Fotoğraf $index, toplam $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '— $name';
  }

  @override
  String get memoryOpenPhotos => 'Fotoğrafları tam ekran aç';

  @override
  String get usUpcomingTitle => 'Yaklaşan';

  @override
  String get usDatesEmptyTitle => 'Özel günleriniz';

  @override
  String get usDatesEmptyBody =>
      'Doğum günleri, yıldönümünüz, size özel tarihler. Yaklaştıkça burada görünür.';

  @override
  String get usDatesEmptyAction => 'Tarih ekle';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gün sonra',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ay sonra',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get timelineGuide => 'Yolculuk';

  @override
  String get timelineAsk => 'Kendi sorunuz';

  @override
  String get savedUnsave => 'Kaydedilenlerden çıkar';

  @override
  String get savedRemoved => 'Kaydedilenlerden çıkarıldı.';

  @override
  String get savedUndo => 'Geri al';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cevap',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Cevapları aç';

  @override
  String get datesAnniversaryHint => 'Başlangıç tarihi Ayarlar\'da';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'Ne günü?';

  @override
  String get datesLater => 'Sonra';

  @override
  String get datesNextUp => 'Sıradaki gün';

  @override
  String get datesPastSection => 'Geçenler';

  @override
  String get datesRecurringHint => 'Kapalıysa yalnızca bir kez hatırlanır.';

  @override
  String get datesThisMonth => 'Bu ay';

  @override
  String get datesTodayCheer => 'Bugün sizin gününüz.';

  @override
  String datesYearCount(int count) {
    return '$count. yıl';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Hikâye $page/$total';
  }

  @override
  String get lockedWaitEyebrow => 'Bu arada';

  @override
  String get lockedWaitPlayTitle => 'Bir oyun';

  @override
  String get lockedWaitMemoryTitle => 'Bir anı ekle';

  @override
  String get premiumForBoth => 'Tek üyelik, ikiniz için.';

  @override
  String premiumForBothDetail(String name) {
    return '$name için ayrıca ödeme yok.';
  }

  @override
  String get premiumForBothSolo =>
      'Partnerin bağlandığında onun için de açılır.';

  @override
  String get premiumFeaturesTitle => 'Atcha+ ile';

  @override
  String get premiumFeatIdeas => 'Tüm buluşma fikirleri';

  @override
  String get premiumFeatIdeasDetail => 'Evde, dışarıda ya da uzaktan';

  @override
  String get premiumMonthlyDetail => 'Her ay yenilenir';

  @override
  String get premiumYearlyDetail => 'Yılda bir kez yenilenir';

  @override
  String get premiumPendingTitle => 'Onay bekleniyor';

  @override
  String get premiumErrorTitle => 'Satın alım tamamlanmadı';

  @override
  String get premiumRestoreTitle => 'Abonelik bulunamadı';

  @override
  String get premiumSuccessEyebrow => 'Hoş geldiniz';

  @override
  String get premiumActiveUnlocked => 'İkinize açık olanlar';

  @override
  String premiumActiveManagedBy(String name) {
    return 'Aboneliği $name yönetiyor.';
  }

  @override
  String get settingsHeaderEdit => 'Profilini düzenle';

  @override
  String get settingsSectionRelationship => 'İlişkiniz';

  @override
  String get settingsSectionAccount => 'Hesap';

  @override
  String get settingsFlirtyExplain =>
      'Seçimin gizli kalır. Biriniz kapatırsa flörtöz sorular ikiniz için de durur.';

  @override
  String get settingsLicenses => 'Lisanslar ve teşekkürler';

  @override
  String get settingsLicensesDetail => 'Yazı tipleri, çizimler ve açık kaynak';

  @override
  String get settingsPremiumTeaser =>
      'Keşfet\'in tamamı, tüm oyunlar ve yolculuklar';

  @override
  String get settingsPremiumActiveDetail => 'İkiniz için açık';

  @override
  String get profileTitle => 'Profilin';

  @override
  String get profileAddPhoto => 'Fotoğraf ekle';

  @override
  String get profileChangePhoto => 'Fotoğrafı değiştir';

  @override
  String get profileRemovePhoto => 'Fotoğrafı kaldır';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Fotoğrafını yalnızca $name görür.';
  }

  @override
  String get profilePhotoPrivacySolo =>
      'Fotoğrafını yalnızca partnerin görecek.';

  @override
  String get profilePhotoClean =>
      'Konum ve diğer gizli bilgiler yüklemeden önce fotoğraftan silinir.';

  @override
  String get profileUploading => 'Fotoğraf yükleniyor…';

  @override
  String get profilePhotoUpdated => 'Fotoğrafın güncellendi.';

  @override
  String get profilePhotoRemoved => 'Fotoğrafın kaldırıldı.';

  @override
  String get profilePhotoDenied =>
      'Fotoğraflarına erişim izni yok. Telefonunun ayarlarından Atcha HS için izin verebilirsin.';

  @override
  String get profilePhotoUnreadable =>
      'Bu fotoğraf açılamadı. Başka bir tane dene.';

  @override
  String get profilePhotoTooLarge =>
      'Bu fotoğraf çok büyük. Daha küçük bir tane dene.';

  @override
  String get profileRemoveTitle => 'Fotoğrafın kaldırılsın mı?';

  @override
  String get profileRemoveBody => 'Yerine adının baş harfi görünür.';

  @override
  String get profileRemoveConfirm => 'Kaldır';

  @override
  String get profilePhotoLabel => 'Profil fotoğrafın';

  @override
  String get profileEditPhotoLabel => 'Fotoğrafını düzenle';

  @override
  String get profileSectionAbout => 'Hakkında';

  @override
  String get notifGrantedTitle => 'Bu telefonda açık';

  @override
  String get notifDeniedNote =>
      'Telefonda izin verene kadar bu seçimler beklemede kalır.';

  @override
  String get pushPromptEyebrow => 'Cevaplar açıldı';

  @override
  String get connectedNextEyebrow => 'Şimdi sizi bekleyenler';

  @override
  String get connectedNextDaily => 'Bugünün sorusu hazır';

  @override
  String get connectedNextPlay => 'Oyunlar açıldı';

  @override
  String get connectedNextUs => 'Anılar ve önemli günler Biz\'de';

  @override
  String get settingsThemeRed => 'Bordo';

  @override
  String get settingsThemeRedDetail => 'Gece şarabı, gül ve fildişi';

  @override
  String get settingsThemeYellow => 'Güneş';

  @override
  String get settingsThemeYellowDetail => 'Bal, şeftali ve krem';

  @override
  String get settingsThemeNote => 'Yalnızca bu cihazda değişir.';

  @override
  String get legalPrivacy => 'Gizlilik Politikası';

  @override
  String get legalTerms => 'Kullanım Koşulları';

  @override
  String get connectedSharedSpace => 'Artık aynı alandasınız.';

  @override
  String get authServerFailed =>
      'Kodu şu anda gönderemedik. Birkaç dakika sonra tekrar deneyebilirsiniz.';

  @override
  String get gameStartMixed => 'Başla';

  @override
  String gameStartWithTheme(String theme) {
    return '$theme ile başla';
  }

  @override
  String get gameThemeOptional => 'Konu';

  @override
  String get premiumPrivateBeta => 'Özel beta erişimi';

  @override
  String get navExplore => 'Keşfet';

  @override
  String get navDiscuss => 'Konuş';

  @override
  String get navTimeline => 'Geçmiş';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count tepki: $who';
  }

  @override
  String get reactionAdd => 'Tepki ekle';

  @override
  String get reactionPickerTitle => 'Bir tepki seç';

  @override
  String get reactionTypeHint => 'Başka bir emoji yaz';

  @override
  String get reactionGroupLove => 'Sevgi';

  @override
  String get reactionGroupLaugh => 'Kahkaha';

  @override
  String get reactionGroupFeel => 'Duygular';

  @override
  String get reactionGroupThink => 'Düşünceli';

  @override
  String get reactionGroupHands => 'Eller';

  @override
  String get reactionGroupParty => 'Kutlama';

  @override
  String get reactionGroupThings => 'Küçük şeyler';

  @override
  String get discussNotFoundTitle => 'Bu konuşma artık burada değil';

  @override
  String get discussNotFoundBody =>
      'Kaldırılmış ya da artık ikinizin alanında olmayabilir.';

  @override
  String get discussAnswerFirst => 'Cevaplayınca konuşmayı görürsün.';

  @override
  String get discussAnswerAction => 'Cevapla';

  @override
  String get discussKindDaily => 'Günün sorusu';

  @override
  String get discussKindCustom => 'Sizin sorunuz';

  @override
  String get discussKindGuide => 'Yolculuk';

  @override
  String get discussKindQuiz => 'Quiz';

  @override
  String get discussKindGame => 'Oyun';

  @override
  String discussPartnerPending(String name) {
    return '$name henüz cevaplamadı';
  }

  @override
  String get discussSame => 'Aynı şeyi seçtiniz';

  @override
  String get discussDifferent => 'Farklı seçtiniz';

  @override
  String get discussThreadEmpty => 'Henüz mesaj yok.';

  @override
  String get discussToday => 'Bugün';

  @override
  String get discussYesterday => 'Dün';

  @override
  String get discussThreadLabel => 'Konuşma';

  @override
  String get discussRetry => 'Tekrar gönder';

  @override
  String get discussFailedRetry => 'Gönderilemedi · Tekrar dene';

  @override
  String get discussSending => 'Gönderiliyor…';

  @override
  String get discussSend => 'Gönder';

  @override
  String get discussFilterAll => 'Tümü';

  @override
  String get discussFilterQuestions => 'Sorular';

  @override
  String get discussFilterQuizzes => 'Quiz';

  @override
  String get discussFilterGames => 'Oyunlar';

  @override
  String get todayQuizLabel => 'Bugünün quizi';

  @override
  String get todayGameLabel => 'Bugünün oyunu';

  @override
  String todayRoundWaiting(String name) {
    return '$name bekleniyor';
  }

  @override
  String get todayRoundDone => 'Sonuçlar açık';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'İkiniz için açık';

  @override
  String get bizPremiumUpsell => 'Keşfet\'in tamamı, tüm yolculuklar';

  @override
  String get todayQuestionLabel => 'Günün sorusu';

  @override
  String get roundPrevious => 'Önceki';

  @override
  String get roundSkip => 'Atla';

  @override
  String get roundFinish => 'Bitir';

  @override
  String get roundSkippedTitle => 'Boş bıraktığın sorular var';

  @override
  String roundSkippedBody(int count) {
    return '$count soruyu boş bıraktın. Yine de bitirelim mi?';
  }

  @override
  String get roundReturn => 'Geri dön';

  @override
  String get memoryConversation => 'Bu anı hakkında';

  @override
  String get settingsNotifMessages => 'Mesajlar';

  @override
  String get settingsNotifMemories => 'Anılar';

  @override
  String get settingsNotifReactions => 'Tepkiler';

  @override
  String get discussOlderMessages => 'Önceki mesajlar';

  @override
  String get memoriesOlder => 'Önceki anılar';

  @override
  String get messageComposerHint => 'Bir şey yaz…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Küçük keşifler';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · İçinden geleni seç';
  }

  @override
  String get settingsNotifReminderHour => 'Hatırlatma saati';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour.00';
  }

  @override
  String waitingRoomBody(String name) {
    return '$name gelene kadar bunlara bakabilirsin:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Partnerin gelene kadar bunlara bakabilirsin:';

  @override
  String get waitingRoomShare => 'Davetini paylaş';

  @override
  String get waitingRoomIdea => 'Bir buluşma fikri kaydet';

  @override
  String get waitingRoomDate => 'Özel bir tarih ekle';

  @override
  String get dailySkip => 'Başka bir soru';

  @override
  String get dailySkipTitle => 'Bu soruyu geçelim mi?';

  @override
  String get dailySkipBody =>
      'Yerine yeni bir soru gelir. Günde bir kez değiştirebilirsiniz.';

  @override
  String get dailySkipAnother => 'Başka bir soru göster';

  @override
  String get dailySkipNotForUs => 'Bize göre değil';

  @override
  String get dailySkipNotForUsDetail => 'Bu soru bir daha gelmez.';

  @override
  String get failureAlreadyAnswered =>
      'Bu soruya cevap verildi, artık geçilemez.';

  @override
  String get failureSkipLimit =>
      'Bugün bir soruyu zaten geçtiniz. Yarın yeni bir soru gelecek.';

  @override
  String get failureNotToday =>
      'Bu soru artık bugünün sorusu değil. Sayfayı yenile.';

  @override
  String get failureQuestionChanged =>
      'Bugünün sorusu az önce değişti. Geri dönüp yeni soruya bakabilirsin.';

  @override
  String get whyTitle => 'Bu soru neden burada?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity':
          'Birbirinizi yeniden tanımak için küçük, merak uyandıran bir soru.',
      'self_disclosure': 'Kendinden küçük bir parçayı paylaşmak; karşılıklı olduğunda yakınlığı besleyebilir.',
      'responsiveness': 'Önemli olan cevabın kendisinden çok, nasıl karşılandığı: dinlenmek, anlaşılmak.',
      'capitalization': 'Sevindiren bir şeyi birlikte büyütmek, iyi anları daha görünür kılar.',
      'appreciation': 'Fark ettiğin küçük iyilikleri söze dökmek.',
      'self_expansion':
          'Yeni ve heyecan veren şeyleri birlikte hayal etmek ya da denemek.',
      'empathic_accuracy': 'Aynı soruya verdiğiniz cevapları yan yana görüp nerede benzediğinizi, nerede ayrıldığınızı merak etmek. Amaç haklı çıkmak değil, birbirinizi daha iyi anlamak.',
      'repair':
          'Bir gerginlikten sonra yeniden yakınlaşmanın yollarını konuşmak.',
      'shared_meaning':
          'Hayallerinizi, ritüellerinizi ve sizi siz yapan şeyleri konuşmak.',
      'family_boundaries':
          'İki aile arasında ikinizin nasıl bir “biz” kurduğunu konuşmak.',
      'play': 'Birlikte gülmek ve eğlenmek de ilişkinin bir parçası.',
      'sexual_communication':
          'Yakınlık hakkında rahat ve saygılı konuşabilmek.',
      'other':
          'Birbirinizi yeniden tanımak için küçük, merak uyandıran bir soru.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'Bu soruyu bir araştırmaya bağlamadık; amacı sohbet ve keyif.';

  @override
  String get microDidntKnow => 'Bunu bilmiyordum';

  @override
  String get microSent => 'Sohbete gönderildi';

  @override
  String get settingsSafety => 'Destek ve güvenlik';

  @override
  String get safetyLead =>
      'Atcha HS bir terapi ya da danışmanlık hizmeti değildir. Sorular sohbet başlatmak içindir; ilişkinizi puanlamaz, teşhis koymaz.';

  @override
  String get safetyProfessional =>
      'Sizi zorlayan konularda bir psikolog ya da çift danışmanıyla konuşmak iyi bir adım olabilir.';

  @override
  String get premiumFreeTitle => 'Hep ücretsiz kalanlar';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return 'Toplam $price, yılda bir kez. Bugün başlarsan $date tarihinde yenilenir; deneme süresi varsa ilk ödeme deneme bitince alınır.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, ayda bir kez. Bugün başlarsan $date tarihinde yenilenir.';
  }

  @override
  String get ideasNoneTitle => 'Şu an gösterilecek fikir yok.';

  @override
  String get ideasNoneMessage =>
      'Fikirler birazdan burada olur. Biraz sonra tekrar bakabilirsiniz.';

  @override
  String get planMake => 'Planlayın';

  @override
  String get planOpen => 'Planınızı açın';

  @override
  String get planEditTitle => 'Planınız';

  @override
  String get planEditLead =>
      'Hepsi isteğe bağlı. Bildiklerinizi ekleyin, gerisini sonra tamamlarsınız.';

  @override
  String get planVenueLabel => 'Mekân';

  @override
  String get planVenueHint => 'Mekân ekle: bir kafe, bir park, evde…';

  @override
  String get planWhenLabel => 'Ne zaman?';

  @override
  String get planWhenDate => 'Tarih seç';

  @override
  String get planWhenThisWeek => 'Bu hafta';

  @override
  String get planWhenThisWeekend => 'Bu hafta sonu';

  @override
  String get planWhenNextWeek => 'Gelecek hafta';

  @override
  String get planDatePickerTitle => 'Hangi gün?';

  @override
  String get planPhotoLabel => 'Fotoğraf';

  @override
  String get planPhotoAdd => 'Fotoğraf ekle';

  @override
  String get planPhotoReplace => 'Değiştir';

  @override
  String get planPhotoRemove => 'Kaldır';

  @override
  String get planPhotoSemantics => 'Planınızın fotoğrafı';

  @override
  String get planRemindLabel => 'Bir gün önce hatırlat';

  @override
  String get planBroadNote =>
      'Kesin günü seçtiğinizde bir gün önce hatırlatırız.';

  @override
  String get planSave => 'Planı kaydet';

  @override
  String get planEyebrow => 'Planınız';

  @override
  String get planEdit => 'Düzenle';

  @override
  String get planNoDetails =>
      'Henüz yalnızca kaydettiniz. İsterseniz bir gün, mekân ya da fotoğraf ekleyin.';

  @override
  String get planRemindOn => 'Bir gün önce hatırlatılacak';

  @override
  String get planRemindOff => 'Hatırlatma kapalı';

  @override
  String get planPast => 'Bu planın zamanı geçti.';

  @override
  String get planMissingNotice =>
      'Bu plan artık yok. Buluşma fikirlerine döndünüz.';

  @override
  String get planForget => 'Planı kaldır';

  @override
  String get planForgetConfirmTitle => 'Plan kaldırılsın mı?';

  @override
  String get planForgetConfirmBody =>
      'Fikir kaydedilenlerden çıkar; eklediğiniz mekân, tarih ve fotoğraf silinir.';

  @override
  String get planShelfTitle => 'Planlarınız';

  @override
  String get togetherKindQuiz => 'Quiz';

  @override
  String get togetherKindGame => 'Oyun';

  @override
  String get togetherKindGuide => 'Yolculuk';

  @override
  String togetherPartnerStarted(String name) {
    return '$name başlattı · Sıra sende';
  }

  @override
  String get togetherYouStarted => 'Kaldığın yerden devam et';

  @override
  String togetherPartnerNext(String name) {
    return 'Sen bitirdin · $name devam edecek';
  }

  @override
  String get togetherResultsReady => 'Cevaplar açılmaya hazır';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get discussUnreadSemantics => 'Yeni mesaj var';

  @override
  String get premiumFeatToday => 'Keşfet\'te sınırsız';

  @override
  String get premiumFeatTodayDetail =>
      'Tüm konular, oyunlar ve yolculuklar, istediğiniz kadar';

  @override
  String get premiumFeatExplore => 'Keşfet\'in tamamı';

  @override
  String get premiumFeatExploreDetail =>
      'Tüm oyunlar, quizler ve yolculuklar; kendi sorularınız ve özel paketler';

  @override
  String get premiumFeatNew => 'Yeni Atcha+ içerikleri';

  @override
  String get premiumFeatNewDetail => 'Yeni konular ve yolculuklar geldikçe';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Atcha+ ile açılır';

  @override
  String get exploreLockedTitle => 'Keşfet, Atcha+ ile açılıyor';

  @override
  String get exploreLockedBody =>
      'Oyunlar, quizler, yolculuklar ve buluşma fikirleri Atcha+\'ta.';

  @override
  String previewPaywallNote(String date) {
    return 'Üç günlük tanışma erişiminiz $date bitiyor. Ardından Bugün\'den biri açık kalır; Atcha+ ile her şey açık kalır.';
  }

  @override
  String get previewTitle => 'Tanışma erişimi açık';

  @override
  String get personalizationTitle => 'Size göre';

  @override
  String get personalizationLead =>
      'Önerileri ikinizin seçimlerine göre ayarlarız.';

  @override
  String get personalizationStage => 'İlişkinizin şu anı';

  @override
  String get stageDiscovering => 'Yeni başladık';

  @override
  String get stageEstablished => 'Uzun süredir birlikteyiz';

  @override
  String get stageCommitted => 'Nişanlıyız / evliyiz';

  @override
  String get stageLongDistance => 'Uzak mesafedeyiz';

  @override
  String get personalizationTopics => 'Merak ettiğin konular';

  @override
  String get personalizationTopicsNote =>
      'En fazla altı konu. Tercihlerin partnerine tek tek gösterilmez.';

  @override
  String get personalizationSaved => 'Tercihlerin kaydedildi.';

  @override
  String get memoryResurfacingTitle => 'Geçen yıl bugün';

  @override
  String get memoryResurfacingLead =>
      'Önceki yıllardan, bugününüze denk gelen anılar.';

  @override
  String get reportTitle => 'Bildir';

  @override
  String get reportLead =>
      'Bu bildirim eşinize gösterilmez ve ona bildirim gönderilmez. Acil yardım hattı değildir.';

  @override
  String get reportReason => 'Neden bildiriyorsunuz?';

  @override
  String get reportHarassment => 'Hakaret veya taciz';

  @override
  String get reportCoercion => 'Baskı veya tehdit';

  @override
  String get reportSexual => 'İstenmeyen cinsel içerik';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportOther => 'Başka bir neden';

  @override
  String get reportDetail =>
      'Eklemek istediğiniz bir şey var mı? (İsteğe bağlı)';

  @override
  String get reportSubmit => 'Bildirimi gönder';

  @override
  String get reportSent => 'Bildiriminiz alındı. Eşinize gösterilmeyecek.';

  @override
  String get legalAcceptanceTitle => 'Başlamadan önce';

  @override
  String get legalAcceptanceAdult => '18 yaşındayım veya daha büyüğüm.';

  @override
  String get legalAcceptanceTerms => 'Kullanım Koşullarını kabul ediyorum.';

  @override
  String get legalAcceptancePrivacy =>
      'Gizlilik Politikasını okuyabilirsiniz. Bu onay pazarlama izni değildir.';

  @override
  String get legalAcceptanceContinue => 'Onayla ve devam et';

  @override
  String get inboxTitle => 'Bildirimler';

  @override
  String get inboxEmptyTitle => 'Şu an bildirimin yok.';

  @override
  String get inboxEmptyBody =>
      'Partnerin bir şey yazdığında, cevapladığında ya da seni dürttüğünde burada göreceksin.';

  @override
  String get inboxLoadError => 'Bildirimler yüklenemedi.';

  @override
  String get inboxMore => 'Daha eskileri göster';

  @override
  String get inboxBell => 'Bildirimler';

  @override
  String inboxBellUnread(int count) {
    return 'Bildirimler, $count okunmamış';
  }

  @override
  String get inboxUnavailable => 'Bu artık yok; ilgili bölümü açıyoruz.';

  @override
  String inboxMessageOne(String name) {
    return '$name sana yazdı';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: $count yeni mesaj';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name bir anınıza yorum yaptı';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name yeni bir anı ekledi';
  }

  @override
  String inboxAnswered(String name) {
    return '$name günün sorusunu cevapladı';
  }

  @override
  String get inboxRevealed => 'Cevaplarınız birlikte açıldı';

  @override
  String inboxReacted(String name) {
    return '$name cevabına tepki verdi';
  }

  @override
  String inboxAsked(String name) {
    return '$name sana bir soru sordu';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name bir oyuna başladı';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name turunu bitirdi, sıra sende';
  }

  @override
  String get inboxGameResults => 'Oyunun sonuçları açıldı';

  @override
  String inboxGuideStarted(String name) {
    return '$name bir yolculuğa başladı';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name yolculukta kendi kısmını bitirdi';
  }

  @override
  String get inboxGuideResults => 'Yolculuktaki cevaplarınız açıldı';

  @override
  String inboxNudge(String name) {
    return '$name seni dürttü';
  }

  @override
  String inboxJoined(String name) {
    return '$name katıldı';
  }

  @override
  String inboxPremium(String name) {
    return '$name Atcha+\'ı ikiniz için açtı';
  }

  @override
  String get inboxPlan => 'Planınız yaklaşıyor';

  @override
  String get inboxDate => 'Önemli bir gününüz yaklaşıyor';

  @override
  String get inboxOther => 'Yeni bir hareket var';

  @override
  String get strengthenTitle => 'Neden bu?';

  @override
  String get settingsSectionLegal => 'Yasal';

  @override
  String get settingsNotifEnabled => 'Bildirimleri al';

  @override
  String get settingsNotifActivities => 'Etkinlikler';

  @override
  String get settingsNotifPlans => 'Planlar ve önemli günler';

  @override
  String get settingsUnlinkPartner => 'Partnerle bağlantıyı kaldır';

  @override
  String get inboxWeeklyReport => 'Haftanızın özeti hazır';

  @override
  String memoryEditedBy(String name) {
    return '$name düzenledi';
  }

  @override
  String get strengthenDone => 'Anladım';

  @override
  String askHintWith(String nameWith) {
    return '$nameWith birlikte cevaplamak istediğin soruyu yaz.';
  }

  @override
  String get askHintHearts =>
      'Bir cümle yazarsın, ikiniz de kaç kalp verdiğinizi seçersiniz.';

  @override
  String get askHintRank =>
      'Neyi sıralayalım? Soruyu yaz, maddeleri aşağıya ekle.';

  @override
  String get askKindQuestion => 'Soru';

  @override
  String get askKindHearts => 'Kaç Kalp?';

  @override
  String get askKindRank => 'Sırala';

  @override
  String inboxDuelInvite(String name) {
    return '$name seni Haftanın Düellosu’na çağırdı';
  }

  @override
  String get todayExploreCta => 'Daha fazla oyun Keşfet’te';

  @override
  String get duelDuelWeek => 'Haftanın Düellosu';

  @override
  String duelOptions(int count) {
    return '$count seçenek';
  }

  @override
  String get duelAreBothHere => 'İkiniz de buradasınız';

  @override
  String duelJoinedWaitingFor(String partner) {
    return '$partner henüz gelmedi';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner geldi';
  }

  @override
  String get duelWaitingForBoth => 'İkiniz de bekleniyor';

  @override
  String get duelDuelStartsWhenAre => 'İkiniz de gelince başlar.';

  @override
  String get duelAgree => 'Anlaştınız';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Farklı seçtiniz: sen “$value”, $partner “$value2”.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner seçiyor…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner seçti, sıra sende';
  }

  @override
  String get duelBothPick => 'İkiniz de seçiyorsunuz';

  @override
  String get duelLeaderStays => 'Lider devam eder';

  @override
  String duelLeaderWins(int count) {
    return 'Lider · $count galibiyet';
  }

  @override
  String get duelLeader => 'Lider';

  @override
  String get duelOr => 'ya da';

  @override
  String get duelChallenger => 'Rakip';

  @override
  String get duelPick => 'Senin seçimin';

  @override
  String get duelSharedChampion => 'Ortak şampiyonunuz';

  @override
  String get duelNewDuelArrivesOn => 'Yeni düello pazartesi geliyor.';

  @override
  String get duelNewTopicEveryWeek => 'Her hafta yeni bir konu.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return '$partnerDative bildirim gönderildi';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return '$partnerAccusative davet et';
  }

  @override
  String get soloText => 'Sen';

  @override
  String get soloPartner => 'Partnerin';

  @override
  String get soloNoQuestionsYet => 'Şimdilik soru yok';

  @override
  String get soloNothingLeftForThis =>
      'Bu oyun için tek telefonda soru kalmadı. Başka bir oyun denemek ister misin?';

  @override
  String get soloStart => 'Başla';

  @override
  String get soloOnOnePhone => 'Tek telefonda';

  @override
  String get soloFirstPlayer => 'İlk oynayan';

  @override
  String get soloSecondPlayer => 'İkinci oynayan';

  @override
  String soloIAmReady(String second) {
    return 'Ben $second, hazırım';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Telefonu $secondDative ver';
  }

  @override
  String get soloNext => 'Sonraki';

  @override
  String get soloFinish => 'Bitir';

  @override
  String soloSTurn(String player) {
    return 'Sıra: $player';
  }

  @override
  String get soloDone => 'Bitti';

  @override
  String get soloAnswers => 'İkinizin cevapları';

  @override
  String get soloInvitePartner => 'Partnerini davet et';

  @override
  String get soloPlayOnOnePhone => 'Tek telefonda da oynayabilirsiniz';

  @override
  String get checkinCloseness => 'Yakınlık';

  @override
  String get checkinSupport => 'Destek';

  @override
  String get checkinTalking => 'İletişim';

  @override
  String get checkinTimeTogether => 'Birlikte zaman';

  @override
  String get checkinFun => 'Eğlence';

  @override
  String get checkinSaveMyHearts => 'Kalplerimi kaydet';

  @override
  String get checkinOptionalFiveThemesFew =>
      'İsteğe bağlı: beş başlık, birkaç kalp. Partnerin de doldurunca birbirinizinkini görürsünüz.';

  @override
  String get checkinFillIn => 'Doldur';

  @override
  String get checkinNotThisMonth => 'Bu ay değil';

  @override
  String get checkinBothDone => 'İkiniz de doldurdunuz.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Kalplerin kaydedildi. Partnerin de doldurunca yan yana açılacak.';

  @override
  String get checkinChange => 'Değiştir';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'Solda sen, sağda partnerin. Konuşmak için: “$topic”';
  }

  @override
  String get heartsTapHearts => 'Kalplere dokun';

  @override
  String heartsHearts(int count) {
    return '$count kalp';
  }

  @override
  String get heartsNoHearts => 'Kalp yok';

  @override
  String get heartsNone => 'Hiç';

  @override
  String heartsText(int count) {
    return '$count kalp';
  }

  @override
  String get heartsMostImportantAtTop => 'En önemlisi en üstte';

  @override
  String get heartsMoveUp => 'Yukarı taşı';

  @override
  String get heartsMoveDown => 'Aşağı taşı';

  @override
  String get heartsThisMyOrder => 'Sıralamam bu';

  @override
  String get resultFoundCommonGroundThis => 'Bu turda hep aynı fikirdeydiniz.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Farklı bakışlarınız yeni bir sohbet açabilir.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'Bazılarında aynı, bazılarında farklı düşündünüz.';

  @override
  String get resultBothKnewIt => 'İkiniz de bildiniz';

  @override
  String get resultKnewIt => 'Sen bildin';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName bildi';
  }

  @override
  String get resultNeitherThisTime => 'Bu sefer ikiniz de bilemediniz';

  @override
  String get resultAnswer => 'Doğru cevap';

  @override
  String get resultExactlySameOrder => 'Sıralamanız birebir aynı';

  @override
  String resultDifferMostOn(String apart) {
    return 'En çok “$apart” konusunda ayrıştınız';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    return '$gap kalp fark var';
  }

  @override
  String get resultSameNumberHearts => 'Aynı sayıda kalp';

  @override
  String get resultClose => 'Birbirinize çok yakın';

  @override
  String get personalSaved => 'Kaydedildi.';

  @override
  String get personalForTwoUs => 'Bizim için';

  @override
  String get personalNameForTwoOn =>
      'Biz ekranında ikinizin adı. İkiniz de görür, değiştirebilirsiniz.';

  @override
  String get personalOurNickname => 'Takma adımız';

  @override
  String get personalEGTwoUs => 'Örn. Biz ikimiz';

  @override
  String get personalSaveForTwoUs => 'Bizim için kaydet';

  @override
  String convoTyping(String name) {
    return '$name yazıyor';
  }

  @override
  String get threadWhatSaidEachOther => 'O gün birbirinize yazdıklarınız';

  @override
  String get weeklySharedAnswers => 'Ortak cevap';

  @override
  String get weeklyGames => 'Oyun';

  @override
  String get weeklyJourneys => 'Yolculuk';

  @override
  String get weeklyColorsOurAnswers => 'Cevaplarımız';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return '$same aynı, $different farklı, $openText yazılı cevap';
  }

  @override
  String get weeklySame => 'Aynı';

  @override
  String get weeklyDifferent => 'Farklı';

  @override
  String get weeklyOpenAnswers => 'Yazılı';

  @override
  String get weeklyCanTryAgain => 'Tekrar deneyebilirsin.';

  @override
  String get weeklyCouldNotLoadWeek => 'Haftanız yüklenemedi.';

  @override
  String get weeklyOurWeek => 'Bu hafta biz';

  @override
  String get weeklyTopics => 'Konular';

  @override
  String get weeklyDiscoveries => 'Öğrendiklerimiz';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Partnerin katılınca haftanız burada görünür.';

  @override
  String get weeklyOurPastWeeks => 'Geçmiş haftalarımız';

  @override
  String get weeklyWhenWeekEndsThis =>
      'Hafta bitince bu küçük özet geçmişinizde kalacak.';

  @override
  String get weeklyTopicsFromThisWeek => 'Bu hafta konuştuğunuz konular';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Bu hafta ikinizin de cevapladığı bir konu henüz yok.';

  @override
  String get weeklyQuestions => 'Kendi sorularınız';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Son yazdıklarınız';

  @override
  String get weeklyOpenQuestionsBothAnswer => 'Henüz yazılı cevap yok.';

  @override
  String get usOurCalendar => 'Takvimimiz';

  @override
  String get calendarOurCalendar => 'Takvimimiz';

  @override
  String get calendarCouldNotLoadCalendar => 'Takvim yüklenemedi';

  @override
  String get calendarPleaseTryAgain => 'Tekrar deneyebilirsin.';

  @override
  String get calendarConnectWithPartnerSee =>
      'Partnerin katılınca takvim burada.';

  @override
  String get calendarPreviousMonth => 'Önceki ay';

  @override
  String get calendarNextMonth => 'Sonraki ay';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Günün soruları tamamlandı   · Etkinlik var';

  @override
  String get calendarNoActivitiesOnThis => 'Bu gün henüz bir etkinlik yok.';

  @override
  String get calendarLoadMore => 'Daha fazlası';

  @override
  String get calendarDailyQuestionsCompleted => ', günün soruları tamamlandı';

  @override
  String get calendarAnsweredTogether => 'Birlikte cevapladık';

  @override
  String get calendarAddedMemory => 'Anı ekledik';

  @override
  String get calendarJourneyCompleted => 'Yolculuk tamamlandı';

  @override
  String get calendarGameCompleted => 'Oyun tamamlandı';

  @override
  String get calendarRetry => 'Tekrar dene';

  @override
  String get calendarTodayDone => 'Bugün cevapladınız';

  @override
  String get calendarRhythmContinues => 'Ritminiz sürüyor · bugün sırada';

  @override
  String get calendarRhythmStart => 'Bugün yeni bir ritim başlayabilir';

  @override
  String get weeklyNoDistributionSaved => 'Bu hafta için bilgi yok.';

  @override
  String get weeklyNoSharedAnswersYet => 'Henüz ortak cevap yok.';

  @override
  String get weeklyTitleThisWeek => 'Bu hafta biz';

  @override
  String get weeklyTitlePastWeek => 'Birlikte geçen haftamız';

  @override
  String historyHowWas(String title) {
    return '“$title” nasıldı?';
  }

  @override
  String get historyAddMemory => 'Anı ekle';

  @override
  String get historyNotNow => 'Şimdi değil';

  @override
  String historyLearnedAbout(String partnerName) {
    return '$partnerName hakkında öğrendiğin';
  }

  @override
  String get nudgeCouldNotSendRight => 'Şu an gönderilemedi.';

  @override
  String get nudgeNudged => 'Dürtüldü';

  @override
  String get nudgePartnerSActivityNotifications =>
      'Partnerinin etkinlik bildirimleri kapalı.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'Bugünlük bu kadar. Yarın tekrar dürtebilirsin.';

  @override
  String get nudgeCanNudgeAgainLater => 'Biraz sonra tekrar dürtebilirsin.';

  @override
  String get nudgeNudge => 'Dürt';

  @override
  String get themesAll => 'Tümü';

  @override
  String get themesQuestions => 'Sorular';

  @override
  String get themesGames => 'Oyunlar';

  @override
  String get themesNoTopicsInThis => 'Bu filtrede konu yok.';

  @override
  String get gameStartOurQuiz => 'Quizimizi başlat';

  @override
  String todayHLeft(int hours) {
    return '$hours saat kaldı';
  }

  @override
  String get settingsTopicsPreferences => 'Konular ve tercihler';

  @override
  String get settingsThanks => 'Teşekkür';

  @override
  String get settingsSupportReveal =>
      'Cevaplarınız, ikiniz de cevapladıktan sonra birbirinize açılır. Bir etkinliği açmak cevaplamak anlamına gelmez.';

  @override
  String get settingsSupportControls =>
      'Bildirim iznini ve hatırlatma saatini Ayarlar’daki bildirim alanından yönetebilirsin. Verilerimi indir ile paylaşımlarının bir kopyasını alabilirsin.';

  @override
  String get settingsThanksBody =>
      'Atcha’yı birlikte büyüten çiftlere ve açık kaynak katkıcılarına teşekkür ederiz.';

  @override
  String get settingsOpenSystemSettings => 'Ayarları aç';

  @override
  String get personalHomeScreenWidget => 'Ana ekran widget’ı';

  @override
  String get personalThisWeek => 'Bu hafta';

  @override
  String get personalOurDays => 'Gün sayımız';

  @override
  String get memoryEditorNoPlans => 'Henüz kaydettiğiniz bir plan yok.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Plan bilgileri aktarıldı; fotoğraf aktarılamadı. Tekrar deneyebilir veya fotoğraf seçebilirsin.';

  @override
  String get timeJustNow => 'Az önce';

  @override
  String timeMinutesAgo(int minutes) {
    return '$minutes dk önce';
  }

  @override
  String get timeYesterday => 'Dün';

  @override
  String timeHoursAgo(int hours) {
    return '$hours saat önce';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String get todaySummaryAllDone => 'Bugünün turunu birlikte bitirdiniz.';

  @override
  String get todaySummaryPartnerFallback => 'Partnerin';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsLanguageSystem => 'Telefonun dili';

  @override
  String get settingsLanguageSelected => 'Seçili';

  @override
  String get localReminderBody => 'Bugünün sorusu hazır.';

  @override
  String get widgetStateBoth => 'İkiniz de cevapladınız';

  @override
  String get widgetStateMine => 'Sen cevapladın';

  @override
  String get widgetStatePartner => 'Sıra sende';

  @override
  String get widgetStateOpen => 'Sizi bekliyor';

  @override
  String get widgetOpen => 'Aç';

  @override
  String get widgetOpenSpace => 'Özel alanınızı açın';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Bu hafta · $answers cevap · $games tur\n$same aynı · $different farklı';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Bu hafta · $answers cevap';
  }

  @override
  String widgetDaysTogether(int days) {
    return '$days gündür birlikte';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name $action';
  }

  @override
  String get widgetActionMessage => 'sana yazdı';

  @override
  String get widgetActionAnswered => 'soruyu cevapladı';

  @override
  String get widgetActionGame => 'oyunda cevapladı';

  @override
  String get widgetActionJourney => 'yolculukta ilerledi';

  @override
  String get widgetActionMemory => 'bir anı ekledi';

  @override
  String get widgetActionNudge => 'seni dürttü';

  @override
  String get widgetActionReveal => 'Cevaplarınız açıldı';

  @override
  String get widgetActionDefault => 'Bugünün turu hazır';

  @override
  String get widgetJustNow => 'Az önce';

  @override
  String widgetMinutesAgo(String n) {
    return '$n dk önce';
  }

  @override
  String widgetHoursAgo(String n) {
    return '$n sa önce';
  }

  @override
  String get widgetYesterday => 'Dün';

  @override
  String widgetDaysAgo(String n) {
    return '$n gün önce';
  }

  @override
  String get rhythmTitle => 'Birlikte ritim';

  @override
  String rhythmDays(int count) {
    return 'Bu hafta $count gün birlikte cevapladınız';
  }

  @override
  String get rhythmFresh => 'Haftanız yeni başlıyor.';

  @override
  String rhythmDayMet(String day) {
    return '$day: birlikte cevapladınız';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: sessiz';
  }

  @override
  String get personalizationEffect =>
      'Bu seçimler günün sorusunu, Bugün\'deki quiz ve oyun turlarını ve Keşfet\'teki konu sırasını biraz etkiler. İkinizin seçimleri eşit sayılır; bazı günler herkes için aynı kalır. Yapay zekâ yok, takip yok.';

  @override
  String personalizationTopicCount(int count) {
    return '$count/6 seçildi';
  }

  @override
  String get albumAll => 'Hepsi';

  @override
  String get albumFirstYear => 'İlk yılımız';

  @override
  String albumYear(int year) {
    return '$year. yılımız';
  }

  @override
  String get albumTrips => 'Gezilerimiz';

  @override
  String get albumDates => 'Buluşmalarımız';

  @override
  String get albumHome => 'Evimiz';

  @override
  String get albumMilestones => 'Dönüm noktaları';

  @override
  String get albumEveryday => 'Günlük anılar';

  @override
  String get albumOlderHint => 'Eski anıları da görmek için aşağıdan yükle.';

  @override
  String rewindTitle(int years) {
    return 'Yıldönümünüz: $years. yıl';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu yıl $count anı biriktirdiniz. Birlikte geri sarın.',
      zero: 'Bu yılın ilk anısını eklemek için hiç geç değil.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Yılı geri sar';

  @override
  String get discussReply => 'Yanıtla';

  @override
  String discussReplyingTo(String name) {
    return 'Yanıtlıyorsun · $name';
  }

  @override
  String get discussCancelReply => 'Yanıtlamaktan vazgeç';

  @override
  String get discussQuotedPhoto => 'Fotoğraf';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'Yanıtlanan · $name: $text';
  }

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni mesaj',
      one: '1 yeni mesaj',
    );
    return '$_temp0';
  }

  @override
  String get duelBothChose => 'İkiniz de bunu seçtiniz';

  @override
  String duelChampionRounds(int count) {
    return '$count tur boyunca yerini korudu';
  }

  @override
  String get duelRunnersUp => 'Hemen ardından';

  @override
  String get checkinTitle => 'Bu ay nasılız?';

  @override
  String get checkinSkipped => 'Bu ayı geçtin.';

  @override
  String get checkinFillAnyway => 'Yine de doldur';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner doldurdu.';
  }

  @override
  String get discussCopy => 'Kopyala';

  @override
  String get discussCopied => 'Kopyalandı';

  @override
  String get discussEdit => 'Düzenle';

  @override
  String get discussDelete => 'Sil';

  @override
  String get discussDeleteTitle => 'Bu mesaj silinsin mi?';

  @override
  String get discussDeleteBody => 'İkiniz için de silinir. Geri alınamaz.';

  @override
  String get discussEditing => 'Mesajını düzenliyorsun';

  @override
  String get discussCancelEdit => 'Düzenlemeyi bırak';

  @override
  String get discussEdited => 'düzenlendi';

  @override
  String get discussMessageActions => 'Mesaj';

  @override
  String get weeklyAuctionName => 'Haftanın Açık Artırması';

  @override
  String get weeklyEntryAuctionLine =>
      'Aynı bütçe, iki kadro. Hangisi daha iyi?';

  @override
  String get weeklyEmpty =>
      'Bu hafta için liste hazır değil. Birazdan tekrar bakabilirsiniz.';

  @override
  String get weeklyAnswerSealed => 'Cevapladın';

  @override
  String weeklyWaitingFor(String name) {
    return '$name henüz cevaplamadı.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name cevapladı.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points puan';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Kalan puan: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return '$n / $max seçildi';
  }

  @override
  String get weeklyAuctionConfirm => 'Kadromu kur';

  @override
  String get weeklyAuctionOverBudget => 'Seçtiklerin bütçeyi aşıyor.';

  @override
  String weeklyRosterOf(String name) {
    return '$name kadrosu';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Hangi kadro daha iyi?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Oyunu verdin.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Kazanan kadro: <i>$name</i>';
  }

  @override
  String get weeklyAuctionSplit => 'Oylar bölündü. Bu tartışma sizde kalsın.';

  @override
  String weeklySource(String name, String license) {
    return 'Kaynak: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'Gelecek hafta yeni oyun var.';

  @override
  String get failureOverBudget => 'Seçtiklerin bütçeyi aşıyor.';

  @override
  String get capsuleEyebrow => 'İkiniz için';

  @override
  String get capsuleTitle => 'Zaman kapsülü';

  @override
  String get capsuleLead =>
      'Gelecekteki ikinize bir mektup: en fazla 1.000 karakter ve bir fotoğraf. Mühürlenince kimse, siz bile okuyamaz. Gün gelince birlikte açarsınız ve Anılar’a geçer.';

  @override
  String get capsuleWrite => 'Bir kapsül hazırla';

  @override
  String get capsuleBodyLabel => 'Gelecekteki sizlere';

  @override
  String get capsuleBodyHint => 'Bunu okurken neler olmuş olsun istersin?';

  @override
  String get capsulePhotoAdd => 'Fotoğraf ekle (isteğe bağlı)';

  @override
  String get capsulePhotoRemove => 'Fotoğrafı kaldır';

  @override
  String get capsuleOpensLabel => 'Ne zaman açılsın?';

  @override
  String capsulePresetMonths(int n) {
    return '$n ay sonra';
  }

  @override
  String get capsulePresetYear => '1 yıl sonra';

  @override
  String get capsulePresetAnniversary => 'Yıldönümümüzde';

  @override
  String get capsulePresetPick => 'Tarih seç';

  @override
  String get capsuleDatePickerTitle => 'Açılış tarihi';

  @override
  String capsuleOpensOn(String date) {
    return 'Açılış: $date';
  }

  @override
  String get capsuleSealButton => 'Mühürle';

  @override
  String get capsuleSealConfirmTitle => 'Kapsül mühürlensin mi?';

  @override
  String capsuleSealConfirmBody(String date) {
    return '$date tarihine kadar kimse okuyamaz, sen de. Mühürlendikten sonra düzenlenemez; yalnızca silebilirsin.';
  }

  @override
  String get capsuleSealed => 'Mühürlendi';

  @override
  String capsuleDaysLeft(int n) {
    return '$n gün kaldı';
  }

  @override
  String get capsuleHasPhoto => 'bir fotoğraf var';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name de bir kapsül mühürledi. Açılış: $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return '$name kapsülü bugün açılıyor.';
  }

  @override
  String get capsuleReadyTitle => 'Açılmaya hazır';

  @override
  String get capsuleReadyBody =>
      'Kapsülünün günü geldi. Birlikte açmaya ne dersiniz?';

  @override
  String get capsuleOpenMine => 'Kapsülümü aç';

  @override
  String capsuleOpenPartner(String name) {
    return '$name: kapsülü aç';
  }

  @override
  String get capsuleDelete => 'Kapsülü sil';

  @override
  String get capsuleDeleteConfirmTitle => 'Kapsül silinsin mi?';

  @override
  String get capsuleDeleteConfirmBody =>
      'İçindekiler kalıcı olarak silinir. Bu geri alınamaz.';

  @override
  String get capsuleOpenedTitle => 'Açılmış kapsüller';

  @override
  String get capsuleOpenedMine => 'Senin kapsülün';

  @override
  String capsuleOpenedPartner(String name) {
    return '$name kapsülü';
  }

  @override
  String get capsuleOpenedDetail => 'Anılar’da';

  @override
  String get capsuleMemoryTitle => 'Zaman kapsülü';

  @override
  String get bizCapsuleTitle => 'Zaman kapsülü';

  @override
  String get bizCapsuleDetail => 'Gelecekteki ikinize bir mektup';

  @override
  String bizCapsuleSealedDetail(int n) {
    return '$n gün sonra açılıyor';
  }

  @override
  String get bizCapsuleReadyDetail => 'Açılmaya hazır';

  @override
  String get inboxCapsule => 'Zaman kapsülünüz bugün açılıyor';

  @override
  String get failureCapsuleExists => 'Zaten mühürlü bir kapsülün var.';

  @override
  String get yearTitle => 'Bizim yılımız';

  @override
  String get yearEmpty => 'Bu yıldan henüz bir şey yok.';

  @override
  String yearDaysTogether(int n) {
    return 'Birlikte $n gün';
  }

  @override
  String yearDaysThisYear(int n) {
    return 'Bu yıl $n gün birlikte geçti';
  }

  @override
  String get yearAnswersEyebrow => 'Cevaplar';

  @override
  String get yearAnswersLine => 'cevap, birlikte';

  @override
  String yearRounds(int n) {
    return '$n soru, quiz ve oyun açtınız';
  }

  @override
  String get yearGamesEyebrow => 'Oyunlar';

  @override
  String yearTopGame(int n) {
    return 'en çok oynadığınız oyun, $n kez';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n haftalık oyun tamamladınız';
  }

  @override
  String get yearMemoriesEyebrow => 'Anılar';

  @override
  String get yearMemoriesLine => 'anı biriktirdiniz';

  @override
  String yearPhotos(int n) {
    return '$n fotoğrafla';
  }

  @override
  String get yearRhythmEyebrow => 'Ritminiz';

  @override
  String get yearStreakLine => 'gün üst üste, en uzun seriniz';

  @override
  String yearActiveDays(int n) {
    return '$n farklı gün';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'en çok $weekday günleri';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'en yoğun ay $month';
  }

  @override
  String get yearShare => 'Bu kartı paylaş';

  @override
  String get yearShareText => 'Atcha HS ile bizim yılımız';

  @override
  String get yearSharePrivacy =>
      'Paylaşılan görselde yalnızca bu kartın rakamları olur: isim, cevap ya da fotoğraf yok.';

  @override
  String get yearToCapsule => 'Gelecek yıla bir kapsül bırak';

  @override
  String get bizYearTitle => 'Bizim yılımız';

  @override
  String bizYearDetail(int year) {
    return '$year özetiniz hazır';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Yakınlık paketi (18+)';

  @override
  String get settingsIntimateDetail =>
      'Arzu, dokunuş ve cesur oyunlar üzerine açık sorular; her şey rıza ile. İkiniz de açarsanız görünür; diğerinin seçimini görmezsiniz.';

  @override
  String get settingsIntimateWaiting =>
      'Senin tarafın açık. Paket, partnerin de açtığında görünür.';

  @override
  String get settingsIntimateMutual =>
      'İkiniz de açtınız. Paket Keşfet ve Bugün’de görünür; kapatırsanız hemen kalkar.';

  @override
  String get premiumFreeToday =>
      'Bugün\'ün tamamı her gün: ısınma, günün sorusu ve bu akşam birlikte';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Konuş ve bütün sohbetleriniz';

  @override
  String get premiumFreeMemories => 'Anılar ve fotoğraflar, Geçen yıl bugün';

  @override
  String get premiumFreeDays => 'Önemli günler ve planlarınız';

  @override
  String get premiumFreeUs => 'Bizim yılımız ve Zaman kapsülü';

  @override
  String get premiumFreeYou =>
      'Kişiselleştirme, güvenlik, hesap ayarları ve verilerini dışa aktarma';

  @override
  String get authReviewSignIn => 'Mağaza incelemesi girişi';

  @override
  String authReviewBody(String email) {
    return 'Yalnızca mağaza inceleyicilerinin iki demo hesabı içindir. $email için inceleme parolasını gir.';
  }

  @override
  String get authReviewPassphrase => 'İnceleme parolası';

  @override
  String get authReviewContinue => 'Giriş yap';

  @override
  String presenceHere(Object name) {
    return '$name burada';
  }

  @override
  String get presenceOnThis => 'İkiniz de buradasınız';

  @override
  String get togetherOpen => 'Birlikte açın';

  @override
  String get togetherOpenHint =>
      'İkiniz de buradasınız: ikinizin ekranında aynı anda açılır.';

  @override
  String get settingsPresenceTitle => 'Buradayken göster';

  @override
  String get settingsPresenceBody =>
      'Atcha açıkken partnerin seni burada görür; kapatırsan sen de onu görmezsin. Saat ya da geçmiş tutulmaz.';

  @override
  String get noteAdd => 'Not ekle';

  @override
  String noteSealed(Object name) {
    return 'Notun da cevabın gibi $name cevaplayana kadar kapalı kalır.';
  }

  @override
  String noteVisible(Object name) {
    return 'Cevaplar açık: $name notunu hemen görür.';
  }

  @override
  String noteSemantics(Object note) {
    return 'Not: $note';
  }

  @override
  String talkTonightByPartner(Object name) {
    return '$name ayırdı';
  }

  @override
  String get talkTonightByMe => 'Sen ayırdın';

  @override
  String get talkDone => 'Konuştuk';

  @override
  String get talkLimit => 'En fazla üç konu ayırabilirsiniz.';

  @override
  String get failureNotRevealed => 'Bu, ikiniz de cevaplayınca açılır.';

  @override
  String get localTonightBody => 'Bu akşam konuşacağınız bir konu var.';

  @override
  String get todayFocusReady => 'İkiniz de cevapladınız';

  @override
  String get todayFocusQuestionOpen => 'Cevaplarınız birlikte açılır';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name cevapladı, sıra sende';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name $done/$total cevapladı';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return '$done/$total kart';
  }

  @override
  String get todayOpenConversation => 'Konuşmayı aç';

  @override
  String get deepAnniversaryTitle => 'Yıldönümünüz yaklaşıyor';

  @override
  String get deepAnniversaryBody =>
      'Gelecek yıla bir zaman kapsülü bırakmak ister misiniz?';

  @override
  String get deepYearTitle => 'Bizim yılımız';

  @override
  String get deepYearBody => 'Bu yılın özeti.';

  @override
  String get deepTimeTitle => 'Birlikte biraz vaktiniz mi var?';

  @override
  String get deepTimeBody =>
      'Uzun bir oyun, bir yolculuk ya da bir buluşma planı.';

  @override
  String get exploreQuickTitle => 'Oyunlar';

  @override
  String get exploreAskTitle => 'Kendi sorunu sor';

  @override
  String get konusFilterUnread => 'Okunmamış';

  @override
  String konusRowYou(Object text) {
    return 'Sen: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name bir not ekledi';
  }

  @override
  String get konusRowNoMessages => 'Henüz mesaj yok';

  @override
  String get settingsReminderAuto => 'Otomatik';

  @override
  String get settingsReminderAutoHint =>
      'Genelde cevapladığın saatte, günde en fazla bir kez.';

  @override
  String get konusStarterWhy => 'Neden bunu seçtin?';

  @override
  String get konusStarterDidntKnow => 'Bunu bilmiyordum.';

  @override
  String get konusStarterRemind => 'Bu bana bir şey hatırlattı…';

  @override
  String get usCalendarDetail => 'Birlikte yaptığınız planlar';

  @override
  String get discussNewMessages => 'Yeni mesajlar';

  @override
  String get discussJumpLatest => 'En yeni mesaja git';

  @override
  String get profilePickCharacter => 'Ya da bir karakter seç';

  @override
  String profileUseCharacter(String name) {
    return '$name karakterini kullan';
  }

  @override
  String get reactionGroupSpicy => 'Ateşli';

  @override
  String get reactionMore => 'Tüm emojiler';

  @override
  String get bondStageCuriosity => 'Merak';

  @override
  String get bondStageCloseness => 'Aşinalık';

  @override
  String get bondStageTrust => 'Anlayış';

  @override
  String get bondStageSecureBase => 'Güven';

  @override
  String get bondStageDeepBond => 'Derinlik';

  @override
  String bondStageLine(String stage) {
    return '$stage aşaması';
  }

  @override
  String get bondHeroEyebrow => 'Sıradaki konu';

  @override
  String get bondPlayNow => 'Oyna';

  @override
  String bondNextTopic(String topic) {
    return 'Sıradaki konu: $topic';
  }

  @override
  String bondCoverSemantics(String stage, String topic) {
    return '$topic, $stage';
  }

  @override
  String journeyProgressSemantics(int done, int total) {
    return 'Devam ediyor. Yanıtlanan soru: $done, toplam: $total';
  }

  @override
  String get bondWhy => 'Neden bu?';

  @override
  String bondWhyKinTitle(String topic) {
    return 'Az önce $topic konusuna baktınız';
  }

  @override
  String get bondWhyKinDetail => 'Bu da ona yakın bir konu.';

  @override
  String get bondWhyNearTitle => 'Bir sonraki aşamaya yakınsınız';

  @override
  String get bondWhyStartedTitle => 'Bu konuya başlamıştınız';

  @override
  String bondWhyStartedDetail(String stage) {
    return 'Şu an $stage aşamasındasınız.';
  }

  @override
  String get bondWhyFreshTitle => 'Bu konuya henüz bakmadınız';

  @override
  String get bondWhyFreshDetail =>
      'Yeni bir konuyla başlamak da iyi gelebilir.';

  @override
  String get bondWhyDeepestTitle => 'Bu konuda en derin aşamadasınız';

  @override
  String get bondWhyDeepestDetail => 'İsterseniz yine de dönüp bakabilirsiniz.';

  @override
  String get bondWhyVarietyTitle => 'Öneri gün içinde değişir';

  @override
  String get bondWhyVarietyDetail =>
      'Aklınıza yatmadıysa başka bir konuya geçebilirsiniz.';

  @override
  String get bondWhyClose => 'Anladım';

  @override
  String get themesQuizzes => 'Quiz\'ler';

  @override
  String get weeklyRankingName => 'Haftanın Sıralama Oyunu';

  @override
  String get weeklyEntryRankingLine =>
      'Bu haftanın listesi: doğru sıra hangisi?';

  @override
  String get weeklyRankingHint => 'Sürükleyerek sırala.';

  @override
  String weeklyRankingExact(int count) {
    return '$count tanesi tam yerinde';
  }

  @override
  String get weeklyRankingTruth => 'Gerçek sıra';

  @override
  String roundsAbout(String partnerName) {
    return '$partnerName hakkında';
  }

  @override
  String todayRoundSize(int count) {
    return '$count kart';
  }

  @override
  String get talkSheetTitle => 'Konuşalım mı?';

  @override
  String talkSheetLead(String name) {
    return '$name de görecek.';
  }

  @override
  String get talkFieldTopic => 'Konu';

  @override
  String get talkFieldTime => 'Zaman';

  @override
  String get talkTopicHint => 'Örn. Hafta sonunu konuşalım';

  @override
  String get talkWhenTonight => 'Bu akşam';

  @override
  String get talkWhenTomorrow => 'Yarın';

  @override
  String get talkWhenPick => 'Saat seç';

  @override
  String get talkSave => 'Kaydet';

  @override
  String get talkAddSemantics => 'Konuşmak istediğin bir şey ekle';

  @override
  String get talkLaterChip => 'Sonra konuşalım mı?';

  @override
  String get talkLaterSaved => 'Sonraya ayrıldı';

  @override
  String get talkCardTonight => 'Bu akşam';

  @override
  String get talkCardToday => 'Bugün';

  @override
  String get talkCardTomorrow => 'Yarın';

  @override
  String get talkCardWanted => 'Konuşmak istediğiniz';

  @override
  String get talkCardBackTo => 'Sonra dönelim dediğiniz';

  @override
  String talkAtQuestion(String at) {
    return '$at konuşalım mı?';
  }

  @override
  String get talkRemove => 'Kaldır';

  @override
  String inboxTalkTopic(String name) {
    return '$name konuşmak istediği bir konu bıraktı';
  }

  @override
  String get convoGuideLater => 'Yolculuk bitince burada konuşabilirsiniz.';

  @override
  String get monthlyTitle => 'Bu Ay Biz';

  @override
  String get monthlyEntryEyebrow => 'Bu Ay Biz';

  @override
  String get monthlyEntryStart => 'Başlayalım';

  @override
  String get monthlyEntryResumeTitle =>
      'Kaldığınız yerden <i>devam</i> edebilirsiniz';

  @override
  String get monthlyEntryResumeBody => 'Cevaplarınız kaydedildi; acele yok.';

  @override
  String get monthlyEntryResume => 'Devam edelim';

  @override
  String get monthlyEntryWaitingTitle => 'Sen <i>bitirdin</i>';

  @override
  String monthlyEntryWaitingBody(String partner) {
    return '$partner de bitirince birlikte açarsınız.';
  }

  @override
  String get monthlyEntryOpenedTitle => 'Cevaplar <i>açıldı</i>';

  @override
  String get monthlyEntryOpenedBody => 'Aynı ayı iki bakıştan gördünüz.';

  @override
  String get monthlyEntryOpened => 'Cevaplara bakalım';

  @override
  String get monthlyEntryTalkTitle => 'Birlikte <i>konuşmak</i> ister misiniz?';

  @override
  String get monthlyEntryTalkBody =>
      'Hazır olduğunuzda buradan devam edebilirsiniz.';

  @override
  String monthlyEntryQuiet(String monthTo) {
    return '$monthTo dönüp bakmak için biraz daha vaktiniz var';
  }

  @override
  String get monthlyEntryNotNow => 'Bu ay değil';

  @override
  String monthlyIntroTitle(String month) {
    return '$month nasıl <i>geçti?</i>';
  }

  @override
  String monthlyIntroOpenUntil(String dateTo) {
    return '$dateTo kadar açık.';
  }

  @override
  String get monthlyIntroStart => 'Başlayalım';

  @override
  String get monthlyIntroLater => 'Sonra devam ederim';

  @override
  String get monthlyIntroWhy => 'Neden bu?';

  @override
  String get monthlyWhyTitle => 'Neden bunu soruyoruz?';

  @override
  String get monthlyWhyHonest =>
      'Araştırmaya dayalı bir fikir; klinik bir ölçek ya da terapi değil.';

  @override
  String get monthlyWhyIntro =>
      'Bu Ay Biz, ayı birlikte hatırlamanız, birbirinizi dinlemeniz ve gelecek ay için küçük bir şey bulmanız için. Puan vermez, kimseyi kıyaslamaz; yalnızca ikinizin sözcükleri kalır.';

  @override
  String get monthlyWhyClose => 'Anladım';

  @override
  String get monthlyChapterAnswers => 'Cevaplar';

  @override
  String get monthlyChapterEnvelope => 'Kapalı zarf';

  @override
  String get monthlyChapterOpening => 'Açılış';

  @override
  String get monthlyChapterTalk => 'Konuşma';

  @override
  String get monthlyChapterSeal => 'Mühür';

  @override
  String monthlyPathStep(int n, int total, String chapter) {
    return '$chapter · $n / $total';
  }

  @override
  String monthlyPathSemantics(String chapter) {
    return 'Bu Ay Biz yolu: $chapter';
  }

  @override
  String get monthlyWordHint => 'Tek bir kelime';

  @override
  String get monthlyTextHint => 'Birkaç kelime yeter';

  @override
  String get monthlyStarLabel => 'Bunu konuşmak isterim';

  @override
  String get monthlyPrivateLabel => 'Yalnızca bende kalsın';

  @override
  String get monthlySkip => 'Bu soruyu atla';

  @override
  String get monthlyNext => 'Devam';

  @override
  String get monthlySend => 'Gönder';

  @override
  String get monthlyStarter1 => 'Bana çay yaptı';

  @override
  String get monthlyStarter2 => 'Beni güldürdü';

  @override
  String get monthlyStarter3 => 'Beni dinledi';

  @override
  String get monthlyStarter4 => 'Bir şey fark etti';

  @override
  String get monthlyWaitTitle => 'Sen <i>bitirdin</i>';

  @override
  String monthlyWaitPartner(String partner) {
    return '$partner yanıtlıyor';
  }

  @override
  String monthlyWaitSteps(int done, int total) {
    return '$done / $total adım';
  }

  @override
  String get monthlyWaitLater => 'Sonra bakarım';

  @override
  String get monthlyRevealTitle => 'Cevaplar açıldı';

  @override
  String get monthlyGroupWord => 'Tek kelime';

  @override
  String get monthlyGroupAppreciation => 'Takdir';

  @override
  String get monthlyGroupMoment => 'En güzel an';

  @override
  String get monthlyGroupPositions => 'İki bakış';

  @override
  String get monthlyGroupStress => 'Sizi yoranlar';

  @override
  String get monthlyGroupOther => 'Bu ayın başka yanları';

  @override
  String get monthlyVantageNear => 'Burada yakın duruyorsunuz.';

  @override
  String get monthlyVantageApart => 'Burada farklı yerlerde duruyorsunuz.';

  @override
  String get monthlyVantageHint =>
      '“Senin tarafında nasıldı?” diye sorabilirsiniz.';

  @override
  String get monthlySameChoice => 'İkiniz de aynısını seçtiniz.';

  @override
  String monthlyStarredBy(String name) {
    return '$name bunu konuşmak istiyor';
  }

  @override
  String get monthlyRevealNext => 'Bir konu seçin';

  @override
  String get monthlyRevealEmpty =>
      'Bu ay yan yana açılan cevap yok. İsterseniz yine de birlikte bir şey konuşabilirsiniz.';

  @override
  String get monthlyYou => 'Sen';

  @override
  String get monthlyTopicEyebrow => 'Birlikte';

  @override
  String get monthlyTopicTitle =>
      'Bu ay üzerine <i>konuşmak</i> ister misiniz?';

  @override
  String get monthlyReasonStarred => 'İşaretlediğiniz bir şey';

  @override
  String get monthlyReasonApart => 'Burada farklı yerlerde duruyorsunuz';

  @override
  String get monthlyReasonTogether => 'Burada yakın duruyorsunuz';

  @override
  String get monthlyReasonMonth => 'Bu ayın cevaplarından';

  @override
  String get monthlyTopicConfirm => 'Bunu konuşalım';

  @override
  String get monthlyTopicNone => 'Bu ay konuşmayalım';

  @override
  String get monthlyTopicEmpty =>
      'Bu ay için önerilecek bir konu yok. İsterseniz yine de oturup sohbet edebilirsiniz.';

  @override
  String get monthlyTopicContinue => 'Devam';

  @override
  String get monthlyPauseEyebrow => 'Birlikte zaman';

  @override
  String get monthlyPauseTitle =>
      'Bir yere <i>oturup</i> konuşmak ister misiniz?';

  @override
  String monthlyPauseTopic(String topic) {
    return 'Konu: $topic';
  }

  @override
  String get monthlyPauseNoTopic =>
      'Bu ay bir konu seçmediniz. İsterseniz serbestçe sohbet edebilirsiniz.';

  @override
  String get monthlyPauseStarters => 'Buradan başlayabilirsiniz';

  @override
  String get monthlyPauseDone => 'Konuştuk';

  @override
  String get monthlyPauseLater => 'Sonra';

  @override
  String get monthlyAfterTitle => 'Konuştuktan <i>sonra</i>';

  @override
  String get monthlyAfterWish => 'Küçük bir dilek';

  @override
  String get monthlyAfterWishHint => 'Eğer … olursa, … yaparız.';

  @override
  String get monthlyAfterOffer => 'Küçük bir niyet';

  @override
  String get monthlyAfterOfferHint =>
      'Önümüzdeki ay onun için yapmak istediğim küçük bir şey';

  @override
  String get monthlyAfterShare => 'Kartpostala eklensin';

  @override
  String get monthlyAfterContinue => 'Kartpostala geç';

  @override
  String get monthlyCardEyebrow => 'Bu ayın kartpostalı';

  @override
  String monthlyCardTitle(String month) {
    return '$month <i>sizinle</i> geçti';
  }

  @override
  String monthlyCardMonth(String month) {
    return '$month kartpostalı';
  }

  @override
  String get monthlyCardKeep => 'Saklayın';

  @override
  String get monthlyCardShare => 'Paylaşın';

  @override
  String get monthlyCardPromise => 'Söz';

  @override
  String monthlyCardTopic(String topic) {
    return 'Konuştuğunuz: $topic';
  }

  @override
  String monthlyCardShareText(String month) {
    return '$month kartpostalımız';
  }

  @override
  String get monthlySealNone => 'Konuştuktan sonra mühürlenir.';

  @override
  String get monthlySealHalf => 'İkiniz de “Konuştuk” deyince tamamlanır.';

  @override
  String get monthlySealFull => 'Mühürlendi.';

  @override
  String monthlySealSemantics(String state) {
    return 'Mühür: $state';
  }

  @override
  String get monthlySealStateNone => 'boş';

  @override
  String get monthlySealStateHalf => 'yarım';

  @override
  String get monthlySealStateFull => 'tam';

  @override
  String get monthlySumWords => 'Bu ayı şöyle gördünüz';

  @override
  String get monthlySumApart => 'Burada farklı yerlerde durmuş olabilirsiniz';

  @override
  String get monthlySumMoment => 'En sevdiğiniz ortak an';

  @override
  String get monthlySumContinue => 'Devam etmek istediğiniz';

  @override
  String get monthlySumReturn => 'Yeniden dönmek istediğiniz';

  @override
  String get monthlyBizEyebrow => 'Bu ay';

  @override
  String monthlyBizSealedTitle(String month) {
    return '$month kartpostalınız <i>hazır</i>';
  }

  @override
  String get monthlyBizSealedBody =>
      'İkiniz de baktınız; kartpostal mühürlendi.';

  @override
  String monthlyBizHalfTitle(String month) {
    return '$month kartpostalınız <i>hazır</i>';
  }

  @override
  String get monthlyBizHalfBody =>
      'Mühür, ikiniz de konuştuğunuzda tamamlanır.';

  @override
  String monthlyBizOpenTitle(String month) {
    return '$month kartpostalınız <i>açıldı</i>';
  }

  @override
  String get monthlyBizOpenBody => 'Konuştuğunuzda mühürlenir.';

  @override
  String get monthlyBizDeck => 'Kartpostallarımız';

  @override
  String get monthlyBizDeckAll => 'Tümü';

  @override
  String get monthlyBizMementosTitle => 'Hatıralarımız';

  @override
  String get monthlyBizMementosDetail =>
      'Kartpostallar, yolculuklar, özel günler';

  @override
  String get monthlyMementosTitle => 'Hatıralarımız';

  @override
  String get monthlyMementosEmptyTitle => 'Hatıralarınız burada birikecek';

  @override
  String get monthlyMementosEmptyBody =>
      'Bir ayı birlikte değerlendirdiğinizde ya da bir yolculuğu tamamladığınızda burada saklanır.';

  @override
  String get monthlyMementoJourney => 'Yolculuğu tamamladınız';

  @override
  String get monthlyMementoJourneyBody => 'Birlikte tamamladınız.';

  @override
  String get monthlyMementoSealHalf => 'Mührün yarısı hazır';

  @override
  String get monthlyMementoSealOpen => 'Konuştuğunuzda mühürlenir';

  @override
  String get monthlyErrorTitle => 'Bu Ay Biz açılamadı';

  @override
  String get monthlyNeedPartnerTitle => 'Bu Ay Biz ikiniz için';

  @override
  String get monthlyNeedPartnerBody =>
      'Partneriniz bağlandığında ayı birlikte değerlendirebilirsiniz.';

  @override
  String get monthlyClosedNote => 'Bu Ay Biz, her ayın son günlerinde açılır.';

  @override
  String get monthlyClosedAction => 'Tamam';

  @override
  String get monthlySavedToast => 'Kartpostal Biz’de saklandı';

  @override
  String get talkMoreSemantics => 'Seçenekler';

  @override
  String get weeklyQuietWeek => 'Bu hafta henüz bir şey yok.';

  @override
  String get memoriesPromptEyebrow => 'Anı ekle';

  @override
  String get memoriesEmptyHeadline =>
      'İlk anınızı birlikte <i>saklamak</i> ister misiniz?';

  @override
  String get konusEmptyTitle => 'Henüz konuşmadınız';

  @override
  String get konusEmptyAction => 'Günün sorusuna git';

  @override
  String konusPickedByPartner(String name) {
    return 'Saati $name seçti';
  }

  @override
  String get konusPickedByMe => 'Saati sen seçtin';

  @override
  String get konusThreadMore => 'Seçenekler';

  @override
  String get konusSavedLink => 'Kaydedilenler';

  @override
  String get konusFilterEmpty => 'Burada henüz konuşma yok.';

  @override
  String get welcomeAtTitle1 => 'İkiniz için,\n<i>sakin</i> bir yer';

  @override
  String get welcomeAtBody1 =>
      'Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.';

  @override
  String get welcomeAtTitle2 => 'Önce <i>kendi</i>\ncevabınız';

  @override
  String get welcomeAtBody2 => 'Sen yazarken partnerin göremez.';

  @override
  String get welcomeAtTitle3 => 'Sonra <i>birlikte</i>\naçılır';

  @override
  String get welcomeAtBody3 => 'İkiniz de yazınca cevaplar aynı anda açılır.';

  @override
  String get welcomeAtTitle4 => 'Hikâyeniz\n<i>birikir</i>';

  @override
  String get welcomeAtBody4 =>
      'Cevaplar, anılar ve önemli günler ikinize ait tek bir yerde toplanır.';

  @override
  String get welcomeAtStart => 'Başlayalım';

  @override
  String get welcomeAtHaveAccount => 'Zaten hesabım var';

  @override
  String get authCodeEyebrow => 'Giriş kodun';

  @override
  String get onboardingNameLabel => 'Adın';

  @override
  String get onboardingInviteBody =>
      'Partnerin katılınca sorular başlar. Bu arada tek başına da bakabilirsin.';

  @override
  String get connectEnterTitle => 'Davet <i>kodu</i>';

  @override
  String get connectLinkEyebrow => 'Davet bağlantınız';

  @override
  String get connectCopyLink => 'Bağlantıyı kopyala';

  @override
  String connectValidUntilShort(String date) {
    return 'Son gün: $date';
  }

  @override
  String get connectSkipAlone => 'Önce tek başıma bakayım';

  @override
  String get connectHaveCode => 'Davet kodum var';

  @override
  String get connectShowInvite => 'Partnerimi ben davet edeyim';

  @override
  String get connectInviterEyebrow => 'Davet eden';

  @override
  String get exploreSearchLabel => 'Ara';

  @override
  String get exploreSearchHint => 'Konu, oyun, yolculuk ya da buluşma fikri';

  @override
  String get exploreSearchEmpty => 'Buna uyan bir şey bulamadık.';

  @override
  String get exploreSearchTopics => 'Konular';

  @override
  String get exploreSearchGames => 'Oyunlar';

  @override
  String get exploreSearchJourneys => 'Yolculuklar';

  @override
  String get exploreSearchIdeas => 'Buluşma fikirleri';

  @override
  String get exploreQuickMore => 'Tüm oyunlar';

  @override
  String get exploreTogetherTitle => 'Birlikte';

  @override
  String exploreIdeaHours(String hours) {
    return '$hours saat';
  }

  @override
  String exploreIdeaMinutes(int count) {
    return '$count dk';
  }

  @override
  String get bondLess => 'Daha az göster';

  @override
  String get bondWhySheetTitle => 'Neden <i>bu</i>?';

  @override
  String get bondStarsCaption =>
      'Birlikte ne kadar yol aldığınızı gösterir; bir not değildir.';

  @override
  String get themeEyebrow => 'Konu';

  @override
  String get themesFilterTitle => 'Neye bakmak istersiniz?';

  @override
  String get themesFilterLabel => 'Filtre';

  @override
  String resultHeadlineSome(String total, String same) {
    return '<i>Bazılarında</i> aynı fikirdeydiniz';
  }

  @override
  String resultHeadlineMost(String total, String same) {
    return '<i>Çoğunda</i> aynı fikirdeydiniz';
  }

  @override
  String resultHeadlineAll(String total) {
    return '<i>Hepsinde</i> aynı fikirdeydiniz';
  }

  @override
  String get resultHeadlineNone => 'Bu turda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineOneSame => 'Bu soruda <i>aynı fikirdeydiniz</i>';

  @override
  String get resultHeadlineOneDiff => 'Bu soruda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineWaiting => '<i>Bitirdin</i>';

  @override
  String get resultHeadlineOpen => 'İkinizin cevapları <i>yan yana</i>';

  @override
  String get resultLater => 'Sonra';

  @override
  String get resultMarkSame => 'Aynı yerdeydiniz';

  @override
  String get resultMarkDifferent => 'Farklı yerdeydiniz';

  @override
  String resultNoteFrom(String name, String note) {
    return '$name: $note';
  }

  @override
  String get answerLater => 'Sonra devam ederim';

  @override
  String get answerMoreWhy => 'Bu soru neden burada?';

  @override
  String get answerSealedTitle => '<i>Cevapladın</i>';

  @override
  String get answerReadyTitle => 'İkiniz de <i>cevapladınız</i>';

  @override
  String get revealStarterWhy => 'Neden bu?';

  @override
  String get revealReactHeart => 'Kalp bırak';

  @override
  String get revealReactHand => 'Eller havada';

  @override
  String get revealReactBulb => 'Aklımda kaldı';

  @override
  String get revealReactTalk => 'Konuşalım';

  @override
  String revealReactPartner(String name) {
    return '$name bu tepkiyi bıraktı';
  }

  @override
  String get monthlyEntryMinutes => 'Yaklaşık 6 dakika';

  @override
  String get monthlyTodayTitleReady => 'Bu Ay Biz hazır';

  @override
  String get monthlyTodayTitle => 'Bu Ay Biz';

  @override
  String get monthlyTodayMetaContinue => 'Kaldığınız yerden';

  @override
  String get monthlyTodayMetaOpened => 'Cevaplar açıldı';

  @override
  String get monthlyTodayMetaTalk => 'Sıra konuşmada';

  @override
  String get monthlyEyebrowWord => 'Tek kelime';

  @override
  String monthlyWordTitle(String month) {
    return '$month tek kelimeyle <i>anlatsan?</i>';
  }

  @override
  String get monthlyScaleNone => 'Cevabınız';

  @override
  String get monthlyRevealStar => 'Aynı ayı iki <i>bakıştan</i> gördünüz';

  @override
  String get monthlyRevealSame => 'İkiniz de aynı <i>kelimeyi</i> seçtiniz';

  @override
  String get monthlyPrevCards => 'Önceki kartpostallar';

  @override
  String get monthlyDeckEmpty =>
      'Kartpostallarınız burada üst üste birikecek. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.';

  @override
  String get yearBookTitle => 'Bizim <i>yılımız</i>';

  @override
  String get yearBookLead =>
      'Yılın sonunda kartpostallarınız küçük bir kitapta toplanır.';

  @override
  String yearBookCount(int n) {
    return '$n kartpostal';
  }

  @override
  String get yearBookOpen => 'Aralık’ta tamamlanır';

  @override
  String get yearBookClosed => 'Yıl tamamlandı';

  @override
  String get yearBookPreview => 'Önizleyin';

  @override
  String get yearBookEmpty =>
      'Kartpostallarınız burada toplanacak. İlkini bir ayı birlikte değerlendirdiğinizde alırsınız.';

  @override
  String get yearBookFigures => 'Yılın rakamları';

  @override
  String get yearBookPreviewEyebrow => 'Kitap önizlemesi';

  @override
  String yearBookPage(int n, int total) {
    return 'Sayfa $n / $total';
  }

  @override
  String get yearBookPreviewNote =>
      'Yalnızca uygulamada, ikinizin görebileceği bir yerde durur.';

  @override
  String get jestEyebrow => 'Küçük bir jest';

  @override
  String get jestTitle => 'Bugün <i>küçük</i> bir şey?';

  @override
  String jestFromWish(String name) {
    return '$name bunu kartpostalınıza yazmıştı.';
  }

  @override
  String jestFromOffer(String name) {
    return '$name bunu sizin için yapmak istemişti.';
  }

  @override
  String get jestDone => 'Yaptım';

  @override
  String get jestOther => 'Başka bir fikir';

  @override
  String get jestNotToday => 'Bugün olmasın';

  @override
  String get jestDoneTitle => 'Bugünlük <i>bu kadar</i> yeter';

  @override
  String get jestEmptyTitle => 'Bugün için bir <i>istek</i> yok';

  @override
  String get jestEmptyBody =>
      'Bir ayı birlikte değerlendirdiğinizde, yazdığınız küçük istekler burada görünür.';

  @override
  String get jestTodayTitle => 'Küçük bir jest';

  @override
  String get jestClose => 'Tamam';

  @override
  String calBoardStreak(int streak) {
    return 'Ritminiz: <i>$streak</i> gün';
  }

  @override
  String get paywallBoardTitle => 'Birlikte <i>daha fazlası</i>.';

  @override
  String get paywallBoardActiveTitle => 'Atcha+ <i>açık</i>.';

  @override
  String get capsuleBoardTitle => 'Zaman <i>kapsülü</i>';

  @override
  String get monthlyTalkStarter1 => 'Bu ay en çok hangi anımız aklında kaldı?';

  @override
  String get monthlyTalkStarter2 =>
      'Birbirimize daha çok vakit ayırmak için küçük bir şey ne olur?';

  @override
  String get monthlyTalkStarter3 => 'Seni en çok hangi anda yakın hissettim?';

  @override
  String get monthlyWhySheetTitle => 'Bunu <i>neden</i> soruyoruz?';

  @override
  String bizCoupleNames(String me, String partner) {
    return '$me <i>&</i> $partner';
  }

  @override
  String todayGreetingName(String greeting, String name) {
    return '$greeting, <i>$name</i>';
  }

  @override
  String get todaySealedTitle => 'Cevapladın';

  @override
  String get todayStarterRemind => 'Aklıma bir şey geldi';

  @override
  String get settingsGroupForYou => 'Kişisel';

  @override
  String get settingsGroupData => 'Verileriniz';

  @override
  String get settingsGroupHelp => 'Yardım';

  @override
  String get settingsGroupPrefs => 'Tercihleriniz';

  @override
  String get settingsHelpRow => 'Destek ve geri bildirim';

  @override
  String get settingsSafetyRow => 'Güvenlik ve bildirme';

  @override
  String get settingsStateOn => 'Açık';

  @override
  String get settingsStateOff => 'Kapalı';

  @override
  String settingsReminderValue(String part, String time) {
    return '$part $time';
  }

  @override
  String get settingsDayMorning => 'Sabah';

  @override
  String get settingsDayAfternoon => 'Öğleden sonra';

  @override
  String get settingsDayEvening => 'Akşam';

  @override
  String get askHeadline => 'Ne <i>sormak</i> istersin?';

  @override
  String get guidesDoneSection => 'Tamamladıklarınız';

  @override
  String get deckGamesTitle => 'Oyunlar';

  @override
  String get deckJourneysTitle => 'Yolculuklar';

  @override
  String deckNextUp(String name) {
    return 'Bu sefer: $name';
  }

  @override
  String get deckChooseTitle => 'Hangisini oynayalım?';

  @override
  String get deckChooseJourney => 'Hangi yolculuk?';

  @override
  String get deckPlay => 'Oyna';

  @override
  String get deckJourneyStart => 'Başla';

  @override
  String get deckOtherGame => 'Başka oyun';

  @override
  String get deckOtherJourney => 'Başka yolculuk';

  @override
  String get themesStartedGroup => 'Başladıklarınız';

  @override
  String get themesStartedTag => 'Devam';

  @override
  String get themesDiscoverGroup => 'Keşfedilecekler';

  @override
  String get usFirstDay => 'İlk gününüz';

  @override
  String get weeklyWordsAnswered => 'Soruları birlikte cevapladınız.';

  @override
  String get weeklyWordsAllSame =>
      'Soruları birlikte cevapladınız; hepsinde aynı düşündünüz.';

  @override
  String get weeklyWordsMostlySameOneApart =>
      'Soruların çoğunda aynı düşündünüz; birinde ayrıldınız.';

  @override
  String get weeklyWordsMostlySameSomeApart =>
      'Soruların çoğunda aynı düşündünüz; birkaçında ayrıldınız.';

  @override
  String get weeklyWordsOneApart =>
      'Soruları birlikte cevapladınız; birinde farklı düşündünüz.';

  @override
  String get weeklyWordsOftenApart =>
      'Soruları birlikte cevapladınız; birçoğunda farklı düşündünüz.';

  @override
  String get weeklyWordsPlayed => 'Birlikte oyun oynadınız.';

  @override
  String celebrateStreakDays(int count) {
    return '$count gün üst üste';
  }

  @override
  String get celebrateStreakFirst => 'Seriniz bugün başladı';

  @override
  String get celebrateWellDone => 'Bugün de birlikteydiniz';

  @override
  String get celebrateContinue => 'Devam';

  @override
  String celebrateSemantics(String line) {
    return 'Tebrikler. $line';
  }

  @override
  String get celebrateStreakUnit => 'gün üst üste';

  @override
  String get explorePlacesButton => 'Yolculuklar ve buluşma fikirleri';

  @override
  String get exploreSuggestEyebrow => 'Önerimiz';

  @override
  String get exploreSuggestResumeEyebrow => 'Kaldığınız yer';

  @override
  String get exploreSuggestStart => 'Başlayalım';

  @override
  String get exploreSuggestIdea => 'Bir göz atalım';

  @override
  String get explorePlacesEmpty => 'Burada henüz bir şey yok.';

  @override
  String get explorePlacesOther => 'Diğer fikirler';

  @override
  String get flowBridgeEyebrow => 'Isınma tamam';

  @override
  String get flowBridgeTitle => 'Sırada <i>günün sorusu</i>';

  @override
  String get flowBridgeNext => 'Soruya geç';

  @override
  String get flowBridgeLater => 'Sonra';

  @override
  String get todayFlowEyebrow => 'Bugünün turu';

  @override
  String todayFlowWarmup(String game) {
    return 'Isınma · $game';
  }

  @override
  String get todayFlowStart => 'Isınmayla başla';

  @override
  String get todayFlowToQuestion => 'Soruya geç';

  @override
  String todayThemeLine(String theme) {
    return 'Bugün $theme günü.';
  }

  @override
  String get todayThemeMon => 'destek';

  @override
  String get todayThemeTue => 'merak';

  @override
  String get todayThemeWed => 'oyun';

  @override
  String get todayThemeThu => 'takdir';

  @override
  String get todayThemeFri => 'iyi haber';

  @override
  String get todayThemeSat => 'yenilik';

  @override
  String get todayThemeSun => 'anlam';

  @override
  String todayTomorrow(String theme) {
    return 'Yarın <i>yeni</i> bir tur var.';
  }

  @override
  String get todayWeekDays => 'P,S,Ç,P,C,C,P';

  @override
  String todayWeekSemantics(String days) {
    return 'Bu hafta birlikte bir şey yaptığınız günler: $days';
  }

  @override
  String get todayWeekSemanticsNone => 'Bu hafta yeni başlıyor.';

  @override
  String get todayFlowShortQuestion => 'Soru';

  @override
  String get echoEyebrow => 'Sözlerinizden';

  @override
  String get echoOpen => 'Bu konuşmayı yeniden aç';

  @override
  String get echoLead =>
      'Bir zamanlar böyle demiştiniz. Bugün olsa ne derdiniz?';

  @override
  String exploreContinueTitle(String topic) {
    return 'Bugünün konusu: $topic';
  }

  @override
  String get todayFullBody => 'Bugünü birlikte tamamladınız.';

  @override
  String todayRhythm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük ritim',
    );
    return '$_temp0';
  }

  @override
  String todayMonthDays(int count) {
    return 'Bu ay birlikte $count gün';
  }

  @override
  String get flagHintRed => 'Olmaz';

  @override
  String get flagHintGrey => 'Duruma göre';

  @override
  String get flagHintGreen => 'Çok iyi';

  @override
  String get stageLivesApart => 'Ayrı evlerde yaşıyoruz';

  @override
  String todayTopicLine(String topic) {
    return 'Bugünün konusu: $topic';
  }

  @override
  String get todayJourneyEyebrow => 'Yolculuk';

  @override
  String get quizTitle => 'Haftanın Quizi';

  @override
  String get quizUnavailable =>
      'Bu haftanın quizi henüz hazır değil. Biraz sonra yeniden bakabilirsiniz.';

  @override
  String get quizAnother => 'Bir quiz daha';

  @override
  String quizPartnerReady(String name) {
    return '$name hazır';
  }

  @override
  String quizArrived(String name) {
    return '$name geldi';
  }

  @override
  String quizMeta(int size, int total) {
    return '$size seçenek · $total eşleşme';
  }

  @override
  String quizProgress(int played, int total) {
    return '$played/$total';
  }

  @override
  String get quizFinal => 'Final';

  @override
  String get quizSemi => 'Yarı final';

  @override
  String get quizQuarter => 'Çeyrek final';

  @override
  String quizLast(int size) {
    return 'Son $size';
  }

  @override
  String get quizStatusReady => 'Hazır';

  @override
  String get quizStatusHere => 'Burada';

  @override
  String get quizStatusInvited => 'Davet gitti';

  @override
  String get quizStatusAway => 'Henüz gelmedi';

  @override
  String get quizHow =>
      'İkiniz aynısını seçince o seçenek kalır; ayrı düşerseniz konuşup karar verirsiniz.';

  @override
  String get quizReady => 'Hazırım';

  @override
  String quizReadyWaiting(String name) {
    return '$name hazır olunca başlıyor.';
  }

  @override
  String get quizApart => 'Ayrı düştünüz. Yazı tura da olur.';

  @override
  String quizWaitingPick(String name) {
    return '$name henüz seçmedi…';
  }

  @override
  String quizPartnerPicked(String name) {
    return '$name seçimini yaptı. Sıra sende.';
  }

  @override
  String get quizPickHint => 'Hangisi daha önemli?';

  @override
  String get quizVs => 'ya da';

  @override
  String get quizChampionEyebrow => 'Bu haftanın kazananı';

  @override
  String get quizChampionBody => 'İkiniz birlikte seçtiniz.';

  @override
  String get quizEntryAgain =>
      'Bu haftanın quizi bitti. Bir tane daha ister misiniz?';

  @override
  String quizEntryDone(String champion) {
    return 'Bu haftanın kazananı: $champion. Bir tane daha?';
  }

  @override
  String get quizEntryContinue => 'Kaldığınız yerden devam.';

  @override
  String get quizEntryLine => 'İki seçenek, tek kazanan.';

  @override
  String quizInvitedBy(String name) {
    return '$name seni Haftanın Quizi’ne çağırıyor';
  }

  @override
  String get quizJoin => 'Geliyorum';

  @override
  String inboxQuizInvite(String name) {
    return '$name seni Haftanın Quizi’ne çağırdı';
  }

  @override
  String get capsuleNudgeTitle =>
      'Bunu bir zaman kapsülüne koymak ister misin?';

  @override
  String get capsuleNudgeToday => 'Bugünü kapsüle koyalım mı?';

  @override
  String get capsuleNudgeQuiz =>
      'Bu haftanın seçimini kapsülü açtığınız gün okumak çok tatlı olur.';

  @override
  String capsuleNudgeTopic(String title) {
    return 'Konu önerisi: $title';
  }

  @override
  String get capsuleNudgeButton => 'Kapsüle yazayım';

  @override
  String get capsuleTopicLabel => 'Ne hakkında yazmak istersin?';

  @override
  String get capsuleTopicOwn => 'Kendi konum';

  @override
  String get capsuleTopicOwnHint => 'Konun ne olsun?';

  @override
  String get todayTomorrowTopic => 'Yarın <i>yeni bir konu</i> var.';

  @override
  String get quizCoin => 'Yazı tura atalım';

  @override
  String get capsuleMomentQuizTitle => 'Haftanın Quizi’nden';

  @override
  String capsuleMomentQuizPrompt(String champion) {
    return 'Bu hafta quizde birlikte “$champion” seçtik; bunu açtığımızda…';
  }

  @override
  String get todayQuizWaiting => 'Haftanın Quizi bu hafta sizi bekliyor';

  @override
  String get todayQuizWaitingCta => 'Quize göz at';

  @override
  String get quizReactionSerious => 'Ciddi misin?';

  @override
  String get quizReactionConvince => 'İkna et beni';

  @override
  String get quizReactionYours => 'Tamam, seninki olsun';

  @override
  String quizReactionFrom(String name, String text) {
    return '$name: $text';
  }

  @override
  String get quizReactionSent => 'Gönderildi';

  @override
  String get quizApartHint =>
      'Ayrı yerlerdeyseniz telefonda konuşarak oynamak çok daha keyifli.';

  @override
  String get settingsSceneFigures => 'Sahnelerde Hilo & Selo';

  @override
  String get settingsSceneFiguresDetail =>
      'Kapalıyken sahnelerde bir çift yerine küçük kâğıt nesneler görünür. Yalnızca bu telefonda.';

  @override
  String get quizChampionCoin => 'Finali yazı tura belirledi.';

  @override
  String get boardTitle => 'Atchapoly';

  @override
  String get boardEntryLine => 'Zarlı, kartlı bir masa oyunu';

  @override
  String boardLocalLine(String name) {
    return 'İkiniz bu telefonda oynayabilirsiniz; $name isterse kendi telefonundan da katılır.';
  }

  @override
  String get boardLocalStart => 'Bu telefonda başla';

  @override
  String boardJoinLine(String name) {
    return '$name oyunu kendi telefonunda açtı.';
  }

  @override
  String get boardJoinOwn => 'Kendi telefonumdan katıl';

  @override
  String get boardIntro =>
      'Her karede iki seçenek var; birini seçip yaparsınız.';

  @override
  String get boardLength => 'Ne kadar sürsün?';

  @override
  String get boardLengthShort => 'Kısa · 20 puan';

  @override
  String get boardLengthMid => 'Orta · 30 puan';

  @override
  String get boardLengthLong => 'Uzun · 45 puan';

  @override
  String get boardOpen => 'Oyunu kur';

  @override
  String get boardConsent =>
      'Her zaman pas geçebilir, oyunu istediğiniz an bitirebilirsiniz.';

  @override
  String get boardTurnNow => 'Sıra sende';

  @override
  String boardAlev(int alev, int target) {
    return '$alev/$target puan';
  }

  @override
  String get boardLobbyLine => 'İkiniz de hazır olunca başlıyor.';

  @override
  String get boardReadyYes => 'hazır';

  @override
  String get boardReadyNo => 'bekleniyor';

  @override
  String get boardReady => 'Hazırım';

  @override
  String get boardNotReady => 'Hazır değilim';

  @override
  String boardInvite(String name) {
    return '$name kendi telefonundan katılsın';
  }

  @override
  String get boardInviteSent => 'Davet gitti';

  @override
  String boardInvitedBy(String name) {
    return '$name seni Atchapoly’ye çağırıyor';
  }

  @override
  String get boardRoll => 'Zarı at';

  @override
  String boardWaitingRoll(String name) {
    return 'Sıra $name için';
  }

  @override
  String boardWaitingResolve(String name) {
    return '$name seçiyor…';
  }

  @override
  String boardGained(String name, int gain) {
    return '$name +$gain puan';
  }

  @override
  String boardAgainLine(String name) {
    return '$name bir kez daha atıyor';
  }

  @override
  String get boardDeckAtes => 'Ateş kartı';

  @override
  String get boardDeckSoru => 'Soru kartı';

  @override
  String get boardDeckCesaret => 'Cesaret kartı';

  @override
  String get boardDeckPoz => 'Yakın poz';

  @override
  String get boardCage => 'Kafes';

  @override
  String boardCageWait(String name) {
    return '$name Kafes’te: bir çift atarsa çıkar, değilse bir tur daha bekler.';
  }

  @override
  String get boardFirstEyebrow => 'İlk zar';

  @override
  String boardFirst(String name) {
    return 'Oyun başladı. İlk zar $name için.';
  }

  @override
  String boardMovedBack(int steps) {
    return '$steps kare geri gittin';
  }

  @override
  String boardMovedForward(int steps) {
    return '$steps kare ileri gittin';
  }

  @override
  String boardStartBonus(int bonus) {
    return 'Başlangıç’tan geçtin: +$bonus puan';
  }

  @override
  String boardMinutes(int minutes) {
    return '$minutes dakika';
  }

  @override
  String get boardAltLabel => 'İçkisiz';

  @override
  String get boardDone => 'Yaptık';

  @override
  String boardSip(int sip) {
    return 'Yerine $sip yudum';
  }

  @override
  String get boardSkip => 'Pas';

  @override
  String get boardOk => 'Devam';

  @override
  String boardWinner(String name) {
    return '$name kazandı';
  }

  @override
  String get boardFinalCard => 'Final kartı';

  @override
  String get boardNewGame => 'Yeni oyun';

  @override
  String get boardLeaveTitle => 'Oyun bitsin mi?';

  @override
  String get boardLeaveBody => 'Oyun ikiniz için de biter.';

  @override
  String get boardLeaveConfirm => 'Bitir';

  @override
  String get boardJoin => 'Geliyorum';

  @override
  String get boardMinimize => 'Tahtaya bak';

  @override
  String boardOpenCard(String label) {
    return 'Seçeneklere dön · $label';
  }

  @override
  String get boardYourTurn => 'Sıra sende';

  @override
  String boardTurnOf(String name) {
    return 'Sıra $name için';
  }

  @override
  String get boardTheirTurn => 'Sırası';

  @override
  String get boardChoose => 'Hangisi?';

  @override
  String boardPoints(int points) {
    return '+$points puan';
  }

  @override
  String get boardPickFirst => 'Önce bir seçenek';

  @override
  String get boardOptionDare => 'Cesaret';

  @override
  String get boardTileStart => 'BAŞLA';

  @override
  String get boardTileCage => 'KAFES';

  @override
  String get boardTileRest => 'MOLA';

  @override
  String get boardTileGoCage => 'KAFESE';

  @override
  String get boardTileAtes => 'ATEŞ';

  @override
  String get boardTileSoru => 'SORU';

  @override
  String get boardTileCesaret => 'CESARET';

  @override
  String get boardTilePoz => 'POZ';

  @override
  String get boardTileTask => 'GÖREV';

  @override
  String get boardTileAgain => 'TEKRAR';

  @override
  String get boardTileSwap => 'DEĞİŞ';

  @override
  String boardTileBack(int steps) {
    return 'GERİ $steps';
  }

  @override
  String boardTileForward(int steps) {
    return 'İLERİ $steps';
  }

  @override
  String boardPozLabel(int n) {
    return 'Pozisyon $n';
  }

  @override
  String get todayFlowBothIn => 'İkiniz de cevapladınız';

  @override
  String get todayFlowWarmupFinish => 'Isınmayı bitir';

  @override
  String bondWhyNearDetail(String stage) {
    return 'Sırada $stage aşaması var.';
  }

  @override
  String konusRowPartnerAnswered(String name) {
    return '$name cevapladı';
  }

  @override
  String get konusRowYouAnswered => 'Sen cevapladın';

  @override
  String get bizBadgesTitle => 'Rozetlerimiz';

  @override
  String get bizForUsTitle => 'Bizim için';

  @override
  String bizBadgesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozet',
    );
    return '$_temp0';
  }

  @override
  String bizBadgeSemantics(String topic, String stage) {
    return '$topic rozeti, $stage aşaması';
  }

  @override
  String bizBadgeAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu konuda $count soruyu birlikte cevapladınız.',
    );
    return '$_temp0';
  }

  @override
  String get celebrateDayDone => 'Bugünü birlikte tamamladınız';
}
