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
  String get usSoloMessage =>
      'Partnerin katıldığında hikâyeniz burada birikecek.';

  @override
  String get usSoloAction => 'Partnerini davet et';

  @override
  String get usNewCoupleMessage =>
      'Birlikte cevapladığınız sorular, bitirdiğiniz oyunlar ve anılarınız burada gün gün birikecek.';

  @override
  String get usNewCoupleAction => 'Bugünün sorusu';

  @override
  String get usOfflineNote =>
      'Çevrimdışısın. En son kaydedilen hâli gösteriliyor.';

  @override
  String get usLoadErrorTitle => 'Zaman çizginiz açılamadı';

  @override
  String get timelineLoadingOlder => 'Daha eski';

  @override
  String get timelineDailyQuestion => 'Günün sorusu';

  @override
  String get timelineToneLight => 'Hafif';

  @override
  String get timelineToneDeep => 'Derin';

  @override
  String get timelineToneFlirty => 'Flörtöz';

  @override
  String get timelineBothAnswered => 'İkiniz de cevapladınız';

  @override
  String get timelineOpenAnswersHint => 'Cevapları açar';

  @override
  String get timelineGame => 'Oyun';

  @override
  String timelineGameQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String get timelineMemory => 'Anı';

  @override
  String get timelineMemoryTrip => 'Seyahat';

  @override
  String get timelineMemoryDate => 'Buluşma';

  @override
  String get timelineMemoryHome => 'Ev';

  @override
  String get timelineMemoryMilestone => 'Dönüm noktası';

  @override
  String get timelineMemoryByMe => 'Sen ekledin';

  @override
  String timelineMemoryByPartner(String name) {
    return '$name ekledi';
  }

  @override
  String timelineMemoryPhoto(String title) {
    return 'Fotoğraf: $title';
  }

  @override
  String get insightThisMonth => 'Bu ay';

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
  String insightDiscoveries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tahminlerde $count yeni şey keşfettiniz.',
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
  String milestoneSemantics(String numeral, String label, String date) {
    return '$numeral $label, $date';
  }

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
  String get failureAlreadyConnected => 'Zaten bir partnerle bağlısın.';

  @override
  String get failureAlreadyRevealed => 'Cevaplar açıldı, artık değiştirilemez.';

  @override
  String get failurePremiumRequired => 'Bu, Atcha+ ile açılıyor.';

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
      'Flörtöz içerikler şu an kapalı. Ayarlar\'dan açabilirsin.';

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
  String get welcomeSubtitle =>
      'Günde tek bir soru, yalnızca ikiniz için. Cevaplar, ikiniz de yazınca birlikte açılır.';

  @override
  String get authEmailTitle => 'E-postanla başlayalım.';

  @override
  String get authEmailBody =>
      'Sana 6 haneli bir giriş kodu göndereceğiz. Şifre yok, hatırlaman gereken bir şey yok.';

  @override
  String get authEmailLabel => 'E-posta adresin';

  @override
  String get authEmailHint => 'ad@ornek.com';

  @override
  String get authEmailInvalid =>
      'Bu adres eksik görünüyor. Bir kez daha bakar mısın?';

  @override
  String get authSendCode => 'Kodu gönder';

  @override
  String get authOrDivider => 'ya da';

  @override
  String get authContinueApple => 'Apple ile devam et';

  @override
  String get authContinueGoogle => 'Google ile devam et';

  @override
  String get authPrivacyNote =>
      'Adresini yalnızca giriş için kullanırız. Cevaplarınız ikinizin arasında kalır.';

  @override
  String get authRateLimited =>
      'Kısa sürede birkaç kez kod istendi. Bir dakika sonra yeniden dene.';

  @override
  String get authProviderFailed =>
      'Giriş tamamlanamadı. Tekrar deneyebilir ya da e-postanla devam edebilirsin.';

  @override
  String get authCodeTitle => 'E-postanı kontrol et.';

  @override
  String get authCodeSentTo => '6 haneli kodu bu adrese gönderdik:';

  @override
  String get authCodeFieldLabel => '6 haneli giriş kodu';

  @override
  String get authCodeWrong =>
      'Bu kod tutmadı ya da süresi doldu. Yeni bir kod isteyebilirsin.';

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
  String get authCodeSpamHint => 'Gelmediyse gereksiz klasörüne de bir bak.';

  @override
  String get onboardingBack => 'Geri';

  @override
  String get onboardingNameTitle => 'Sana nasıl seslenelim?';

  @override
  String get onboardingNameBody =>
      'Adın yeterli. Partnerin seni bu adla görecek.';

  @override
  String get onboardingNameHint => 'Adın';

  @override
  String get onboardingUsTitle => 'Ne zamandır birliktesiniz?';

  @override
  String get onboardingUsBody =>
      'İstersen başlangıç tarihinizi ekle, özel günlerinizi biz hatırlayalım. Bu tarihi yalnızca ikiniz görürsünüz.';

  @override
  String get onboardingDateLabel => 'Başlangıç tarihi';

  @override
  String get onboardingDatePlaceholder => 'Bir tarih seç';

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
  String get onboardingLater => 'Sonra';

  @override
  String get onboardingConnectTitle => 'Şimdi ikinizi bağlayalım.';

  @override
  String get connectTitle => 'Partnerinle bağlan';

  @override
  String get connectSegmentInvite => 'Davet et';

  @override
  String get connectSegmentEnter => 'Kodu gir';

  @override
  String get connectInviteBody =>
      'Bağlantıyı partnerine gönder ya da kodu ona söyle.';

  @override
  String get connectEnterBody =>
      'Partnerinin gönderdiği 8 karakterlik kodu yaz.';

  @override
  String get connectCodeEyebrow => 'Davet kodun';

  @override
  String connectCodeSemantics(String code) {
    return 'Davet kodu $code';
  }

  @override
  String connectValidUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString tarihine kadar geçerli';
  }

  @override
  String get connectPending =>
      'Davetin hazır. Partnerin katıldığında burada göreceksin.';

  @override
  String get connectCopy => 'Kodu kopyala';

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
  String get connectRegenerate => 'Yeni kod oluştur';

  @override
  String get connectRegenerated =>
      'Yeni kodun hazır. Öncekiyle artık katılınamaz.';

  @override
  String get connectCancelInvite => 'Daveti iptal et';

  @override
  String get connectCancelTitle => 'Davet iptal edilsin mi?';

  @override
  String get connectCancelBody =>
      'Bu kodla artık kimse katılamaz. İstediğin zaman yeni bir kod oluşturabilirsin.';

  @override
  String get connectCancelKeep => 'Kalsın';

  @override
  String get connectCancelled => 'Davet iptal edildi.';

  @override
  String get connectNoInvite => 'Şu an açık bir davetin yok.';

  @override
  String get connectCreate => 'Davet kodu oluştur';

  @override
  String get connectViewInvite => 'Daveti gör';

  @override
  String get connectCodeFieldLabel => 'Davet kodu';

  @override
  String connectInvitedYou(String name) {
    return '$name sana bir soru bıraktı.';
  }

  @override
  String get connectInvitedYouAnonymous => 'Sana bir soru bırakıldı.';

  @override
  String get connectJoinBody =>
      'Sen de cevaplayınca ikinizin cevabı birlikte açılacak. Sonra her gün yeni bir soru sizi bekler.';

  @override
  String get connectJoin => 'Katıl';

  @override
  String get connectOtherCode => 'Başka bir kod gir';

  @override
  String get joinProblemInvalidTitle => 'Bu davet artık geçerli değil.';

  @override
  String get joinProblemInvalidBody => 'Yeni bir kod isteyebilirsin.';

  @override
  String get joinProblemMalformedTitle => 'Bu bir davet kodu değil.';

  @override
  String get joinProblemMalformedBody =>
      'Kodlar 8 karakterdir; 0, O, 1 ve I harflerini içermez. Kodu bir kez daha kontrol eder misin?';

  @override
  String get joinProblemExpiredTitle => 'Bu davetin süresi dolmuş.';

  @override
  String get joinAskNewCode => 'Partnerinden yeni bir kod isteyebilirsin.';

  @override
  String get joinProblemOwnTitle => 'Bu senin davetin.';

  @override
  String get joinProblemOwnBody =>
      'Bu kodu partnerine gönder, o katıldığında bağlanacaksınız.';

  @override
  String get joinProblemOwnAction => 'Davetimi göster';

  @override
  String get joinProblemConnectedTitle => 'Zaten bir partnerle bağlısın.';

  @override
  String get joinProblemConnectedBody =>
      'Yeni bir davete katılmak için önce Ayarlar\'dan mevcut bağlantını sonlandırman gerekir.';

  @override
  String get joinProblemUnavailableTitle => 'Bu kod başka bir çifte ait.';

  @override
  String get joinProblemRateLimitedTitle => 'Biraz ara verelim.';

  @override
  String get joinProblemRateLimitedBody =>
      'Kısa sürede çok sayıda kod denendi. Biraz sonra yeniden deneyebilirsin.';

  @override
  String get joinProblemOfflineTitle => 'Bağlantı yok.';

  @override
  String get joinProblemOfflineBody => 'İnternete bağlanınca tekrar dene.';

  @override
  String get joinBackToToday => 'Bugün\'e dön';

  @override
  String get joinSignedOutTitle => 'Bir davetle geldin.';

  @override
  String get joinSignedOutBody =>
      'Önce giriş yap. Ardından kimin davet ettiğini görüp tek dokunuşla katılabilirsin.';

  @override
  String get joinSignIn => 'Giriş yap';

  @override
  String get joinChecking => 'Davet kontrol ediliyor';

  @override
  String get connectedTitle => 'Bağlandınız.';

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
  String get connectedRestoredTitle => 'Eski alanınız geri geldi.';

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
  String get todaySoloCopy =>
      'Cevabın saklanacak. Partnerin katılınca birlikte açacaksınız.';

  @override
  String get todaySoloAnsweredCopy =>
      'Cevabın saklandı. Partnerin katılınca birlikte açacaksınız.';

  @override
  String todayNeitherCopy(String name) {
    return '$name cevaplayana kadar cevabın gizli kalır.';
  }

  @override
  String todayYouAnsweredCopy(String name) {
    return 'Cevabın hazır. $name cevaplayınca ikisi birlikte açılacak.';
  }

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name cevapladı. Seninki de gelince ikisi birlikte açılır.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name cevapladı. Cevabın ulaşınca ikisi birlikte açılacak.';
  }

  @override
  String get todayBothAnsweredCopy => 'İkiniz de cevapladınız.';

  @override
  String get todayReveal => 'Cevapları aç';

  @override
  String get todayRevealedCopy => 'Bir tepki bırak.';

  @override
  String get todayReact => 'Tepki bırak';

  @override
  String get todayReactedCopy =>
      'Bugünlük bu kadar. Yarın yeni bir soru gelecek.';

  @override
  String todayOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count açık soru',
      one: '1 açık soru',
    );
    return '$_temp0';
  }

  @override
  String get todayInvite => 'Partnerini davet et';

  @override
  String todayPredictLine(String name) {
    return 'Beklerken: $name ne yazdı, tahmin et.';
  }

  @override
  String todayPredictLineChoice(String name) {
    return 'Beklerken: $name ne seçti, tahmin et.';
  }

  @override
  String get todayPlayMore => 'Bir tur daha? Oyna';

  @override
  String get todayEmptyTitle => 'Bugünün sorusu yolda.';

  @override
  String get todayEmptyBody => 'Biraz sonra burada olacak.';

  @override
  String get answerSubmit => 'Gönder';

  @override
  String answerPrivacy(String name) {
    return '$name cevaplayana kadar cevabın gizli kalır.';
  }

  @override
  String get answerPrivacySolo =>
      'Cevabın, partnerin katılıp cevaplayana kadar gizli kalır.';

  @override
  String get answerTextHint => 'Aklından geçeni yaz…';

  @override
  String get answerWhoMe => 'Ben';

  @override
  String get answerEdit => 'Düzenle';

  @override
  String get answerSaveEdit => 'Kaydet';

  @override
  String get answerEditingEyebrow => 'Düzenleniyor';

  @override
  String get answerDiscardTitle => 'Değişiklikler silinsin mi?';

  @override
  String get answerDiscardBody =>
      'Düzenlediğin hâli kaydedilmeyecek; önceki cevabın aynen kalır.';

  @override
  String get answerDiscardConfirm => 'Değişiklikleri sil';

  @override
  String get answerYours => 'Cevabın';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String predictionCta(String name) {
    return '$name ne yazdı, tahmin et';
  }

  @override
  String predictionCtaChoice(String name) {
    return '$name ne seçti, tahmin et';
  }

  @override
  String get predictionEyebrow => 'Tahmin';

  @override
  String predictionLead(String name) {
    return 'Sence $name bu soruya ne cevap verdi?';
  }

  @override
  String get predictionHint => 'Tahminin…';

  @override
  String get predictionSave => 'Tahmini kaydet';

  @override
  String get predictionPrivacy => 'Tahminin, cevaplarla birlikte açılır.';

  @override
  String get predictionYours => 'Tahminin';

  @override
  String get predictionSectionTitle => 'Tahminler';

  @override
  String predictionYourGuessAbout(String name) {
    return '$name için tahminin';
  }

  @override
  String predictionTheirGuess(String name) {
    return '$name senin için tahmin etti';
  }

  @override
  String get predictionHit => 'Bildin';

  @override
  String get predictionClose => 'Çok yakın';

  @override
  String get predictionMiss => 'Sürpriz';

  @override
  String get predictionMissNote => 'Yeni bir şey öğrendin.';

  @override
  String get predictionPartnerHit => 'Bildi';

  @override
  String predictionPartnerMissNote(String name) {
    return '$name yeni bir şey öğrendi.';
  }

  @override
  String predictionPendingJudge(String name) {
    return '$name değerlendirecek';
  }

  @override
  String get predictionJudgeQuestion => 'Ne kadar yakın?';

  @override
  String get predictionJudgeExact => 'Tam isabet';

  @override
  String get predictionJudgeClose => 'Yakın';

  @override
  String get predictionJudgeMiss => 'Değil';

  @override
  String get predictionSimilarityLabel => 'Otomatik karşılaştırma · yaklaşık';

  @override
  String get predictionSimilarityHigh => 'Benzer görünüyor';

  @override
  String get predictionSimilarityMid => 'Kısmen benzer';

  @override
  String get predictionSimilarityLow => 'Farklı görünüyor';

  @override
  String get revealAddNote => 'Not ekle';

  @override
  String get revealEditNote => 'Notu düzenle';

  @override
  String get revealNoteTitle => 'Bir not bırak';

  @override
  String get revealNoteHint => 'Kısa bir not…';

  @override
  String get revealNoteSave => 'Notu kaydet';

  @override
  String get revealNoteRemove => 'Notu kaldır';

  @override
  String get revealNoteLabel => 'Not';

  @override
  String get revealClosingPast => 'Bu soru da tamam.';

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
  String get todayViewAnswers => 'Cevaplara bak';

  @override
  String quoted(String text) {
    return '“$text”';
  }

  @override
  String get playTitle => 'Birlikte oynayın';

  @override
  String get playLead =>
      'Kısa turlar, büyük keşifler. Önce ikiniz de oynarsınız, sonra cevaplar birlikte açılır.';

  @override
  String get playSoloTitle => 'Oyunlar ikiniz için.';

  @override
  String get playSoloMessage =>
      'Partnerin katılınca birlikte oynayabilir, birbirinizi ne kadar tanıdığınızı görebilirsiniz.';

  @override
  String get playSoloAction => 'Partnerini davet et';

  @override
  String get playFeaturedEyebrow => 'Öne çıkan oyun';

  @override
  String get playStart => 'Oyna';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String get playOtherGames => 'Diğer oyunlar';

  @override
  String get playInProgress => 'Devam eden turlar';

  @override
  String playYourTurn(int done, int total) {
    return 'Sıra sende · $done/$total';
  }

  @override
  String playPartnerTurn(int done, int total, String name) {
    return '$name oynuyor · $done/$total';
  }

  @override
  String get playResultsReady => 'Sonuçlar hazır';

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String get playTogetherTitle => 'Birlikte yapın';

  @override
  String get playDateIdeasRow => 'Buluşma fikirleri';

  @override
  String playDateIdeasCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fikir',
    );
    return '$_temp0';
  }

  @override
  String playFreeNote(int count) {
    return 'Ücretsiz planda günde $count tur oynayabilirsiniz.';
  }

  @override
  String get playLoadErrorTitle => 'Oyunlar yüklenemedi.';

  @override
  String get playModePredict => 'Tahmin';

  @override
  String get playModeMatch => 'Eşleşme';

  @override
  String get playModeWho => 'Hangimiz';

  @override
  String get gamePackTitle => 'Konu';

  @override
  String get gamePackMixed => 'Karışık';

  @override
  String get gamePackMixedDetail => 'Açık konuların hepsinden sorular.';

  @override
  String gamePackQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String get gamePackLockedHint => 'Atcha+ ile açılır';

  @override
  String get gameStart => 'Başla';

  @override
  String gameHowPredict(String name) {
    return 'Her soruda önce kendin için cevapla, sonra $name ne der, tahmin et. İkiniz de bitirince sonuçlar açılır.';
  }

  @override
  String get gameHowMatch =>
      'İkiniz de seçin; ikiniz de bitirince aynı şeyi seçip seçmediğinizi görün.';

  @override
  String get gameHowWho =>
      'Her soruda ikinizden birini seçin. Bakalım aynı kişiyi gösterecek misiniz?';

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
  String get sessionYouStep => 'Sen';

  @override
  String sessionGuessStep(String name) {
    return 'Sence $name ne der?';
  }

  @override
  String get sessionNext => 'Devam';

  @override
  String get sessionSend => 'Gönder';

  @override
  String get sessionPrivacy =>
      'Cevapların, iki taraf da bitirene kadar gizli kalır.';

  @override
  String get sessionWaitingTitle => 'Senin turun tamam.';

  @override
  String sessionWaitingBody(String name) {
    return 'Sıra $name tarafında. O da oynayınca sonuçlar ikiniz için birlikte açılacak.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Oyna\'ya dön';

  @override
  String get sessionSending => 'Gönderiliyor';

  @override
  String get sessionQueued => 'Bağlantı gelince gönderilecek';

  @override
  String get sessionResultsEyebrow => 'Sonuçlar';

  @override
  String sessionTogether(String score, int total) {
    return 'Birlikte $score/$total';
  }

  @override
  String sessionDiscoveries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni şey öğrendiniz.',
      one: '1 yeni şey öğrendiniz.',
      zero: 'Bu turda sürpriz yok.',
    );
    return '$_temp0';
  }

  @override
  String sessionPartnerKnewYou(String score, int total, String name) {
    return '$name seni $score/$total bildi';
  }

  @override
  String sessionYouKnewPartner(String score, int total) {
    return 'Sen onu $score/$total bildin';
  }

  @override
  String sessionPendingJudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tahmin değerlendirilmeyi bekliyor.',
      one: '1 tahmin değerlendirilmeyi bekliyor.',
    );
    return '$_temp0';
  }

  @override
  String sessionSameHeadline(int same, int total) {
    return '$total sorunun $same tanesinde aynı şeyi seçtiniz.';
  }

  @override
  String sessionSameWhoHeadline(int same, int total) {
    return '$total sorunun $same tanesinde aynı kişiyi gösterdiniz.';
  }

  @override
  String sessionDifferentNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Farklı düşündüğünüz $count soru konuşmaya değer.',
      zero: 'Hepsinde aynı düşündünüz.',
    );
    return '$_temp0';
  }

  @override
  String get sessionItemSame => 'Aynı';

  @override
  String get sessionItemDifferent => 'Farklı';

  @override
  String get sessionYourGuess => 'Senin tahminin';

  @override
  String sessionTheirGuess(String name) {
    return '$name tahmin etti';
  }

  @override
  String get sessionJudge => 'Değerlendir';

  @override
  String get sessionOpenItemHint => 'Cevapları ve tepkileri açar';

  @override
  String get sessionPlayAgain => 'Bir tur daha';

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
  String get ideasLead =>
      'Birlikte yapacak küçük şeyler. Yeri ve zamanı siz seçin.';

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
  String ideasLocked(int count) {
    return 'Atcha+ ile $count fikir daha';
  }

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
  String get timelineIdea => 'Fikir';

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
  String get datesLead =>
      'Yıldönümleri, doğum günleri ve sizin için anlamı olan her gün. Yaklaşanlar Biz\'in başında görünür.';

  @override
  String get datesAdd => 'Gün ekle';

  @override
  String get datesEmptyTitle => 'Henüz bir gün eklemediniz.';

  @override
  String get datesEmptyMessage =>
      'Doğum günlerini ya da ilk buluşmanızı ekleyin; yaklaşınca sakin bir hatırlatma görürsünüz.';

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
  String get usAddMemory => 'Anı ekle';

  @override
  String usHorizonImportant(String title, String distance) {
    return '$title · $distance';
  }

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
  String get premiumTitle => 'Birlikte daha fazlası.';

  @override
  String get premiumLead =>
      'Anılar ve Konuş hep ücretsiz. Atcha+ Bugün\'ün üç deneyimini ve Keşfet\'in tamamını ikinize birden açar.';

  @override
  String get premiumBenefitPacks =>
      'Tüm konular: Para, Aile, Gelecek, Kıskançlık, Evlilik ve fazlası';

  @override
  String get premiumBenefitRounds => 'Günde ikiden fazla oyun turu';

  @override
  String get premiumBenefitPhotos => '50 fotoğraf sınırı olmadan anılar';

  @override
  String get premiumBenefitIdeas => 'Tüm buluşma fikirleri';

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
  String get premiumActiveTitle => 'Atcha+ açık.';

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
  String get settingsSectionYou => 'Siz';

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
  String get settingsSectionPartner => 'Partner';

  @override
  String settingsConnectedWith(String name) {
    return '$name ile bağlısınız';
  }

  @override
  String settingsConnectedSince(String date) {
    return '$date tarihinden beri';
  }

  @override
  String get settingsInvite => 'Partnerini davet et';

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
  String get settingsSectionQuestions => 'Sorular';

  @override
  String get settingsFlirty => 'Flörtöz sorular';

  @override
  String get settingsFlirtyOff =>
      'Kapattın. Açarsan flörtöz sorular yeniden gelir.';

  @override
  String get settingsFlirtyMine =>
      'Senin tarafın açık. Flörtöz sorular ikinizde de açıkken gelir.';

  @override
  String get settingsFlirtyMutual => 'Açık. Arada bir flörtöz sorular gelir.';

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
  String get settingsNotifDaily => 'Günün sorusu';

  @override
  String get settingsNotifPartner => 'Partner cevapları';

  @override
  String get settingsNotifPartnerDetail =>
      'Cevapladığında, cevaplar açılabildiğinde, oyun sırası geldiğinde.';

  @override
  String get settingsNotifMilestones => 'Önemli günler';

  @override
  String get settingsNotifReminder => 'Günlük hatırlatmalar';

  @override
  String get settingsNotifReminderDetail =>
      'Seçtiğin saatte bir kez; sabah ya da öğle seçersen akşam bir kez daha. Günde en fazla iki hatırlatma, cevaplayınca ya da partnerin cevaplayınca hiç.';

  @override
  String get settingsSectionPremium => 'Atcha+';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Açık';

  @override
  String get settingsSectionData => 'Gizlilik ve veriler';

  @override
  String get settingsExport => 'Verilerimi indir';

  @override
  String get settingsExportDetail =>
      'Cevaplar, anılar, önemli günler ve 7 gün geçerli fotoğraf bağlantıları (JSON).';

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
  String get settingsDeleteAccount => 'Hesabımı sil';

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
      'Partnerin cevapladığında, yazdığında ve günün sorusu hazır olduğunda. Günde en fazla iki hatırlatma; Ayarlar\'dan istediğin zaman değiştirebilirsin.';

  @override
  String get pushPromptAllow => 'Bildirimleri aç';

  @override
  String get pushPromptLater => 'Şimdi değil';

  @override
  String get sessionResultsJudging => 'Tahminler açıldı.';

  @override
  String get commonSeeAll => 'Tümü';

  @override
  String get faceQuestion => 'Günün sorusu';

  @override
  String get faceWouldYouRather => 'Hangisi?';

  @override
  String get faceCheckIn => 'Nasılsın?';

  @override
  String get facePrediction => 'Tahmin günü';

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
  String get faceActionPredict => 'Başla';

  @override
  String get faceActionChallenge => 'Yaptım, yazayım';

  @override
  String get faceActionMemory => 'Anlat';

  @override
  String get faceOr => 'ya da';

  @override
  String get faceChallengeThen => 'Sonra yaz';

  @override
  String get faceConversationHint => 'Önce yazın, sonra yüz yüze konuşun.';

  @override
  String get faceStepYou => 'Kendin için cevapla';

  @override
  String faceStepPartner(String name) {
    return '$name ne seçer, tahmin et';
  }

  @override
  String faceStepPartnerText(String name) {
    return '$name ne yazar, tahmin et';
  }

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Günaydın';

  @override
  String get todayGreetingDay => 'İyi günler';

  @override
  String get todayGreetingEvening => 'İyi akşamlar';

  @override
  String get todayGreetingNight => 'İyi geceler';

  @override
  String get presenceNeither => 'İkinizi de bekliyor';

  @override
  String presencePartnerAnswered(String name) {
    return '$name cevapladı, sıra sende';
  }

  @override
  String presenceYouAnswered(String name) {
    return '$name cevaplayınca ikisi birlikte açılır';
  }

  @override
  String get presenceAlmost => 'Cevabın yolda; ulaşınca ikisi birlikte açılır';

  @override
  String get presenceBoth => 'İkiniz de cevapladınız. Birlikte açın.';

  @override
  String get presenceRevealed => 'Cevaplar açıldı. Bir tepki bırak.';

  @override
  String get presenceSolo => 'Partnerin katılınca birlikte açacaksınız';

  @override
  String get presenceSoloSealed =>
      'Mühürlü; partnerin katılınca birlikte açacaksınız';

  @override
  String get sealedYours => 'Cevabın mühürlendi';

  @override
  String sealedTheirs(String name) {
    return '$name cevabını mühürledi';
  }

  @override
  String get voicesSame => 'Aynı şeyi seçtiniz';

  @override
  String get voicesDiffer => 'Farklı seçtiniz';

  @override
  String get revealSave => 'Kaydet';

  @override
  String get revealSaved => 'Kaydedildi';

  @override
  String get talkTitle => 'Bunu konuşun';

  @override
  String get talkHint => 'Bu akşam, yazmadan: biriniz sorsun, diğeri anlatsın.';

  @override
  String faceGuessText(String name) {
    return 'Tahmin et: $name ne yazdı?';
  }

  @override
  String faceGuessChoice(String name) {
    return 'Tahmin et: $name ne seçti?';
  }

  @override
  String get roundOr => 'ya da';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name henüz başlamadı';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name bitirdi, seni bekliyor';
  }

  @override
  String get roundStepYou => 'Senin cevabın';

  @override
  String get roundStepYouShort => 'Sen';

  @override
  String roundStepGuess(String name) {
    return 'Sence $name ne dedi?';
  }

  @override
  String roundStepSemantics(int index, int total) {
    return '$total adımdan $index. adım';
  }

  @override
  String get roundTotHint => 'Dokun ya da kaydır; seçince sıradakine geçer';

  @override
  String get roundTotHintButton => 'Birine dokun, sonra gönder';

  @override
  String get roundWhoHint => 'İkinizden birini seç';

  @override
  String get roundFlagAsk => 'Sence bu hangisi?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Senaryo $index';
  }

  @override
  String get roundScenarioYou => 'Sen ne yapardın?';

  @override
  String roundScenarioGuess(String name) {
    return 'Peki $name ne yapardı?';
  }

  @override
  String get roundYourPath => 'Senin seçimin';

  @override
  String roundGuessFirst(String name) {
    return 'Önce tahmin: $name ne der?';
  }

  @override
  String get roundGuessNowYou => 'Şimdi sıra sende';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cevabın mühürlendi',
      one: '1 cevabın mühürlendi',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'İkiniz de bitirince birlikte açılacak.';

  @override
  String deckCardOf(int index, int total) {
    return 'Kart $index/$total';
  }

  @override
  String get deckSealedHint => 'İkiniz de cevapladınız. Açmak için dokun.';

  @override
  String get deckOpen => 'Kartı aç';

  @override
  String get deckNext => 'Sonraki kart';

  @override
  String get deckToSummary => 'Neler keşfettik?';

  @override
  String get deckPrevious => 'Önceki kart';

  @override
  String get deckSame => 'Aynı şeyi seçtiniz';

  @override
  String get deckDifferent => 'Farklı seçtiniz';

  @override
  String get deckWhoSame => 'Aynı kişi';

  @override
  String get deckWhoDifferent => 'Farklı kişiler';

  @override
  String get deckYourVerdict => 'Senin kararın';

  @override
  String deckJudgeAsk(String name) {
    return '$name seni ne kadar bildi?';
  }

  @override
  String get deckJudgeHit => 'Bildi';

  @override
  String get deckJudgeClose => 'Çok yakın';

  @override
  String get deckJudgeMiss => 'Bilemedi';

  @override
  String get deckSaveFailed => 'Kaydedilemedi. Bir daha dene.';

  @override
  String get deckLeaveNote => 'Not bırak';

  @override
  String get deckSummaryEyebrow => 'Bu turda';

  @override
  String get deckLearnedTitle => 'Öğrendikleriniz';

  @override
  String get deckTalkTitle => 'Konuşmaya değer';

  @override
  String deckLearnedAbout(String name) {
    return '$name hakkında';
  }

  @override
  String deckLearnedAboutYou(String name) {
    return '$name senin hakkında öğrendi';
  }

  @override
  String get deckTalkAbout => 'Farklı düşündüğünüz yer';

  @override
  String get deckNothingNew => 'Bu tur birbirinizi ezbere bildiniz.';

  @override
  String get scalePickHint => 'Kendine en yakın yeri seç';

  @override
  String get scaleMiddle => 'Tam ortada';

  @override
  String get answerSeal => 'Mühürle ve gönder';

  @override
  String get answerNextGuess => 'Devam: tahminin';

  @override
  String get answerSkipGuess => 'Tahmin etmeden gönder';

  @override
  String answerStepOf(int step, int total) {
    return '$step / $total';
  }

  @override
  String guessTitleChoice(String name) {
    return 'Sence $name ne seçti?';
  }

  @override
  String guessTitleText(String name) {
    return 'Sence $name ne yazdı?';
  }

  @override
  String get guessSeal => 'Tahmini mühürle';

  @override
  String get guessPrivacy =>
      'Tahminin de mühürlenir; cevaplar açılınca birlikte görürsünüz.';

  @override
  String get lockedYourCopy => 'Senin cevabın';

  @override
  String get lockedYourGuess => 'Tahminin';

  @override
  String get readyMoment => 'İki zarf da hazır.';

  @override
  String get readyLead =>
      'İkiniz de cevapladınız. Birlikte açın; yan yanaysanız aynı anda.';

  @override
  String reactionYouSaid(String reaction) {
    return 'Sen: $reaction';
  }

  @override
  String get todaySeeAll => 'Notlar ve tahminlerle birlikte aç';

  @override
  String get todayAlsoTitle => 'Bugün ayrıca';

  @override
  String get todayModuleGame => 'Yarım kalan tur';

  @override
  String todayModuleGameWaiting(String name) {
    return '$name seni bekliyor';
  }

  @override
  String todayModuleGameProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get todayModuleDate => 'Yaklaşan gün';

  @override
  String get todayModuleDateToday => 'Bugün';

  @override
  String get todayModuleDateTomorrow => 'Yarın';

  @override
  String todayModuleDateDays(int days) {
    return '$days gün kaldı';
  }

  @override
  String get todayModuleDateUnit => 'gün';

  @override
  String get todayModuleMemory => 'Son anınız';

  @override
  String get todayModuleGuide => 'Birlikte deneyin';

  @override
  String todayModuleGuideMinutes(int minutes) {
    return 'Yolculuk · $minutes dk';
  }

  @override
  String get todayModuleAsk => 'Sizin sorunuz';

  @override
  String get todayModuleAskPremium => 'Atcha+';

  @override
  String get askTitle => 'Kendi sorunu sor';

  @override
  String todayModuleAskBody(String name) {
    return '$name için bir soru yaz; ikiniz de cevaplayınca açılır.';
  }

  @override
  String get introHowTitle => 'Nasıl oynanır';

  @override
  String introWithPartner(String name) {
    return '$name ile birlikte';
  }

  @override
  String get introPredict1 => 'Her soruda önce kendi cevabını ver.';

  @override
  String introPredict2(String name) {
    return 'Sonra $name ne der, tahmin et.';
  }

  @override
  String introGuess1(String name) {
    return 'Önce tahmin et: $name ne der?';
  }

  @override
  String get introGuess2 => 'Sonra kendi cevabını ver.';

  @override
  String get introWyr1 => 'Her soruda iki seçenekten birini seç.';

  @override
  String get introSecret => 'Seçimin gizli kalır; sıra partnerine geçer.';

  @override
  String get introTot1 => 'Hızlı tur: dokun ya da kaydır, sıradakine geçer.';

  @override
  String get introTot2 => 'Düşünme, içinden geleni seç.';

  @override
  String get introWho1 => 'Her soruda ikinizden birini göster.';

  @override
  String get introWho2 => 'Bakalım aynı kişiyi gösterecek misiniz?';

  @override
  String get introFlags1 => 'Her durumu oku.';

  @override
  String get introFlags2 => 'Kırmızı mı, yeşil mi? Bayrağını dik.';

  @override
  String get introReveal => 'İkiniz de bitirince kartları birlikte açın.';

  @override
  String get gamePackMixedShort => 'Hepsinden biraz';

  @override
  String get introStepYouAnswer => 'Sen cevapla';

  @override
  String get introStepYouPick => 'Sen seç';

  @override
  String get introStepThenYou => 'Sonra sen';

  @override
  String get introStepGuessThem => 'Onu tahmin et';

  @override
  String get introStepGuessFirst => 'Önce tahmin';

  @override
  String introStepThenPartner(String name) {
    return 'Sonra $name';
  }

  @override
  String get introStepReveal => 'Birlikte açın';

  @override
  String get askLead =>
      'Aklındaki soruyu yaz. İkiniz de cevapladıktan sonra birlikte açın.';

  @override
  String get askPrompt => 'Sorun';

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
  String get todayTogetherTitle => 'Biraz daha biz';

  @override
  String get todayAskDetail => 'Bu kez soru senden gelsin.';

  @override
  String get todaySavedDetail => 'Dönüp okumak istediğiniz cevaplar.';

  @override
  String gameHowGuessFirst(String partner) {
    return 'Önce $partner ne der, tahmin et. Sonra kendi cevabını ver. İkiniz de bitirince cevaplar birlikte açılır.';
  }

  @override
  String get playHubYourTurnTitle => 'Sıra sende';

  @override
  String get playHubYourTurnSubtitle => 'Seni bekleyen turlar ve yolculuklar';

  @override
  String get playHubKindRound => 'Tur';

  @override
  String get playHubKindGuide => 'Yolculuk';

  @override
  String get playHubGamesTitle => 'Oyunlar';

  @override
  String get playHubGamesSubtitle => 'Yedi ayrı oyun, aynı merak';

  @override
  String get playHubThemesTitle => 'Konular';

  @override
  String get playHubThemesSubtitle =>
      'İsteğe bağlı: bir konu seçin, istediğiniz oyunla oynayın';

  @override
  String get playHubGuidesTitle => 'Yolculuklar';

  @override
  String get playHubGuidesSubtitle => 'Acele etmeden, adım adım birlikte';

  @override
  String get playHubIdeasSubtitle => 'Birlikte yapacak küçük şeyler';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count fikir',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Kendi sorunu sor';

  @override
  String get playHubAskBody =>
      'Aklındaki soruyu yaz. İkiniz de cevaplayınca birlikte açılır.';

  @override
  String get playHubSoloEyebrow => 'Önce davet';

  @override
  String playHubGameItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String playHubThemeMeta(String tone, int count) {
    return '$tone · $count soru';
  }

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
  String guideMinutes(int count) {
    return '$count dk';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adım',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Tamamladınız';

  @override
  String get guideInProgressBadge => 'Devam ediyor';

  @override
  String get guidesTitle => 'Yolculuklar';

  @override
  String get guidesLead =>
      'Birlikte, acele etmeden yapılan kısa sohbetler ve küçük ritüeller. Her biri 5–15 dakika.';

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
  String get guideStepTogether => 'Birlikte yapın';

  @override
  String get guideStepAnswer => 'İkiniz de cevaplayın';

  @override
  String get guideStepAnswerHint => 'Cevaplar ikiniz de yazınca açılır.';

  @override
  String get guideStart => 'Yolculuğa başla';

  @override
  String get guideContinue => 'Devam et';

  @override
  String get guideUnlock => 'Atcha+ ile aç';

  @override
  String get guideLockedNote =>
      'Yolculuklar Atcha+ ile açılıyor: teşekkür etmekten tartışma sonrasına, hepsi.';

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
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Adım $index / $total';
  }

  @override
  String get guideReadEyebrow => 'Okuyun';

  @override
  String get guideTogetherEyebrow => 'Birlikte';

  @override
  String get guideAnswerEyebrow => 'Sadece senin cevabın';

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
  String get guideSealedTitle => 'Cevabın mühürlendi.';

  @override
  String guideSealedBody(String name) {
    return '$name cevaplayınca ikiniz de görürsünüz. Bu arada devam edebilirsin.';
  }

  @override
  String get guideReadyTitle => 'İkiniz de cevapladınız.';

  @override
  String get guideReadyBody => 'Hazır olunca cevapları birlikte açın.';

  @override
  String get guideReveal => 'Cevapları aç';

  @override
  String get guideSave => 'Kaydet';

  @override
  String get guideSaved => 'Kaydedildi';

  @override
  String get guideDoneTitle => 'Birlikte tamamladınız.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cevap birlikte açıldı. Kaydettikleriniz Biz\'de sizi bekliyor.',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Senin kısmın tamam.';

  @override
  String guideWaitingBody(String name) {
    return '$name bitirince cevaplar ikiniz için açılır.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Oyna\'ya dön';

  @override
  String get guideAnswersTitle => 'Cevaplarınız';

  @override
  String get themesTitle => 'Konular';

  @override
  String get themesLead =>
      'Bir konu seçin; oyunlarla ve yolculuklarla biraz daha yakından bakın.';

  @override
  String get themesLoadErrorTitle => 'Konular yüklenemedi.';

  @override
  String get themeToneLightTitle => 'Hafif ve eğlenceli';

  @override
  String get themeToneDeepTitle => 'Derin sohbetler';

  @override
  String get themeToneFlirtyTitle => 'Sadece ikiniz';

  @override
  String themeQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String get themePlayAsTitle => 'Bu konuyu şöyle oynayın';

  @override
  String get themeFullRound => 'Tam tur';

  @override
  String get themeShortRound => 'Kısa tur';

  @override
  String get themeGuidesTitle => 'Bu konunun yolculukları';

  @override
  String get themeLockedTitle => 'Bu konu Atcha+\'ta.';

  @override
  String get themeLockedBody =>
      'Atcha+ ile tüm konular, oyunlar ve yolculuklar ikinize açılır.';

  @override
  String get themeNotFoundTitle => 'Bu konu artık yok.';

  @override
  String get gameHowTitle => 'Nasıl oynanır';

  @override
  String get gameHowPredict1 => 'Her soruda önce kendin için cevapla.';

  @override
  String gameHowPredict2(String name) {
    return 'Sonra $name ne der, tahmin et.';
  }

  @override
  String get gameHowPredict3 =>
      'İkiniz de bitirince tahminler birlikte açılır.';

  @override
  String get gameHowMatch1 => 'Her soruda seçimini yap.';

  @override
  String get gameHowMatch2 =>
      'Partnerin de kendi seçimini yapar, birbirinizi görmeden.';

  @override
  String get gameHowMatch3 => 'Bitince aynı şeyi seçip seçmediğinizi görün.';

  @override
  String get gameHowWho1 => 'Her soruda ikinizden birini seç.';

  @override
  String get gameHowWho2 => 'Partnerin de seçer, birbirinizi görmeden.';

  @override
  String get gameHowWho3 =>
      'Bitince aynı kişiyi gösterip göstermediğinizi görün.';

  @override
  String get gamePackPick => 'Bir konu seçin';

  @override
  String gameMeta(int questions, int packs) {
    return '$questions soru · $packs konu';
  }

  @override
  String gameFreeToday(int count) {
    return 'Oyunlar ve quizler Atcha+ ile açılır.';
  }

  @override
  String get gameLimitTitle => 'Bugünlük bu kadar.';

  @override
  String get ideasFeaturedEyebrow => 'Bu hafta için';

  @override
  String get ideasShortShelf => 'Kısa ve keyifli';

  @override
  String get ideasShortShelfSubtitle => 'Bir saatten kısa';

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
  String ideasMinutes(int count) {
    return '$count dk';
  }

  @override
  String ideasHours(int count) {
    return '$count sa';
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
  String get ideasDetailTags => 'Etiketler';

  @override
  String gameHowGuess1(String name) {
    return 'Her soruda önce $name ne der, tahmin et.';
  }

  @override
  String get gameHowGuess2 => 'Sonra kendi cevabını ver.';

  @override
  String get todayModuleGuideContinue => 'Yolculuk · kaldığınız yerden';

  @override
  String get todayModulePremium => 'Atcha+';

  @override
  String todayModuleYourTurn(int done, int total) {
    return 'Sıra sende · $done/$total';
  }

  @override
  String deckSaid(String name, String pick) {
    return '$name “$pick” dedi';
  }

  @override
  String get todayModuleDateUnitLeft => 'gün kaldı';

  @override
  String askFor(String name) {
    return '$name için';
  }

  @override
  String get askFormatLabel => 'Nasıl cevaplasınız?';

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
  String get askSoloLead =>
      'Partnerin katılınca sorular ikinizin arasında gidip gelir.';

  @override
  String get memoriesTitle => 'Geçmişiniz';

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
  String get memoriesOnlyYou => 'Sadece ikinize görünür';

  @override
  String get memoriesAdd => 'Anı ekle';

  @override
  String get memoriesEmptyTitle => 'İlk anınızı birlikte saklayın.';

  @override
  String get memoriesEmptyBody =>
      'Bir fotoğraf, birkaç satır, küçük bir gün. Buraya koyduğunuz her şey yalnızca ikinize görünür.';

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
  String usSinceDate(String date) {
    return '$date tarihinden beri';
  }

  @override
  String get usStoryStartsToday => 'Hikâyeniz bugün başlıyor';

  @override
  String get usUpcomingTitle => 'Yaklaşan';

  @override
  String get usDatesEmptyTitle => 'Unutulmaması gereken günler';

  @override
  String get usDatesEmptyBody =>
      'Doğum günlerini, yıldönümünüzü ve size özel günleri ekleyin. Yaklaştıklarında burada belirsinler.';

  @override
  String get usDatesEmptyAction => 'Tarih ekle';

  @override
  String get usDateAdd => 'Yeni tarih';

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
  String get usMemoriesTitle => 'Anılar';

  @override
  String get usMemoriesEmptyTitle => 'İlk anınız burada duracak';

  @override
  String get usMemoriesEmptyBody =>
      'Bir fotoğraf, bir yer, bir cümle. Biriktirdikleriniz yalnızca ikinize görünür.';

  @override
  String get usMemoriesSoloBody =>
      'Şimdiden başlayabilirsin. Partnerin katıldığında anıların ortak alanınıza taşınır.';

  @override
  String get usMemoryNoPhoto => 'Fotoğrafsız anı';

  @override
  String get usInsightsTitle => 'Sizden notlar';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'soruyu birlikte cevapladınız',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Birkaç soru daha cevapladığınızda burada sizi anlatan küçük notlar belirecek.';

  @override
  String get usSavedEmptyTitle => 'Saklamak istediğiniz cevaplar';

  @override
  String get usSavedEmptyBody =>
      'Açtığınız bir cevapta yer imine dokunun; ikinizin cevabı burada birlikte kalır.';

  @override
  String get usStoryTitle => 'Hikâyemiz';

  @override
  String get usStorySubtitle => 'Birlikte yaptığınız her şey, gün gün.';

  @override
  String get timelineGuide => 'Yolculuk';

  @override
  String timelineGuideAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cevap',
    );
    return '$_temp0';
  }

  @override
  String get timelineAsk => 'Kendi sorunuz';

  @override
  String get timelineAskedByMe => 'Sen sordun';

  @override
  String timelineAskedByPartner(String name) {
    return '$name sordu';
  }

  @override
  String get timelineSaved => 'Kaydedildi';

  @override
  String get timelineSavedByMe => 'Sen sakladın';

  @override
  String timelineSavedByPartner(String name) {
    return '$name sakladı';
  }

  @override
  String get insightsTitle => 'Sizden notlar';

  @override
  String get insightsLead =>
      'Birlikte yaptıklarınızdan, olduğu gibi. Puan yok, yarış yok.';

  @override
  String insightsTotalAnswered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'soruyu birlikte cevapladınız',
    );
    return '$_temp0';
  }

  @override
  String insightsTotalGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'oyun bitirdiniz',
    );
    return '$_temp0';
  }

  @override
  String insightsTotalGuides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'yolculuk tamamladınız',
    );
    return '$_temp0';
  }

  @override
  String insightsTotalMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'anı biriktirdiniz',
    );
    return '$_temp0';
  }

  @override
  String insightsTotalPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fotoğraf eklediniz',
    );
    return '$_temp0';
  }

  @override
  String insightsTotalSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cevap sakladınız',
    );
    return '$_temp0';
  }

  @override
  String get insightsMonthTitle => 'Bu ay';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu ay $count gün ikiniz de cevap verdiniz.',
      zero: 'Bu ayın ilk ortak cevabı sizi bekliyor.',
    );
    return '$_temp0';
  }

  @override
  String insightsMonthDaySemantics(String date) {
    return '$date, ikiniz de cevapladınız';
  }

  @override
  String insightsMonthExtras(int games, int guides, int memories) {
    return '$games oyun · $guides yolculuk · $memories anı';
  }

  @override
  String get insightsThemesTitle => 'En çok konuştuklarınız';

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Bu ay en çok $pack hakkında konuştunuz.';
  }

  @override
  String insightsThemeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soru',
    );
    return '$_temp0';
  }

  @override
  String get insightsAlikeTitle => 'Benzer seçtikleriniz';

  @override
  String get insightsAlikeNote =>
      'Seçmeli sorularda aynı cevabı verdiğiniz yerler. Farklı seçimler de sohbetin ta kendisi.';

  @override
  String insightsAlikeLine(int same, int total) {
    return '$same/$total aynı seçim';
  }

  @override
  String get insightsAlikeSimilar => 'Çoğunlukla aynı';

  @override
  String get insightsAlikeMixed => 'Yarı yarıya';

  @override
  String get insightsAlikeSurprise => 'Çoğu zaman farklı';

  @override
  String get insightsAlikeWaiting =>
      'Benzer seçimler için birkaç seçmeli soru daha gerekiyor.';

  @override
  String get insightsLearnedTitle => 'Birbirinizden öğrendikleriniz';

  @override
  String insightsLearnedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yeni şey',
    );
    return '$_temp0';
  }

  @override
  String get insightsLearnedNote =>
      'Tutmayan tahminler ve “bunu bilmiyordum” dedikleriniz.';

  @override
  String get insightsLearnedFromPrediction => 'Tahmin tutmadı';

  @override
  String get insightsLearnedFromReaction => '“Bunu bilmiyordum”';

  @override
  String get insightsLearnedEmpty =>
      'Tahminler tutmadığında ya da “bunu bilmiyordum” dediğinizde burada birikecek.';

  @override
  String get insightsFirstTitle => 'Her şeyin başladığı soru';

  @override
  String get insightsSparseTitle => 'Notlarınız birikmeye başlıyor';

  @override
  String insightsSparseBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Şimdiye kadar $count soruyu birlikte cevapladınız. Birkaç tane daha cevapladığınızda burada sizi anlatan notlar belirecek.',
      zero: 'İlk sorunuzu birlikte cevapladığınızda burada sizi anlatan notlar belirmeye başlayacak.',
    );
    return '$_temp0';
  }

  @override
  String get insightsSparseAction => 'Bugünün sorusuna git';

  @override
  String get insightsErrorTitle => 'Notlarınız açılamadı';

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Birbiriniz hakkında $count yeni şey öğrendiniz.',
    );
    return '$_temp0';
  }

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
  String get welcomeStoryBody1 => 'Günde tek bir soru, yalnızca ikiniz için.';

  @override
  String get welcomeStoryTitle2 => 'Önce kendin cevapla.';

  @override
  String get welcomeStoryBody2 =>
      'Cevabın mühürlenir. Partnerin de yazana kadar kimse göremez.';

  @override
  String get welcomeStoryTitle3 => 'Sonra birlikte açın.';

  @override
  String get welcomeStoryBody3 =>
      'İkiniz de yazınca cevaplar aynı anda açılır. Gülün, şaşırın, konuşun.';

  @override
  String get welcomeStoryTitle4 => 'Hikâyeniz büyüsün.';

  @override
  String get welcomeStoryBody4 =>
      'Cevaplar, anılar ve önemli günler ikinize ait tek bir yerde birikir.';

  @override
  String welcomePage(int page, int total) {
    return 'Hikâye $page/$total';
  }

  @override
  String get onboardingNamePreview => 'Partnerin seni böyle görecek.';

  @override
  String get onboardingDateEmpty =>
      'Seçtiğinde kaç gündür birlikte olduğunuzu göstereceğiz.';

  @override
  String get onboardingDaysLabel => 'Birlikte';

  @override
  String get connectCodeHint => '8 karakter. Kodlarda 0, O, 1 ve I yok.';

  @override
  String connectCodeCount(int count, int total) {
    return '$count/$total';
  }

  @override
  String get connectWaitingFor => 'Partnerini bekliyoruz';

  @override
  String get lockedWaitEyebrow => 'Beklerken';

  @override
  String get lockedWaitPlayTitle => 'Birlikte bir oyun';

  @override
  String get lockedWaitPlayBody =>
      'Kısa bir tur başlat; sırası gelince o da oynar.';

  @override
  String get lockedWaitMemoryTitle => 'Bir anı ekle';

  @override
  String get lockedWaitMemoryBody =>
      'Bugünden bir fotoğraf ikinizin hikâyesinde kalsın.';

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
  String get premiumFeatThemes => 'Tüm konular';

  @override
  String get premiumFeatThemesDetail => 'Para, aile, gelecek ve fazlası';

  @override
  String get premiumFeatRounds => 'Sınırsız tur';

  @override
  String get premiumFeatRoundsDetail => 'Günde iki turla sınırlı değil';

  @override
  String get premiumFeatGuides => 'Birlikte keşif yolculukları';

  @override
  String get premiumFeatGuidesDetail => 'Önemli konular, adım adım';

  @override
  String get premiumFeatAsk => 'Kendi sorularınız';

  @override
  String get premiumFeatAskDetail => 'Birbirinize özel sorular sorun';

  @override
  String get premiumFeatIdeas => 'Tüm buluşma fikirleri';

  @override
  String get premiumFeatIdeasDetail => 'Evde, dışarıda ya da uzaktan';

  @override
  String get premiumFeatPhotos => 'Sınırsız anı fotoğrafı';

  @override
  String get premiumFeatPhotosDetail => '50 fotoğraf sınırı kalkar';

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
  String settingsHeaderDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gündür birlikte',
      zero: 'Hikâyeniz bugün başladı',
    );
    return '$_temp0';
  }

  @override
  String get settingsHeaderSolo => 'Partnerin henüz bağlanmadı';

  @override
  String get settingsHeaderEdit => 'Profilini düzenle';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you ve $partner';
  }

  @override
  String get settingsSectionRelationship => 'İlişkiniz';

  @override
  String get settingsSectionAccount => 'Hesap';

  @override
  String get settingsNotifSummaryOn => 'Açık';

  @override
  String get settingsNotifSummaryAsk => 'İzin bekliyor';

  @override
  String get settingsNotifSummaryDenied => 'Telefonda kapalı';

  @override
  String get settingsNotifSummaryUnavailable => 'Yok';

  @override
  String get settingsFlirtyExplain =>
      'Seçimin gizli kalır. Biriniz kapatırsa flörtöz sorular ikiniz için de durur.';

  @override
  String get settingsFlirtyYou => 'Sen';

  @override
  String get settingsFlirtyStateOn => 'Açık';

  @override
  String get settingsFlirtyStateOff => 'Kapalı';

  @override
  String get settingsFlirtyStateHidden => 'Gizli';

  @override
  String get settingsFlirtyTogether => 'Birlikte';

  @override
  String get settingsLicenses => 'Lisanslar ve teşekkürler';

  @override
  String get settingsLicensesDetail => 'Yazı tipleri, çizimler ve açık kaynak';

  @override
  String get settingsPremiumTeaser =>
      'Bugün\'ün üçü de, tüm oyunlar ve yolculuklar';

  @override
  String get settingsPremiumActiveDetail => 'İkiniz için açık';

  @override
  String get settingsPartnerLeftTitle => 'Ortak alanınız kapandı';

  @override
  String get settingsPartnerLeftBody =>
      'Bağlantı kaldırıldı. Aynı ikiniz 30 gün içinde yeniden bağlanırsanız her şey geri gelir.';

  @override
  String get settingsReconnect => 'Yeniden bağlan';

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
  String get notifLead =>
      'Yalnızca ikiniz için anlamlı olanlar. Gerisi sessiz kalır.';

  @override
  String get notifGrantedTitle => 'Bu telefonda açık';

  @override
  String get notifGrantedDetail => 'Hangilerinin geleceğini aşağıdan seç.';

  @override
  String get notifTypesTitle => 'Neler gelsin';

  @override
  String get notifDeniedNote =>
      'Telefonda izin verene kadar bu seçimler beklemede kalır.';

  @override
  String get pushPromptEyebrow => 'Cevaplar açıldı';

  @override
  String get connectedNextEyebrow => 'Şimdi sizi bekleyenler';

  @override
  String get connectedNextDaily => 'Bugünün sorusu ikinizi bekliyor';

  @override
  String get connectedNextPlay => 'Birlikte oynayacağınız oyunlar açıldı';

  @override
  String get connectedNextUs =>
      'Anılarınız ve önemli günleriniz Biz\'de birikecek';

  @override
  String get settingsSectionAppearance => 'Görünüm';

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
  String get settingsLegalDetail => 'atcha.app\'te açılır';

  @override
  String get connectedSharedSpace => 'Artık aynı alandasınız.';

  @override
  String get settingsHeaderNoDate => 'Başlangıç tarihinizi ekleyin';

  @override
  String get authServerFailed =>
      'Kodu şu anda gönderemedik. Birkaç dakika sonra tekrar dene.';

  @override
  String get todayMenuTitle => 'Bugün sizin için';

  @override
  String get todayMenuSubtitle =>
      'Her oyundan bugüne tek soru. Yarın yenileri gelir.';

  @override
  String get todayMenuSoloSubtitle =>
      'Partnerin katılınca her gün her oyundan bir soru burada olacak.';

  @override
  String get todayPickYourTurn => 'Sıra sende';

  @override
  String todayPickPartnerAnswered(String name) {
    return '$name cevapladı';
  }

  @override
  String todayPickWaiting(String name) {
    return '$name bekleniyor';
  }

  @override
  String get todayPickRevealed => 'Açıldı';

  @override
  String get todayPickNeedsPartner => 'Partnerin katılınca';

  @override
  String get todayGuideTitle => 'Bugünün yolculuğu';

  @override
  String todayGuideOptional(int minutes) {
    return 'Canınız isterse · $minutes dk';
  }

  @override
  String get gameStartMixed => 'Karışık başla';

  @override
  String gameStartWithTheme(String theme) {
    return 'Başla · $theme';
  }

  @override
  String get gameThemeOptional => 'Konu';

  @override
  String get gameThemeMixedNow => 'Karışık: açık konuların hepsinden sorular.';

  @override
  String gameThemeChosen(String theme) {
    return 'Seçilen konu: $theme';
  }

  @override
  String get gameThemeChoose => 'Konu seç';

  @override
  String get gameThemeHide => 'Gizle';

  @override
  String get playQuickStart => 'Hızlı başla';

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
  String get discussAnswerFirst =>
      'Önce sen cevapla. Sonra ikinizin cevabını ve konuşmanızı burada görürsün.';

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
  String discussSameCount(int same, int total) {
    return 'Aynı cevap: $same/$total';
  }

  @override
  String discussPartnerPending(String name) {
    return '$name henüz cevaplamadı';
  }

  @override
  String get discussPartnerPendingShort => 'bekleniyor';

  @override
  String get discussSame => 'Aynı şeyi seçtiniz';

  @override
  String get discussDifferent => 'Farklı seçtiniz';

  @override
  String get discussThreadEmpty => 'Henüz kimse yazmadı. İlk sözü sen söyle.';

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
  String get discussTitle => 'Konuş';

  @override
  String get discussSaved => 'Kaydedilenler';

  @override
  String get discussSubtitle =>
      'Birlikte cevapladıklarınız ve üzerine konuştuklarınız.';

  @override
  String get discussFilterAll => 'Tümü';

  @override
  String get discussFilterQuestions => 'Sorular';

  @override
  String get discussFilterQuizzes => 'Quiz';

  @override
  String get discussFilterGames => 'Oyunlar';

  @override
  String get discussEmptyTitle => 'Burada henüz bir şey yok';

  @override
  String get discussEmptyBody =>
      'Bugünün sorusunu cevaplayınca burada belirir; üzerine birlikte konuşabilirsiniz.';

  @override
  String get discussEmptyFilteredBody =>
      'Bu türden cevapladığınız bir şey henüz yok.';

  @override
  String discussMessageCount(int count) {
    return '$count mesaj';
  }

  @override
  String get todayTalk => 'Konuşmaya başla';

  @override
  String todayTalkWithCount(int count) {
    return 'Konuşma · $count';
  }

  @override
  String get todayQuizLabel => 'Bugünün Quiz\'i';

  @override
  String get todayGameLabel => 'Bugünün Oyunu';

  @override
  String todayRoundStart(int total) {
    return 'Başla · $total soru';
  }

  @override
  String todayRoundContinue(int done, int total) {
    return 'Devam et · $done/$total';
  }

  @override
  String todayRoundWaiting(String name) {
    return '$name bekleniyor';
  }

  @override
  String get todayRoundDone => 'Sonuçlar açık';

  @override
  String todayRoundDoneTalk(int count) {
    return 'Sonuçlar açık · $count mesaj';
  }

  @override
  String todayRoundTopic(String topic) {
    return 'Konu: $topic';
  }

  @override
  String get todayRoundNeedsPartner =>
      'Partnerin katılınca her gün bir quiz ve bir oyun burada sizi bekler.';

  @override
  String get todayRoundNone =>
      'Bugün için hazırlanamadı. Keşfet\'te başka şeyler var.';

  @override
  String get todayRoundsSoloLabel => 'Bugünün quiz\'i ve oyunu';

  @override
  String get introSideBySide =>
      'İkiniz de kendiniz için cevaplayın; sonunda yan yana görün.';

  @override
  String get exploreTitle => 'Keşfet';

  @override
  String get exploreSubtitle => 'Canınız ne isterse, birlikte keşfedin.';

  @override
  String get exploreQuizzesTitle => 'Quiz\'ler';

  @override
  String get exploreQuizzesSubtitle =>
      'Her biri beş soru. Sonunda cevaplarınızı yan yana görün.';

  @override
  String get exploreGamesTitle => 'Oyunlar';

  @override
  String get exploreGamesSubtitle =>
      'Beş hızlı seçim. Bakalım aynı tarafta mısınız?';

  @override
  String get bizMemoriesTitle => 'Anılarınız';

  @override
  String get bizMemoriesDetail =>
      'Fotoğraflarınız ve anılarınız, zaman tünelinde.';

  @override
  String get bizInsightsDetail =>
      'Birlikte neler biriktirdiniz, sakin bir bakış.';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'İkiniz için açık.';

  @override
  String get bizPremiumUpsell => 'Bugün\'ün üçü de, Keşfet\'in tamamı.';

  @override
  String get bizSettingsDetail => 'Profil, bildirimler, görünüm ve hesap.';

  @override
  String get todayQuestionLabel => 'Günün Sorusu';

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
  String get memoryConversation => 'Bu anı üzerine konuşun';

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
  String get messageComposerHint => 'Mesaj yaz…';

  @override
  String get todayIntimateGreeting => 'Bugün birbirinize biraz zaman ayırın.';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Küçük keşifler';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · İçinden geleni seç';
  }

  @override
  String todayQuizSteps(String order, int count) {
    return '$order · $count SORU';
  }

  @override
  String todayGameSteps(String order, int count) {
    return '$order · $count SEÇİM';
  }

  @override
  String todayProgress(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String todayProgressTogether(int count) {
    return '$count tanesini birlikte bitirdiniz';
  }

  @override
  String todayProgressSemantics(int done, int total, int together) {
    return 'Bugün $total etkinlikten $done tanesini tamamladın; $together tanesini birlikte bitirdiniz.';
  }

  @override
  String memoriesSuggestion(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      's0': 'Belki sabaha kadar konuştuğunuz o gece?',
      's1': 'Belki ona âşık olduğunu ilk hissettiğin gün?',
      's2': 'Belki birlikte en çok güldüğünüz akşam?',
      's3': 'Belki birlikte çıktığınız ilk yolculuk?',
      's4': 'Belki yağmura yakalandığınız o gün?',
      's5': 'Belki birlikte pişirdiğiniz ilk yemek?',
      's6': 'Belki bir şarkının artık sizin olduğu an?',
      'other': 'Belki yalnızca ikinizin bildiği bir yer?',
    });
    return '$_temp0';
  }

  @override
  String get settingsNotifReminderHour => 'Hatırlatma saati';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour.00';
  }

  @override
  String get waitingRoomTitle => 'Senin tarafın tamam';

  @override
  String waitingRoomBody(String name) {
    return '$name katılınca cevaplarınız birlikte açılacak. Bu arada:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Partnerin katılınca cevaplarınız birlikte açılacak. Bu arada:';

  @override
  String get waitingRoomAnswerFirst =>
      'Önce bugünün sorusuna kendi cevabını bırak; partnerin gelince ikinizinki birlikte açılır.';

  @override
  String get waitingRoomShare => 'Davetini paylaş';

  @override
  String get waitingRoomIdea => 'Bir buluşma fikri kaydet';

  @override
  String get waitingRoomDate => 'Başlangıç tarihinizi ya da özel bir günü ekle';

  @override
  String get dailySkip => 'Bu soruyu geç';

  @override
  String get dailySkipTitle => 'Bu soruyu geçelim mi?';

  @override
  String get dailySkipBody =>
      'Yerine yeni bir soru gelir; ikiniz de onu görürsünüz. Günde bir soru geçebilirsiniz.';

  @override
  String get dailySkipAnother => 'Başka bir soru göster';

  @override
  String get dailySkipNotForUs => 'Bize göre değil';

  @override
  String get dailySkipNotForUsDetail =>
      'Bu soru size bir daha gelmez; içerik ekibimiz de bunu görür.';

  @override
  String get failureAlreadyAnswered =>
      'Bu soruya cevap verildi, artık geçilemez.';

  @override
  String get failureSkipLimit =>
      'Bugün bir soruyu zaten geçtiniz. Yarın yeni bir soru gelecek.';

  @override
  String get failureNotToday =>
      'Bu soru artık bugünün sorusu değil. Sayfayı yenileyin.';

  @override
  String get failureQuestionChanged =>
      'Bugünün sorusu az önce değişti. Geri dönüp yeni soruya bakabilirsin.';

  @override
  String get whyTitle => 'Bu soru neden burada?';

  @override
  String whyConstructTitle(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'Merak',
      'self_disclosure': 'Kendini açmak',
      'responsiveness': 'Anlaşıldığını hissetmek',
      'capitalization': 'İyi haberi büyütmek',
      'appreciation': 'Takdir',
      'self_expansion': 'Birlikte yeni şeyler',
      'empathic_accuracy': 'Birbirini okumak',
      'repair': 'Onarım',
      'shared_meaning': 'Ortak anlam',
      'family_boundaries': 'Aile ve sınırlar',
      'play': 'Oyun',
      'sexual_communication': 'Yakınlık üzerine konuşmak',
      'other': 'Merak',
    });
    return '$_temp0';
  }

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
      'empathic_accuracy': 'Partnerinin ne diyeceğini tahmin edip sonra sormak. Amaç doğru bilmek değil, merak etmek.',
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
  String get whyNotClinical =>
      'Bu soru klinik bir test değildir; puan ya da sonuç üretmez.';

  @override
  String get whyTeam =>
      'Atcha içerik ekibi hazırladı. Henüz bir uzman incelemesinden geçmedi.';

  @override
  String whyReviewed(String name) {
    return 'İnceleyen: $name';
  }

  @override
  String get whyEvidence => 'Dayandığı araştırmalar';

  @override
  String get whyShows => 'Ne gösteriyor';

  @override
  String get whyLimits => 'Neyi göstermiyor';

  @override
  String get whyNoEvidence =>
      'Bu soruyu bir araştırmaya bağlamadık; amacı sohbet ve keyif.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'İyi haberi büyüt: en güzel kısmı neydi?',
      'validate': 'Çözmeden önce: ne anladığını bir cümleyle söyle.',
      'curiosity': 'Bunu neden seçtiğini merak ediyor musun?',
      'action': 'Bunu bu hafta küçük bir adıma çevirmek ister misiniz?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Seni anladım';

  @override
  String get microDidntKnow => 'Bunu bilmiyordum';

  @override
  String get microCurious => 'Daha çok merak ettim';

  @override
  String get microFeelsGood => 'İyi geldi';

  @override
  String get microSent => 'Sohbete gönderildi';

  @override
  String get settingsSafety => 'Destek ve güvenlik';

  @override
  String get settingsSafetyDetail =>
      'Acil durum hatları ve Atcha\'nın ne olmadığı';

  @override
  String get safetyLead =>
      'Atcha HS bir terapi ya da danışmanlık hizmeti değildir. Sorular sohbet başlatmak içindir; ilişkinizi puanlamaz, teşhis koymaz.';

  @override
  String get safetyHelpTitle => 'Kendini güvende hissetmiyorsan';

  @override
  String get safetyHelpBody =>
      'İlişkinde baskı, tehdit ya da şiddet yaşıyorsan yalnız değilsin. Bu ekranı açtığını partnerin görmez; hiçbir bildirim gitmez.';

  @override
  String get safety112 => '112 Acil Çağrı';

  @override
  String get safety112Detail => 'Hayati tehlike ya da şiddet anında';

  @override
  String get safetyAlo183 => 'ALO 183';

  @override
  String get safetyAlo183Detail =>
      'Aile, kadın, çocuk ve engelli sosyal destek hattı';

  @override
  String get safetyKades => 'KADES';

  @override
  String get safetyKadesDetail =>
      'Kadın Acil Destek uygulaması; uygulama mağazasında “KADES” olarak bulunur.';

  @override
  String get safetyCall => 'Ara';

  @override
  String get safetyProfessional =>
      'Sizi zorlayan konularda bir psikolog ya da çift danışmanıyla konuşmak iyi bir adım olabilir.';

  @override
  String get safetyQuickExit => 'Hızlı çık';

  @override
  String get premiumFreeTitle => 'Hep ücretsiz kalanlar';

  @override
  String get premiumFreeList =>
      'Her gün Bugün\'den bir deneyim · Konuş ve bütün sohbetleriniz · Anılar ve fotoğraflar · Geçen yıl bugün · Önemli günler ve planlarınız · Kişiselleştirme · Güvenlik ve hesap ayarları · Verilerini dışa aktarma';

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
      'Fikirler birazdan burada olur. Biraz sonra tekrar bakın.';

  @override
  String get ideasShelfError => 'Buluşma fikirleri yüklenemedi.';

  @override
  String get ideasShelfEmpty => 'Şu an gösterilecek buluşma fikri yok.';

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
  String get planWhenOpen => 'Henüz belli değil';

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
  String get planRemindNote => 'İkinize de, bir gün önce sabah.';

  @override
  String get planBroadNote =>
      'Kesin günü seçtiğinizde bir gün önce hatırlatırız.';

  @override
  String get planSave => 'Planı kaydet';

  @override
  String get planSaved => 'Planınız kaydedildi.';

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
  String get togetherTitle => 'Birlikte devam edin';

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
  String get guideHowTitle => 'Nasıl yapılıyor?';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soruyu ikiniz de ayrı ayrı cevaplıyorsunuz.',
      one: 'Bir soruyu ikiniz de ayrı ayrı cevaplıyorsunuz.',
    );
    return '$_temp0 Cevaplar, ikiniz de yazınca birlikte açılır.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adımı birlikte yapıyorsunuz:',
      one: 'Bir adımı birlikte yapıyorsunuz:',
    );
    return '$_temp0 yan yana ya da aramada, konuşarak.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Toplam $minutes dakika kadar. İstediğiniz an ara verip sonra devam edebilirsiniz.';
  }

  @override
  String get guideHowDone =>
      'İkinizin de cevapları açılınca yolculuk tamamlanır ve Konuş\'ta kalır.';

  @override
  String guideAnswerInstruction(String name) {
    return 'Kendi cevabını yaz. $name şimdilik göremez; ikiniz de cevaplayınca birlikte açılır.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name henüz başlamadı';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name cevaplıyor · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name cevaplarını bitirdi';
  }

  @override
  String discussLastMine(String body) {
    return 'Sen: $body';
  }

  @override
  String discussLastPartner(String name, String body) {
    return '$name: $body';
  }

  @override
  String get discussUnreadSemantics => 'Yeni mesaj var';

  @override
  String get premiumFeatToday => 'Bugün\'ün üç deneyimi';

  @override
  String get premiumFeatTodayDetail => 'Soru, quiz ve oyun; her gün üçü de';

  @override
  String get premiumFeatExplore => 'Keşfet\'in tamamı';

  @override
  String get premiumFeatExploreDetail => 'Tüm oyunlar, quizler ve yolculuklar';

  @override
  String get premiumFeatNew => 'Yeni Atcha+ içerikleri';

  @override
  String get premiumFeatNewDetail => 'Yeni konular ve yolculuklar geldikçe';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Atcha+ ile açılır';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Atcha+ gerektirir. Atcha+\'ı görmek için dokun.';
  }

  @override
  String get todayFreeNote => 'Bugün biri sizin için açık; üçü de Atcha+ ile.';

  @override
  String get exploreLockedTitle => 'Keşfet, Atcha+ ile açılıyor';

  @override
  String get exploreLockedBody =>
      'Oyunlar, quizler, yolculuklar ve buluşma fikirleri Atcha+ ile ikinize açılır. Neler olduğuna buradan göz atabilirsiniz.';

  @override
  String get exploreLockedAction => 'Atcha+\'a bakın';

  @override
  String lockedItemSemantics(String title) {
    return '$title, Atcha+ gerektirir';
  }

  @override
  String previewIndicator(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Atcha+ tanışma erişimi · $days gün kaldı',
      zero: 'Atcha+ tanışma erişimi · bugün bitiyor',
    );
    return '$_temp0';
  }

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
      'Birkaç küçük tercih. İkinizin seçimleri önerilere birlikte yön verir; başka konulara da yer kalır.';

  @override
  String get personalizationStage => 'İlişkinizin şu anı';

  @override
  String get personalizationOptional =>
      'İsteğe bağlı; istediğinde değiştirebilirsin.';

  @override
  String get stageDiscovering => 'Yeni başladık';

  @override
  String get stageBuilding => 'Birlikte bir hayat kuruyoruz';

  @override
  String get stageEstablished => 'Uzun süredir birlikteyiz';

  @override
  String get stageCommitted => 'Nişanlıyız / evliyiz';

  @override
  String get stageLongDistance => 'Uzak mesafedeyiz';

  @override
  String get stageTransition => 'Bir değişim dönemindeyiz';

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
      'Bu bildirim partnerine gösterilmez ve ona bildirim gönderilmez. Acil yardım hattı değildir.';

  @override
  String get reportReason => 'Neden bildiriyorsun?';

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
  String get reportDetail => 'Eklemek istediğin bir şey var mı? (İsteğe bağlı)';

  @override
  String get reportSubmit => 'Bildirimi gönder';

  @override
  String get reportSent => 'Bildirimin alındı. Partnerine gösterilmeyecek.';

  @override
  String get legalAcceptanceTitle => 'Başlamadan önce';

  @override
  String get legalAcceptanceAdult => '18 yaşındayım veya daha büyüğüm.';

  @override
  String get legalAcceptanceTerms => 'Kullanım Koşullarını kabul ediyorum.';

  @override
  String get legalAcceptancePrivacy =>
      'Gizlilik Politikasını okuyabilirsin. Bu onay pazarlama izni değildir.';

  @override
  String get legalAcceptanceContinue => 'Onayla ve devam et';

  @override
  String get inboxTitle => 'Bildirimler';

  @override
  String get inboxLead =>
      'Partnerinin son hareketleri ve sırası sende olanlar.';

  @override
  String get inboxYourTurn => 'Sıra sende';

  @override
  String get inboxMessages => 'Mesajlar';

  @override
  String get inboxActivities => 'Çift etkinlikleri';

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
    return '$name turunu bitirdi · Sıra sende';
  }

  @override
  String get inboxGameResults => 'Oyunun sonuçları açıldı';

  @override
  String inboxGuideStarted(String name) {
    return '$name bir yolculuğa başladı';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name yolculuktaki adımlarını bitirdi · Sıra sende';
  }

  @override
  String get inboxGuideResults => 'Yolculuktaki cevaplarınız açıldı';

  @override
  String inboxNudge(String name) {
    return '$name seni dürttü';
  }

  @override
  String inboxJoined(String name) {
    return '$name katıldı · Artık ikinizsiniz';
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
  String get strengthenTitle =>
      'Bu etkinlik ilişkinizi güçlendirmeye nasıl yardım ediyor?';

  @override
  String get strengthenSays => 'Araştırma ne diyor';

  @override
  String get strengthenHere => 'Bu sette nasıl kullanıyoruz';

  @override
  String get strengthenLimits => 'Sınırları';

  @override
  String get strengthenNote =>
      'Atcha bir terapi değildir; zorlandığınız konularda bir uzmandan destek almak iyi gelebilir.';

  @override
  String settingsTogetherDays(String name, int days) {
    return '$name ile $days gündür birliktesiniz.';
  }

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
  String get settingsWidgetNames => 'Widget’ta isim göster';

  @override
  String get inboxWeeklyReport => 'Haftalık raporunuz hazır.';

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
      'Bir cümle yaz, ikiniz de kaç kalp verdiğinizi seçin.';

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
  String get todayExploreCta => 'Daha fazla oyun için Keşfet’e göz atın';

  @override
  String get historyAnswerLabel => 'Cevap';
}
