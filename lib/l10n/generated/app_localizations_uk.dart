// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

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
      other: 'дня разом',
      many: 'днів разом',
      few: 'дні разом',
      one: 'день разом',
    );
    return '$_temp0';
  }

  @override
  String usDaysTogetherSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня разом',
      many: '$count днів разом',
      few: '$count дні разом',
      one: '$count день разом',
    );
    return '$_temp0';
  }

  @override
  String usHorizonDay(int number, String distance) {
    return '$number-й день через $distance';
  }

  @override
  String usHorizonYear(int number, String distance) {
    return '$number-й рік через $distance';
  }

  @override
  String usHorizonDayTomorrow(int number) {
    return '$number-й день — завтра';
  }

  @override
  String usHorizonYearTomorrow(int number) {
    return '$number-й рік — завтра';
  }

  @override
  String usDistanceDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String usDistanceWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тижня',
      many: '$count тижнів',
      few: '$count тижні',
      one: '$count тиждень',
    );
    return '$_temp0';
  }

  @override
  String usDistanceMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count місяця',
      many: '$count місяців',
      few: '$count місяці',
      one: '$count місяць',
    );
    return '$_temp0';
  }

  @override
  String get usSoloTitle => 'Цей простір — для вас двох.';

  @override
  String get usSoloMessage =>
      'Коли твоя половинка приєднається, ваша історія збиратиметься тут.';

  @override
  String get usSoloAction => 'Запроси свою половинку';

  @override
  String get timelineDailyQuestion => 'Питання дня';

  @override
  String get timelineToneLight => 'Легке';

  @override
  String get timelineToneDeep => 'Глибоке';

  @override
  String get timelineToneFlirty => 'Пікантне';

  @override
  String get timelineGame => 'Гра';

  @override
  String get timelineMemoryTrip => 'Подорож';

  @override
  String get timelineMemoryDate => 'Побачення';

  @override
  String get timelineMemoryHome => 'Дім';

  @override
  String get timelineMemoryMilestone => 'Важлива подія';

  @override
  String timelineMemoryByPartner(String name) {
    return 'Додано: $name';
  }

  @override
  String insightAnsweredTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ви разом відповіли на $count питання.',
      many: 'Ви разом відповіли на $count питань.',
      few: 'Ви разом відповіли на $count питання.',
      one: 'Ви разом відповіли на $count питання.',
    );
    return '$_temp0';
  }

  @override
  String insightTopPack(String pack) {
    return 'Найбільше ви говорили про тему «$pack».';
  }

  @override
  String insightSameChoice(int same, int total) {
    return 'У питаннях із вибором ви обрали те саме в $same із $total випадків.';
  }

  @override
  String insightMemoriesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ви додали $count спогаду.',
      many: 'Ви додали $count спогадів.',
      few: 'Ви додали $count спогади.',
      one: 'Ви додали $count спогад.',
    );
    return '$_temp0';
  }

  @override
  String insightGamesCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ви завершили $count гри.',
      many: 'Ви завершили $count ігор.',
      few: 'Ви завершили $count гри.',
      one: 'Ви завершили $count гру.',
    );
    return '$_temp0';
  }

  @override
  String milestoneOrdinal(int number) {
    return '$number';
  }

  @override
  String get milestoneStoryStartLabel => 'День перший · ваша історія почалася';

  @override
  String milestoneConnectedLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня разом в Atcha HS',
      many: 'днів разом в Atcha HS',
      few: 'дні разом в Atcha HS',
      one: 'день разом в Atcha HS',
    );
    return '$_temp0';
  }

  @override
  String get milestoneConnectedYearLabel => 'Ви разом в Atcha HS';

  @override
  String get milestoneDayLabel => 'днів разом';

  @override
  String milestoneYearLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'року разом',
      many: 'років разом',
      few: 'роки разом',
      one: 'рік разом',
    );
    return '$_temp0';
  }

  @override
  String milestoneAnswersLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'питання ви відповіли разом',
      many: 'питань ви відповіли разом',
      few: 'питання ви відповіли разом',
      one: 'питання ви відповіли разом',
    );
    return '$_temp0';
  }

  @override
  String get milestoneFirstAnswerNumeral => 'Перша';

  @override
  String get milestoneFirstAnswerLabel => 'спільна відповідь';

  @override
  String milestoneOnThisDayNumeral(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count року тому',
      many: '$count років тому',
      few: '$count роки тому',
      one: '$count рік тому',
    );
    return '$_temp0';
  }

  @override
  String get milestoneOnThisDayLabel => 'цього ж дня';

  @override
  String get commonRetry => 'Спробувати ще раз';

  @override
  String get commonCancel => 'Скасувати';

  @override
  String get commonClose => 'Закрити';

  @override
  String get commonContinue => 'Далі';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonLoading => 'Завантаження';

  @override
  String get commonSkipForNow => 'Пізніше';

  @override
  String get navToday => 'Сьогодні';

  @override
  String get navPlay => 'Грати';

  @override
  String get navUs => 'Ми';

  @override
  String get you => 'Ти';

  @override
  String get partnerFallbackName => 'Твоя половинка';

  @override
  String get coupleMarkLabel => 'Профіль і налаштування';

  @override
  String get answerHidden => 'Відповідь прихована';

  @override
  String get answerHiddenAnswered =>
      'Є відповідь; відкриється, коли ви обоє відповісте';

  @override
  String get revealCompleted => 'Відповіді відкрито';

  @override
  String get reactionMeToo => 'І я теж';

  @override
  String get statusSending => 'Надсилаємо';

  @override
  String get statusSent => 'Надіслано';

  @override
  String get statusWaiting => 'Чекаємо на з’єднання';

  @override
  String get statusFailed => 'Не вдалося надіслати';

  @override
  String get statusOffline =>
      'Офлайн: твою відповідь збережено на цьому пристрої';

  @override
  String get offlineBanner =>
      'Ти офлайн. Твої відповіді збережено, і вони надішлються, щойно з’явиться зв’язок.';

  @override
  String stepProgress(int current, int total) {
    return 'Крок $current з $total';
  }

  @override
  String progressOf(int current, int total) {
    return '$current з $total';
  }

  @override
  String charactersRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Залишилося $count символу',
      many: 'Залишилося $count символів',
      few: 'Залишилося $count символи',
      one: 'Залишився $count символ',
      zero: 'Досягнуто ліміту символів',
    );
    return '$_temp0';
  }

  @override
  String get badgeNew => 'Нове';

  @override
  String countBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового',
      many: '$count нових',
      few: '$count нові',
      one: '$count нове',
    );
    return '$_temp0';
  }

  @override
  String scaleValueLabel(int value, int max) {
    return '$value з $max';
  }

  @override
  String typeToConfirm(String word) {
    return 'Напиши «$word», щоб підтвердити.';
  }

  @override
  String get sheetDragHandle => 'Проведи вниз, щоб закрити';

  @override
  String mediaTileMore(int count) {
    return '+$count';
  }

  @override
  String get errorTitle => 'Щось пішло не так';

  @override
  String get failureOffline =>
      'Немає з’єднання. Спробуй ще раз, коли будеш онлайн.';

  @override
  String get failureTimeout =>
      'Це тривало надто довго. Спробуй ще раз за мить.';

  @override
  String get failureNotAuthenticated =>
      'Твій сеанс завершився. Увійди ще раз, будь ласка.';

  @override
  String get failureAuthInvalidCredentials => 'Неправильна пошта або пароль.';

  @override
  String get failureAuth => 'Не вдалося увійти. Спробуй трохи згодом.';

  @override
  String get failureInviteInvalid =>
      'Це запрошення вже недійсне. Можна попросити новий код.';

  @override
  String get failureInviteExpired =>
      'Термін дії запрошення минув. Можна попросити новий код.';

  @override
  String get failureInviteOwn =>
      'Це твій власний код запрошення. Поділися ним зі своєю половинкою.';

  @override
  String get failureInviteUnavailable => 'Цей код належить іншій парі.';

  @override
  String get failureAlreadyConnected => 'Ти вже в парі.';

  @override
  String get failureAlreadyRevealed =>
      'Відповіді вже відкрито, їх не можна змінити.';

  @override
  String get failurePremiumRequired => 'Це відкривається з Atcha+.';

  @override
  String get failureFreeLimitReached =>
      'Безкоштовні раунди на сьогодні закінчилися. До завтра!';

  @override
  String get failurePartnerRequired =>
      'Для цього твоя половинка теж має приєднатися.';

  @override
  String get failureToneNotEnabled =>
      'Пікантні питання вимкнено. Увімкнути їх можна в Налаштуваннях.';

  @override
  String get failureTooManyPhotos => 'Ви досягли ліміту фото.';

  @override
  String get failureRateLimited =>
      'Трохи пригальмуймо. Спробуй ще раз за кілька хвилин.';

  @override
  String get failureNotFound => 'Нічого не знайшлося.';

  @override
  String get failureInvalidAnswer =>
      'Не вдалося зберегти відповідь. Перевір її, будь ласка.';

  @override
  String get failureInvalidName => 'Напиши справжнє ім’я, будь ласка.';

  @override
  String get failureInvalidDate => 'Обери правильну дату, будь ласка.';

  @override
  String get failureNoContent => 'Поки що нічого нового.';

  @override
  String get failureInvalidRequest => 'Зараз цього не можна зробити.';

  @override
  String get failureUnknown => 'Сталося щось неочікуване. Спробуй ще раз.';

  @override
  String get envMissingTitle => 'Бракує налаштувань';

  @override
  String get envMissingBody =>
      'Передай SUPABASE_URL і SUPABASE_ANON_KEY через --dart-define.';

  @override
  String get welcomeTitle => 'Щодня трохи ближче.';

  @override
  String get welcomeStart => 'Почати';

  @override
  String get welcomeHaveCode => 'У мене є код запрошення';

  @override
  String get authEmailTitle => 'Почнімо з твоєї пошти.';

  @override
  String get authEmailBody =>
      'Ми надішлемо тобі 6-значний код для входу. Без пароля, нічого не треба запам’ятовувати.';

  @override
  String get authEmailLabel => 'Твоя електронна пошта';

  @override
  String get authEmailHint => 'imya@pryklad.com';

  @override
  String get authEmailInvalid => 'Схоже, адреса неповна. Глянеш ще раз?';

  @override
  String get authSendCode => 'Надіслати код';

  @override
  String get authOrDivider => 'або';

  @override
  String get authContinueApple => 'Продовжити з Apple';

  @override
  String get authContinueGoogle => 'Продовжити з Google';

  @override
  String get authPrivacyNote =>
      'Твою адресу ми використовуємо лише для входу. Ваші відповіді лишаються між вами двома.';

  @override
  String get authRateLimited =>
      'За короткий час запитано кілька кодів. Спробуй ще раз за хвилину.';

  @override
  String get authProviderFailed =>
      'Вхід не завершився. Спробуй ще раз або продовж із поштою.';

  @override
  String get authCodeTitle => 'Перевір пошту.';

  @override
  String get authCodeSentTo => 'Ми надіслали 6-значний код на адресу:';

  @override
  String get authCodeFieldLabel => '6-значний код для входу';

  @override
  String get authCodeWrong =>
      'Цей код не підійшов або вже недійсний. Можна запросити новий.';

  @override
  String get authVerify => 'Підтвердити';

  @override
  String get authResend => 'Надіслати новий код';

  @override
  String authResendIn(int seconds) {
    return 'Новий код через $seconds с';
  }

  @override
  String get authCodeResent => 'Ми надіслали новий код.';

  @override
  String get authChangeEmail => 'Змінити пошту';

  @override
  String get authCodeSpamHint => 'Не бачиш листа? Зазирни в папку «Спам».';

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingNameTitle => 'Як до тебе звертатися?';

  @override
  String get onboardingNameBody =>
      'Досить імені. Так тебе бачитиме твоя половинка.';

  @override
  String get onboardingNameHint => 'Твоє ім’я';

  @override
  String get onboardingUsTitle => 'Скільки ви вже разом?';

  @override
  String get onboardingUsBody =>
      'Якщо хочеш, додай день, коли все почалося, — ми пам’ятатимемо ваші особливі дати. Бачите його лише ви двоє.';

  @override
  String get onboardingDateLabel => 'Дата початку';

  @override
  String get onboardingDatePlaceholder => 'Обери дату';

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
      other: '$countString дня',
      many: '$countString днів',
      few: '$countString дні',
      one: '$countString день',
      zero: 'Сьогодні',
    );
    return '$_temp0';
  }

  @override
  String get onboardingDateSheetTitle => 'Коли все почалося?';

  @override
  String get onboardingLongDistance => 'Стосунки на відстані';

  @override
  String get onboardingLongDistanceDetail =>
      'Якщо ви живете в різних містах або країнах.';

  @override
  String get onboardingLater => 'Пізніше';

  @override
  String get onboardingConnectTitle => 'Тепер з’єднаймо вас двох.';

  @override
  String get connectTitle => 'З’єднайся зі своєю половинкою';

  @override
  String get connectInviteBody =>
      'Надішли посилання своїй половинці або просто продиктуй код.';

  @override
  String get connectEnterBody => 'Введи 8-символьний код, який тобі надіслали.';

  @override
  String connectCodeSemantics(String code) {
    return 'Код запрошення $code';
  }

  @override
  String get connectCopied => 'Скопійовано';

  @override
  String get connectShare => 'Поділитися посиланням';

  @override
  String get connectShareAgain => 'Поділитися ще раз';

  @override
  String get connectShareSubject => 'Запрошення до Atcha HS';

  @override
  String connectShareMessage(String link, String code) {
    return 'У мене для тебе питання в Atcha HS. Відповідай теж — і наші відповіді відкриються разом: $link\nНаш код: $code';
  }

  @override
  String get connectRegenerate => 'Створити новий код';

  @override
  String get connectRegenerated => 'Новий код готовий. Старий більше не діє.';

  @override
  String get connectCancelInvite => 'Скасувати запрошення';

  @override
  String get connectCancelTitle => 'Скасувати це запрошення?';

  @override
  String get connectCancelBody =>
      'З цим кодом уже ніхто не приєднається. Новий можна створити будь-коли.';

  @override
  String get connectCancelKeep => 'Залишити';

  @override
  String get connectCancelled => 'Запрошення скасовано.';

  @override
  String get connectNoInvite => 'Зараз у тебе немає відкритого запрошення.';

  @override
  String get connectCreate => 'Створити код запрошення';

  @override
  String get connectViewInvite => 'Переглянути запрошення';

  @override
  String get connectCodeFieldLabel => 'Код запрошення';

  @override
  String connectInvitedYou(String name) {
    return '$name: для тебе є питання.';
  }

  @override
  String get connectInvitedYouAnonymous => 'Хтось залишив тобі питання.';

  @override
  String get connectJoinBody =>
      'Відповідай теж — і обидві відповіді відкриються разом. А далі щодня на вас чекатиме нове питання.';

  @override
  String get connectJoin => 'Приєднатися';

  @override
  String get connectOtherCode => 'Ввести інший код';

  @override
  String get joinProblemInvalidTitle => 'Це запрошення вже недійсне.';

  @override
  String get joinProblemInvalidBody => 'Можна попросити новий код.';

  @override
  String get joinProblemMalformedTitle => 'Це не код запрошення.';

  @override
  String get joinProblemMalformedBody =>
      'Коди мають 8 символів і ніколи не містять 0, O, 1 чи I. Перевіриш ще раз?';

  @override
  String get joinProblemExpiredTitle => 'Термін дії запрошення минув.';

  @override
  String get joinAskNewCode => 'Можна попросити в половинки новий код.';

  @override
  String get joinProblemOwnTitle => 'Це твоє власне запрошення.';

  @override
  String get joinProblemOwnBody =>
      'Надішли цей код своїй половинці. Ви з’єднаєтеся, щойно вона приєднається.';

  @override
  String get joinProblemOwnAction => 'Показати моє запрошення';

  @override
  String get joinProblemConnectedTitle => 'Ти вже в парі.';

  @override
  String get joinProblemConnectedBody =>
      'Щоб прийняти нове запрошення, спершу заверши поточне з’єднання в Налаштуваннях.';

  @override
  String get joinProblemUnavailableTitle => 'Цей код належить іншій парі.';

  @override
  String get joinProblemRateLimitedTitle => 'Зробімо коротку паузу.';

  @override
  String get joinProblemRateLimitedBody =>
      'За короткий час перевірено багато кодів. Спробуй ще раз трохи згодом.';

  @override
  String get joinProblemOfflineTitle => 'Ти офлайн.';

  @override
  String get joinProblemOfflineBody =>
      'Спробуй ще раз, коли з’явиться зв’язок.';

  @override
  String get joinBackToToday => 'Повернутися до «Сьогодні»';

  @override
  String get joinSignedOutTitle => 'Тебе запросили.';

  @override
  String get joinSignedOutBody =>
      'Спершу увійди. Потім побачиш, хто тебе запросив, і приєднаєшся одним дотиком.';

  @override
  String get joinSignIn => 'Увійти';

  @override
  String get joinChecking => 'Перевіряємо запрошення';

  @override
  String get connectedTitle => 'Ви з’єднані.';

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
      other: 'Разом уже $countString дня.',
      many: 'Разом уже $countString днів.',
      few: 'Разом уже $countString дні.',
      one: 'Разом уже $countString день.',
      zero: 'Ваша історія починається сьогодні.',
    );
    return '$_temp0';
  }

  @override
  String get connectedRestoredTitle => 'Ваш попередній простір повернувся.';

  @override
  String get connectedRestoredBody =>
      'Усе, що ви зібрали разом, лежить там, де ви це залишили.';

  @override
  String connectedPairLabel(String you, String partner) {
    return '$you і $partner';
  }

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get placeholderBody => 'Ця сторінка ще готується.';

  @override
  String get todayEyebrowToday => 'Сьогодні';

  @override
  String get answerToneLight => 'Легке';

  @override
  String get answerToneDeep => 'Глибоке';

  @override
  String get answerToneFlirty => 'Пікантне';

  @override
  String get todayAnswer => 'Відповісти';

  @override
  String get todaySoloAnsweredCopy =>
      'Твою відповідь збережено. Ви відкриєте її разом, коли твоя половинка приєднається.';

  @override
  String todayPartnerAnsweredCopy(String name) {
    return '$name: відповідь уже є. Щойно надійде твоя, обидві відкриються разом.';
  }

  @override
  String todayAlmostCopy(String name) {
    return '$name: відповідь уже є. Щойно надійде твоя, обидві відкриються разом.';
  }

  @override
  String get todayReveal => 'Відкрити відповіді';

  @override
  String get todayReact => 'Відреагувати';

  @override
  String get todayReactedCopy => 'На сьогодні все. Завтра буде нове питання.';

  @override
  String get todayInvite => 'Запроси свою половинку';

  @override
  String get todayEmptyTitle => 'Питання дня вже в дорозі.';

  @override
  String get todayEmptyBody => 'Незабаром воно з’явиться тут.';

  @override
  String answerPrivacy(String name) {
    return 'Твоя відповідь лишається прихованою, доки не відповість і $name.';
  }

  @override
  String get answerPrivacySolo =>
      'Твоя відповідь лишається прихованою, доки твоя половинка не приєднається й не відповість.';

  @override
  String get answerTextHint => 'Напиши, що спадає на думку…';

  @override
  String get answerWhoMe => 'Я';

  @override
  String get answerEdit => 'Змінити';

  @override
  String get answerSaveEdit => 'Зберегти';

  @override
  String get answerDiscardTitle => 'Скасувати зміни?';

  @override
  String get answerDiscardBody =>
      'Твої правки не збережуться; попередня відповідь лишиться без змін.';

  @override
  String get answerDiscardConfirm => 'Скасувати зміни';

  @override
  String answerScale(int value, int steps) {
    return '$value/$steps';
  }

  @override
  String answerScaleWithLabel(int value, int steps, String label) {
    return '$value/$steps · $label';
  }

  @override
  String get revealAddNote => 'Додати нотатку';

  @override
  String get openTitle => 'Відкриті питання';

  @override
  String get openSubtitle =>
      'За останні 30 днів: питання, які ви ще не відкрили разом.';

  @override
  String openStatusPartner(String name) {
    return '$name: є відповідь';
  }

  @override
  String get openStatusMine => 'Твоя відповідь готова';

  @override
  String get openStatusNone => 'Ще немає відповідей';

  @override
  String get openEmptyTitle => 'Усе відкрито.';

  @override
  String get openEmptyBody =>
      'Ви разом відкрили всі питання за останні 30 днів.';

  @override
  String get answerNotFoundTitle => 'Це питання не вдається відкрити.';

  @override
  String get answerNotFoundBody =>
      'Можливо, посилання застаріле або з помилкою. Питання дня чекає на тебе.';

  @override
  String get todayViewAnswers => 'Переглянути відповіді';

  @override
  String quoted(String text) {
    return '«$text»';
  }

  @override
  String get playSoloTitle => 'Ігри — для вас двох.';

  @override
  String get playSoloMessage =>
      'Коли твоя половинка приєднається, ви зможете грати разом і дізнатися, наскільки добре знаєте одне одного.';

  @override
  String get playSoloAction => 'Запроси свою половинку';

  @override
  String get playStart => 'Грати';

  @override
  String playRoundSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count питання',
      many: '$count питань',
      few: '$count питання',
      one: '$count питання',
    );
    return '$_temp0';
  }

  @override
  String get playLockedPremium => 'Atcha+';

  @override
  String playFreeNote(int count) {
    return 'У безкоштовному плані можна зіграти $count раунди на день.';
  }

  @override
  String get playLoadErrorTitle => 'Не вдалося завантажити ігри.';

  @override
  String get playModeMatch => 'Збіг';

  @override
  String get playModeWho => 'Хто з нас';

  @override
  String get gamePackMixed => 'Мікс';

  @override
  String get gamePackLockedHint => 'Відкривається з Atcha+';

  @override
  String get gameStart => 'Почати';

  @override
  String get gameFreeLimitAction => 'Переглянути Atcha+';

  @override
  String get gameInviteAction => 'Запроси свою половинку';

  @override
  String get gameNotFoundTitle => 'Цієї гри вже немає.';

  @override
  String sessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String sessionProgressSemantics(int index, int total) {
    return 'Питання $index з $total';
  }

  @override
  String get sessionNext => 'Далі';

  @override
  String get sessionSend => 'Надіслати';

  @override
  String get sessionPrivacy =>
      'Твої відповіді приховані, доки ви обоє не завершите.';

  @override
  String get sessionWaitingTitle => 'Твій раунд завершено.';

  @override
  String sessionWaitingBody(String name) {
    return 'Тепер грає $name. Після цього результати відкриються для вас обох.';
  }

  @override
  String sessionPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String get sessionBackToPlay => 'Повернутися до «Грати»';

  @override
  String get sessionSending => 'Надсилаємо';

  @override
  String get sessionQueued => 'Надішлемо, щойно ти знову будеш онлайн';

  @override
  String get sessionPlayAgain => 'Ще раунд';

  @override
  String get sessionNotFoundTitle => 'Цей раунд не вдається відкрити.';

  @override
  String get sessionNotFoundBody =>
      'Можливо, посилання застаріле або з помилкою.';

  @override
  String get sessionLoadErrorTitle => 'Не вдалося завантажити раунд.';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonSave => 'Зберегти';

  @override
  String get ideasTitle => 'Ідеї для побачень';

  @override
  String get ideasLead =>
      'Невеликі справи для вас двох. Де й коли — вирішуйте самі.';

  @override
  String get ideasPlaceAll => 'Усі';

  @override
  String get ideasSavedFilter => 'Збережені';

  @override
  String get ideasSave => 'Зберегти';

  @override
  String get ideasSavedState => 'Збережено';

  @override
  String get ideasEmptyTitle => 'Немає ідей за цим вибором.';

  @override
  String get ideasEmptyMessage => 'Прибери один фільтр, щоб побачити більше.';

  @override
  String get ideasClearFilters => 'Скинути фільтри';

  @override
  String get ideasSavedEmptyTitle => 'Ви ще не зберегли жодної ідеї.';

  @override
  String get ideasSavedEmptyMessage =>
      'Збережіть ідею, яка сподобалася, — її побачите ви обоє тут і в розділі «Ми».';

  @override
  String get ideasLoadErrorTitle => 'Не вдалося завантажити ідеї.';

  @override
  String get ideasTagEvde => 'Удома';

  @override
  String get ideasTagDisarida => 'Надворі';

  @override
  String get ideasTagUcretsiz => 'Безкоштовно';

  @override
  String get ideasTagDusukButce => 'Недорого';

  @override
  String get ideasTagOrtaButce => 'Середній бюджет';

  @override
  String get ideasTagKisa => 'Швидко';

  @override
  String get ideasTagSpontane => 'Спонтанно';

  @override
  String get ideasTagRomantik => 'Романтично';

  @override
  String get ideasTagEglenceli => 'Весело';

  @override
  String get ideasTagYemek => 'Їжа';

  @override
  String get ideasTagKultur => 'Культура';

  @override
  String get ideasTagUzakMesafe => 'На відстані';

  @override
  String get timelineIdeaSavedByMe => 'Збережено тобою';

  @override
  String timelineIdeaSavedByPartner(String name) {
    return 'Збережено: $name';
  }

  @override
  String get memoryNewTitle => 'Новий спогад';

  @override
  String get memoryEditTitle => 'Редагувати спогад';

  @override
  String get memoryFieldTitle => 'Назва';

  @override
  String get memoryTitleHint => 'Наш перший концерт';

  @override
  String get memoryFieldDate => 'Коли';

  @override
  String get memoryDateSheetTitle => 'Коли це було?';

  @override
  String get memoryFieldCategory => 'Який це спогад?';

  @override
  String get memoryCategoryMoment => 'Мить';

  @override
  String get memoryCategoryOther => 'Інше';

  @override
  String get memoryFieldLocation => 'Місце (необов’язково)';

  @override
  String get memoryLocationHint => 'Біля моря';

  @override
  String get memoryLocationNote =>
      'Зберігається лише те, що ти напишеш; геолокацію ми не збираємо.';

  @override
  String get memoryFieldBody => 'Історія (необов’язково)';

  @override
  String get memoryBodyHint => 'Що вам запам’яталося з того дня…';

  @override
  String get memoryPhotosTitle => 'Фото';

  @override
  String memoryPhotosCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get memoryAddPhoto => 'Додати фото';

  @override
  String get memoryRemovePhoto => 'Прибрати фото';

  @override
  String get memoryPhotoPrivacy =>
      'Фото бачите лише ви двоє. Перед завантаженням ми прибираємо геолокацію та дані пристрою.';

  @override
  String get memoryPhotoUploading => 'Завантажується';

  @override
  String get memoryPhotoFailed => 'Не вдалося завантажити';

  @override
  String get memoryPhotoRetry => 'Спробувати ще раз';

  @override
  String get memoryPhotoUnreadable => 'Це фото не відкривається. Спробуй інше.';

  @override
  String get memoryPhotoTooLarge => 'Це фото завелике.';

  @override
  String get memoryPhotoPermission =>
      'Atcha HS не має доступу до твоїх фото. Дозволити можна в налаштуваннях телефона.';

  @override
  String memoryPhotosPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Спогад збережено; $count фото не завантажилися.',
      many: 'Спогад збережено; $count фото не завантажилися.',
      few: 'Спогад збережено; $count фото не завантажилися.',
      one: 'Спогад збережено; $count фото не завантажилося.',
    );
    return '$_temp0';
  }

  @override
  String get memorySave => 'Зберегти';

  @override
  String get memoryDone => 'Готово';

  @override
  String get memorySaved => 'Спогад збережено.';

  @override
  String get memoryDiscardTitle => 'Скасувати зміни?';

  @override
  String get memoryDiscardBody => 'Незбережені зміни буде втрачено.';

  @override
  String get memoryDiscardConfirm => 'Скасувати';

  @override
  String get memoryDeleteTitle => 'Видалити цей спогад?';

  @override
  String get memoryDeleteBody =>
      'Його буде видалено для вас обох разом із фото. Скасувати це неможливо.';

  @override
  String get memoryDeleteConfirm => 'Видалити спогад';

  @override
  String get memoryEditAction => 'Змінити';

  @override
  String get memoryDeleteAction => 'Видалити';

  @override
  String get memoryNotFoundTitle => 'Цього спогаду вже немає.';

  @override
  String get memoryNotFoundBody =>
      'Можливо, його видалено або він належить до іншого простору.';

  @override
  String get memoryLoadErrorTitle => 'Не вдалося завантажити спогад.';

  @override
  String memoryPhotoOf(int index) {
    return 'Фото $index';
  }

  @override
  String get datesTitle => 'Важливі дати';

  @override
  String get datesAdd => 'Додати дату';

  @override
  String get datesEmptyTitle => 'Поки що немає дат.';

  @override
  String get datesEmptyMessage =>
      'Додайте дні народження чи ваше перше побачення — коли вони наближатимуться, ви побачите спокійне нагадування.';

  @override
  String get datesKindAnniversary => 'Річниця';

  @override
  String get datesKindBirthday => 'День народження';

  @override
  String get datesKindCustom => 'Особливий день';

  @override
  String get datesEveryYear => 'Щороку';

  @override
  String get datesOnce => 'Одноразово';

  @override
  String get datesToday => 'Сьогодні';

  @override
  String get datesTomorrow => 'Завтра';

  @override
  String datesInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count дня',
      many: 'через $count днів',
      few: 'через $count дні',
      one: 'через $count день',
    );
    return '$_temp0';
  }

  @override
  String datesInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count тижня',
      many: 'через $count тижнів',
      few: 'через $count тижні',
      one: 'через $count тиждень',
    );
    return '$_temp0';
  }

  @override
  String datesInMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count місяця',
      many: 'через $count місяців',
      few: 'через $count місяці',
      one: 'через $count місяць',
    );
    return '$_temp0';
  }

  @override
  String get datesPast => 'Минуло';

  @override
  String get datesSheetNew => 'Нова дата';

  @override
  String get datesSheetEdit => 'Редагувати дату';

  @override
  String get datesFieldTitle => 'Назва';

  @override
  String get datesTitleHint => 'Наше перше побачення';

  @override
  String get datesFieldDate => 'Дата';

  @override
  String get datesRecurring => 'Повторювати щороку';

  @override
  String get datesDeleteTitle => 'Видалити цю дату?';

  @override
  String get datesDeleteBody => 'Вона зникне зі списку для вас обох.';

  @override
  String get datesDeleteConfirm => 'Видалити дату';

  @override
  String get datesLoadErrorTitle => 'Не вдалося завантажити дати.';

  @override
  String get usAddMemory => 'Додати спогад';

  @override
  String get usDatesLink => 'Важливі дати';

  @override
  String get datesStoryAnniversary => 'Ваша річниця';

  @override
  String datesStorySince(String date) {
    return 'Від $date';
  }

  @override
  String get premiumEyebrow => 'Atcha+';

  @override
  String get premiumTitle => 'Більше вас — разом.';

  @override
  String get premiumLead =>
      'Спогади, розмови й гра тижня завжди безкоштовні. Atcha+ відкриває всі три речі в «Сьогодні» та весь розділ «Відкрити» для вас обох.';

  @override
  String get premiumPlansTitle => 'Обери план';

  @override
  String get premiumMonthly => 'Щомісяця';

  @override
  String get premiumYearly => 'Щороку';

  @override
  String get premiumContinue => 'Далі';

  @override
  String get premiumRestore => 'Відновити покупки';

  @override
  String get premiumTerms =>
      'Підписка поновлюється наприкінці кожного періоду, доки її не скасовано. Скасувати можна будь-коли в налаштуваннях App Store або Google Play; вона діятиме до кінця періоду.';

  @override
  String get premiumStoreUnavailable =>
      'Магазин зараз не відповідає. Спробуй трохи згодом, щоб побачити ціни.';

  @override
  String get premiumStoreUnavailableShort => 'Магазин недоступний';

  @override
  String get premiumPending =>
      'Магазин обробляє твою оплату. Atcha+ відкриється сам, щойно її підтвердять.';

  @override
  String get premiumReceiptInUse =>
      'Підписка цього облікового запису магазину належить іншому обліковому запису Atcha HS.';

  @override
  String get premiumInvalid =>
      'Не вдалося підтвердити покупку. Якщо кошти списано, звернися до підтримки.';

  @override
  String get premiumTryLater =>
      'Зараз не вдається підтвердити покупку. Якщо кошти списано, не хвилюйся: ми автоматично спробуємо ще раз.';

  @override
  String get premiumUnknownError =>
      'Не вдалося завершити покупку. Кошти не списано.';

  @override
  String get premiumNothingToRestore => 'Не знайдено підписки для відновлення.';

  @override
  String get premiumActiveTitle => 'Atcha+ увімкнено.';

  @override
  String get premiumActiveByMe =>
      'Atcha+ для вас обох відкрито з твого облікового запису.';

  @override
  String premiumActiveByPartner(String name) {
    return '$name: Atcha+ відкрито для вас обох.';
  }

  @override
  String premiumRenews(String date) {
    return 'Поновиться $date.';
  }

  @override
  String premiumEnds(String date) {
    return 'Поновлення вимкнено; діє до $date.';
  }

  @override
  String get premiumManage => 'Керувати підпискою';

  @override
  String get premiumWelcome => 'Atcha+ відкрито для вас обох.';

  @override
  String get settingsName => 'Твоє ім’я';

  @override
  String get settingsNameSheet => 'Як до тебе звертатися?';

  @override
  String get settingsStartDate => 'День, коли ви стали парою';

  @override
  String get settingsStartDateEmpty => 'Не вказано';

  @override
  String get settingsLongDistance => 'На відстані';

  @override
  String get settingsLongDistanceDetail =>
      'Показує першими питання та ідеї для пар на відстані.';

  @override
  String settingsConnectedWith(String name) {
    return 'З’єднано: $name';
  }

  @override
  String get settingsUnlink => 'Роз’єднатися';

  @override
  String get settingsUnlinkTitle => 'Ти збираєшся роз’єднатися';

  @override
  String get settingsUnlinkBody =>
      'Ваш спільний простір одразу закриється для вас обох: відповіді, ігри, спогади й фото стануть недоступні. Якщо ви двоє знову з’єднаєтеся протягом 30 днів, усе повернеться; після цього дані буде видалено назавжди.';

  @override
  String get settingsUnlinkExportFirst => 'Спершу завантажити мої дані';

  @override
  String get settingsUnlinkConfirmTitle => 'Роз’єднатися зараз?';

  @override
  String get settingsUnlinkConfirmBody =>
      'Твоя половинка теж утратить доступ до спільного простору.';

  @override
  String get settingsUnlinkWord => 'роз’єднати';

  @override
  String get settingsUnlinked => 'Роз’єднано.';

  @override
  String get settingsSectionQuestions => 'Питання';

  @override
  String get settingsFlirty => 'Пікантні питання';

  @override
  String get settingsSectionNotifications => 'Сповіщення';

  @override
  String get settingsPushAllow => 'Дозволити сповіщення';

  @override
  String get settingsPushAllowDetail =>
      'Повідомимо, коли твоя половинка відповість чи напише. Не більше двох нагадувань на день.';

  @override
  String get settingsPushDenied => 'Сповіщення вимкнено';

  @override
  String get settingsPushDeniedDetail =>
      'Увімкнути їх для Atcha HS можна в налаштуваннях телефона.';

  @override
  String get settingsPushUnavailable => 'Не вдалося підключити сповіщення';

  @override
  String get settingsPushUnavailableDetail =>
      'Перевір з’єднання й спробуй ще раз. Твої налаштування сповіщень збережено.';

  @override
  String get settingsNotifReminder => 'Щоденні нагадування';

  @override
  String get settingsPremium => 'Atcha+';

  @override
  String get settingsPremiumOn => 'Увімкнено';

  @override
  String get settingsSectionData => 'Приватність і дані';

  @override
  String get settingsExport => 'Завантажити мої дані';

  @override
  String get settingsExportReady => 'Твої дані готові.';

  @override
  String get settingsSignOut => 'Вийти';

  @override
  String get settingsSignOutTitle => 'Вийти з облікового запису?';

  @override
  String get settingsSignOutBody =>
      'Нічого не видаляється; усе буде тут, коли ти знову ввійдеш.';

  @override
  String get settingsDeleteAccount => 'Видалити мій обліковий запис';

  @override
  String get settingsDeleteTitle => 'Видалити обліковий запис?';

  @override
  String get settingsDeleteBody =>
      'Твій обліковий запис і ваш спільний простір буде видалено назавжди: відповіді, ігри, спогади й фото. Твоя половинка побачить, що простір закрито. Якщо маєш підписку, скасуй її окремо в налаштуваннях магазину. Цю дію не можна скасувати.';

  @override
  String get settingsDeleteWord => 'видалити';

  @override
  String get settingsDeleteConfirm => 'Видалити обліковий запис назавжди';

  @override
  String get pushPromptTitle => 'Повідомляти, коли твоя половинка відповість?';

  @override
  String get pushPromptBody =>
      'Коли половинка відповість чи напише, і коли питання дня буде готове. Не більше двох нагадувань на день; змінити можна будь-коли в Налаштуваннях.';

  @override
  String get pushPromptAllow => 'Увімкнути сповіщення';

  @override
  String get pushPromptLater => 'Не зараз';

  @override
  String get commonSeeAll => 'Усі';

  @override
  String get faceQuestion => 'Питання дня';

  @override
  String get faceWouldYouRather => 'Що обереш?';

  @override
  String get faceCheckIn => 'Як ти?';

  @override
  String get faceTinyChallenge => 'Міні-виклик';

  @override
  String get faceMemory => 'Спогад';

  @override
  String get faceConversation => 'Бесіда';

  @override
  String get faceActionPick => 'Обери';

  @override
  String get faceActionCheckIn => 'Познач, як ти';

  @override
  String get faceActionChallenge => 'Зроблено, розповім';

  @override
  String get faceActionMemory => 'Розкажи';

  @override
  String get faceOr => 'або';

  @override
  String get faceChallengeThen => 'Потім напиши';

  @override
  String get faceConversationHint =>
      'Спершу напишіть, а потім поговоріть наживо.';

  @override
  String todayGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayGreetingMorning => 'Доброго ранку';

  @override
  String get todayGreetingDay => 'Добрий день';

  @override
  String get todayGreetingEvening => 'Добрий вечір';

  @override
  String get todayGreetingNight => 'Добраніч';

  @override
  String get presenceNeither => 'Чекає на вас обох';

  @override
  String presencePartnerAnswered(String name) {
    return '$name: відповідь є, твоя черга';
  }

  @override
  String presenceYouAnswered(String name) {
    return 'Відкриються разом, щойно відповість $name';
  }

  @override
  String get presenceAlmost =>
      'Твоя вже в дорозі; тоді обидві відкриються разом';

  @override
  String get presenceBoth => 'Ви обоє відповіли. Відкрийте разом.';

  @override
  String get presenceRevealed => 'Відповіді відкрито. Залиш реакцію.';

  @override
  String get presenceSolo =>
      'Ви відкриєте разом, коли твоя половинка приєднається';

  @override
  String get presenceSoloSealed =>
      'Запечатано; ви відкриєте разом, коли твоя половинка приєднається';

  @override
  String get sealedYours => 'Твою відповідь запечатано';

  @override
  String sealedTheirs(String name) {
    return '$name: відповідь запечатано';
  }

  @override
  String get voicesSame => 'Однаковий вибір';

  @override
  String get voicesDiffer => 'Різний вибір';

  @override
  String get revealSave => 'Зберегти';

  @override
  String get revealSaved => 'Збережено';

  @override
  String get roundOr => 'або';

  @override
  String roundPartnerNotStarted(String name) {
    return '$name: ще не почато';
  }

  @override
  String roundPartnerProgress(int done, int total, String name) {
    return '$name · $done/$total';
  }

  @override
  String roundPartnerDone(String name) {
    return '$name: усе готово, чекає на тебе';
  }

  @override
  String get roundStepYou => 'Твоя відповідь';

  @override
  String get roundTotHint => 'Торкнися або проведи; після вибору — наступне';

  @override
  String get roundWhoHint => 'Обери одного з вас';

  @override
  String get roundFlagAsk => 'Що це для тебе?';

  @override
  String roundScenarioEyebrow(int index) {
    return 'Сценарій $index';
  }

  @override
  String get roundScenarioYou => 'А що зробиш ти?';

  @override
  String roundSealedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count відповіді запечатано',
      many: '$count відповідей запечатано',
      few: '$count відповіді запечатано',
      one: '$count відповідь запечатано',
    );
    return '$_temp0';
  }

  @override
  String get roundSealedNote => 'Вони відкриються, коли ви обоє завершите.';

  @override
  String get deckOpen => 'Відкрити картку';

  @override
  String get deckNext => 'Наступна картка';

  @override
  String get deckToSummary => 'Що ми дізналися?';

  @override
  String get scalePickHint => 'Обери точку, найближчу до тебе';

  @override
  String get scaleMiddle => 'Якраз посередині';

  @override
  String get answerSeal => 'Запечатати й надіслати';

  @override
  String get lockedYourCopy => 'Твоя відповідь';

  @override
  String get readyMoment => 'Обидва конверти готові.';

  @override
  String get readyLead =>
      'Ви обоє відповіли. Відкрийте разом — якщо ви поруч, то в ту саму мить.';

  @override
  String get askTitle => 'Постав власне питання';

  @override
  String get introHowTitle => 'Як це працює';

  @override
  String introWithPartner(String name) {
    return 'Разом із: $name';
  }

  @override
  String get introSecret =>
      'Твій вибір прихований; далі черга твоєї половинки.';

  @override
  String get introTot1 => 'Швидкий раунд: торкнися або проведи — і далі.';

  @override
  String get introWho2 => 'Чи вкажете ви на ту саму людину?';

  @override
  String get introFlags2 => 'Червоний чи зелений? Встанови свій прапорець.';

  @override
  String get gamePackMixedShort => 'Усього потроху';

  @override
  String get introStepYouAnswer => 'Ти відповідаєш';

  @override
  String get introStepYouPick => 'Ти обираєш';

  @override
  String introStepThenPartner(String name) {
    return 'Потім — $name';
  }

  @override
  String get introStepReveal => 'Відкрийте разом';

  @override
  String get askLead =>
      'Напиши те, що тобі цікаво. Відкрийте відповіді, коли ви обоє відповісте.';

  @override
  String get askText => 'Письмова відповідь';

  @override
  String get askChoice => 'Варіанти';

  @override
  String get askBinary => 'Одне з двох';

  @override
  String askOption(int number) {
    return 'Варіант $number';
  }

  @override
  String get askAddOption => 'Додати варіант';

  @override
  String get askRemoveOption => 'Прибрати останній варіант';

  @override
  String get askSend => 'Надіслати питання';

  @override
  String get askRecent => 'Ваші питання';

  @override
  String get askEmpty => 'Хай перше питання буде від тебе.';

  @override
  String get askInvalid =>
      'Перевір питання й варіанти. Кожен варіант має бути іншим.';

  @override
  String get askPartnerRequired =>
      'Спершу з’єднайся зі своєю половинкою, щоб поділитися цим питанням.';

  @override
  String get askPremium => 'Власні питання доступні з Atcha+.';

  @override
  String get askExplorePremium => 'Переглянути Atcha+';

  @override
  String get askYourTurn => 'Твоя черга';

  @override
  String get askWaiting => 'Чекаємо на відповідь твоєї половинки';

  @override
  String get askRevealed => 'Відкрито разом';

  @override
  String get savedTitle => 'Збережені';

  @override
  String get savedLead => 'Відповіді, які ви хочете зберегти разом.';

  @override
  String get savedEmptyTitle => 'Місце для ваших улюблених.';

  @override
  String get savedEmptyBody =>
      'Торкнися закладки на відкритій відповіді. Відповіді вас обох зберігатимуться тут разом.';

  @override
  String get savedMore => 'Показати більше';

  @override
  String get todayTogetherTitle => 'Ще трохи нас';

  @override
  String get playHubGuidesTitle => 'Мандрівки';

  @override
  String get playHubGuidesSubtitle => 'Неспішно, крок за кроком, разом';

  @override
  String get playHubIdeasSubtitle => 'Невеличкі справи для вас двох';

  @override
  String playHubIdeasMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count ідеї',
      many: '+$count ідей',
      few: '+$count ідеї',
      one: '+$count ідея',
    );
    return '$_temp0';
  }

  @override
  String get playHubAskTitle => 'Постав власне питання';

  @override
  String get playHubAskBody =>
      'Напиши питання, яке крутиться в голові. Воно відкриється, коли ви обоє відповісте.';

  @override
  String get playHubSoloEyebrow => 'Спершу запроси';

  @override
  String get guideCategoryConversation => 'Бесіда';

  @override
  String get guideCategoryAppreciation => 'Вдячність';

  @override
  String get guideCategoryCommunication => 'Спілкування';

  @override
  String get guideCategoryTrust => 'Довіра';

  @override
  String get guideCategoryRepair => 'Примирення';

  @override
  String get guideCategoryRitual => 'Ритуал';

  @override
  String guideMinutes(int count) {
    return '$count хв';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кроку',
      many: '$count кроків',
      few: '$count кроки',
      one: '$count крок',
    );
    return '$_temp0';
  }

  @override
  String get guideCompletedBadge => 'Завершено';

  @override
  String get guideInProgressBadge => 'Триває';

  @override
  String get guidesTitle => 'Мандрівки';

  @override
  String get guidesLead =>
      'Короткі розмови й маленькі ритуали для вас двох, без поспіху. Кожна мандрівка — 5–15 хвилин.';

  @override
  String get guidesFeaturedEyebrow => 'На цей вечір';

  @override
  String get guidesContinueEyebrow => 'З того місця, де ви зупинилися';

  @override
  String get guidesLoadErrorTitle => 'Не вдалося завантажити мандрівки.';

  @override
  String get guidesEmptyTitle => 'Поки що немає мандрівок.';

  @override
  String get guidesEmptyMessage => 'Нові мандрівки з’являтимуться тут.';

  @override
  String get guideStepsTitle => 'Кроки';

  @override
  String get guideStepRead => 'Прочитайте разом';

  @override
  String get guideStepTogether => 'Зробіть разом';

  @override
  String get guideStepAnswer => 'Відповідайте обоє';

  @override
  String get guideStepAnswerHint =>
      'Відповіді відкриються, коли ви обоє напишете.';

  @override
  String get guideStart => 'Почати мандрівку';

  @override
  String get guideContinue => 'Продовжити';

  @override
  String get guideUnlock => 'Відкрити з Atcha+';

  @override
  String get guideLockedNote =>
      'Мандрівки відкриваються з Atcha+: від подяки до розмови після сварки — усі.';

  @override
  String get guideToneTitle => 'Пікантні питання зараз вимкнено.';

  @override
  String get guideToneMessage =>
      'Ця мандрівка прихована, бо хтось із вас вимкнув таке в Налаштуваннях. Якщо у вас обох увімкнено, вона знову з’явиться.';

  @override
  String get guideToneAction => 'Перейти до Налаштувань';

  @override
  String get guideNotFoundTitle => 'Цієї мандрівки вже немає.';

  @override
  String get guideLoadErrorTitle => 'Не вдалося завантажити мандрівку.';

  @override
  String get guideBackToGuides => 'Назад до мандрівок';

  @override
  String guideSessionProgress(int index, int total) {
    return '$index/$total';
  }

  @override
  String guideSessionProgressSemantics(int index, int total) {
    return 'Крок $index з $total';
  }

  @override
  String get guideReadEyebrow => 'Прочитайте';

  @override
  String get guideTogetherEyebrow => 'Разом';

  @override
  String get guideAnswerEyebrow => 'Лише твоя відповідь';

  @override
  String get guideNext => 'Далі';

  @override
  String get guideFinish => 'Завершити';

  @override
  String get guideTimerStart => 'Запустити таймер';

  @override
  String get guideTimerPause => 'Пауза';

  @override
  String get guideTimerResume => 'Продовжити';

  @override
  String get guideTimerDone => 'Час минув';

  @override
  String guideTimerSemantics(String time) {
    return 'Залишилося $time';
  }

  @override
  String get guideSealedTitle => 'Твою відповідь запечатано.';

  @override
  String guideSealedBody(String name) {
    return 'Щойно відповість $name, ви обоє її побачите. А поки можна йти далі.';
  }

  @override
  String get guideReadyTitle => 'Ви обоє відповіли.';

  @override
  String get guideReadyBody => 'Відкрийте відповіді разом, коли будете готові.';

  @override
  String get guideReveal => 'Відкрити відповіді';

  @override
  String get guideSave => 'Зберегти';

  @override
  String get guideSaved => 'Збережено';

  @override
  String get guideDoneTitle => 'Ви завершили разом.';

  @override
  String guideDoneBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count відповіді відкрито разом. Збережене чекає на вас у розділі «Ми».',
      many:
          '$count відповідей відкрито разом. Збережене чекає на вас у розділі «Ми».',
      few:
          '$count відповіді відкрито разом. Збережене чекає на вас у розділі «Ми».',
      one:
          '$count відповідь відкрито разом. Збережене чекає на вас у розділі «Ми».',
    );
    return '$_temp0';
  }

  @override
  String get guideWaitingTitle => 'Твою частину завершено.';

  @override
  String guideWaitingBody(String name) {
    return 'Щойно $name завершить, відповіді відкриються для вас обох.';
  }

  @override
  String guidePartnerProgress(String name, int done, int total) {
    return '$name · $done/$total';
  }

  @override
  String get guideBackToPlay => 'Повернутися до «Грати»';

  @override
  String get guideAnswersTitle => 'Ваші відповіді';

  @override
  String get themesTitle => 'Теми';

  @override
  String get themesLead =>
      'Оберіть тему й погляньте на неї ближче через ігри та мандрівки.';

  @override
  String get themesLoadErrorTitle => 'Не вдалося завантажити теми.';

  @override
  String get themePlayAsTitle => 'Грайте цю тему як';

  @override
  String get themeFullRound => 'Повний раунд';

  @override
  String get themeShortRound => 'Короткий раунд';

  @override
  String get themeGuidesTitle => 'Мандрівки цієї теми';

  @override
  String get themeLockedTitle => 'Ця тема — в Atcha+.';

  @override
  String get themeLockedBody =>
      'З Atcha+ усі теми, ігри й мандрівки відкриваються для вас обох.';

  @override
  String get themeNotFoundTitle => 'Цієї теми вже немає.';

  @override
  String get gameLimitTitle => 'На сьогодні все.';

  @override
  String get ideasFeaturedEyebrow => 'На цей тиждень';

  @override
  String get ideasShortShelf => 'Коротко й приємно';

  @override
  String get ideasShortShelfSubtitle => 'Менше години';

  @override
  String get ideasSavedShelf => 'Ваші збережені ідеї';

  @override
  String get ideasAllTitle => 'Усі ідеї';

  @override
  String ideasResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ідеї',
      many: '$count ідей',
      few: '$count ідеї',
      one: '$count ідея',
    );
    return '$_temp0';
  }

  @override
  String ideasMinutes(int count) {
    return '$count хв';
  }

  @override
  String ideasHours(int count) {
    return '$count год';
  }

  @override
  String get ideasBudgetFree => 'Безкоштовно';

  @override
  String get ideasBudgetLow => 'Недорого';

  @override
  String get ideasBudgetMid => 'Середній бюджет';

  @override
  String ideasLockedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ще $count ідеї з Atcha+',
      many: 'Ще $count ідей з Atcha+',
      few: 'Ще $count ідеї з Atcha+',
      one: 'Ще $count ідея з Atcha+',
    );
    return '$_temp0';
  }

  @override
  String get ideasLockedBody => 'Від вихідних утеч до сюрпризів удома.';

  @override
  String ideasSaveSemantics(String title) {
    return 'Зберегти: $title';
  }

  @override
  String ideasUnsaveSemantics(String title) {
    return 'Збережено: $title. Торкнися, щоб прибрати.';
  }

  @override
  String get ideasFiltersLabel => 'Фільтри';

  @override
  String askFor(String name) {
    return 'Для: $name';
  }

  @override
  String get askFormatLabel => 'Як ви відповідатимете?';

  @override
  String get askLockedSample =>
      'Коли уявляєш, як ми старіємо разом, що спадає на думку першим?';

  @override
  String get askAskedByYou => 'Твоє питання';

  @override
  String askAskedByPartner(String name) {
    return 'Запитує $name';
  }

  @override
  String get askSoloLead =>
      'Коли твоя половинка приєднається, питання ходитимуть між вами двома.';

  @override
  String get memoriesTitle => 'Ваша історія';

  @override
  String memoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count спогаду',
      many: '$count спогадів',
      few: '$count спогади',
      one: '$count спогад',
    );
    return '$_temp0';
  }

  @override
  String memoriesPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String get memoriesOnlyYou => 'Бачите лише ви двоє';

  @override
  String get memoriesAdd => 'Додати спогад';

  @override
  String get memoriesEmptyTitle => 'Збережіть разом свій перший спогад.';

  @override
  String get memoriesEmptyBody =>
      'Фото, кілька рядків, маленький день. Усе, що ви збережете тут, бачите лише ви двоє.';

  @override
  String get memoriesEmptyAction => 'Додати перший спогад';

  @override
  String get memoriesLoadErrorTitle => 'Не вдалося завантажити ваші спогади.';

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
    return 'Фото $index з $total';
  }

  @override
  String memoryStorySignature(String name) {
    return '— $name';
  }

  @override
  String get memoryOpenPhotos => 'Відкрити фото на весь екран';

  @override
  String usSinceDate(String date) {
    return 'Від $date';
  }

  @override
  String get usUpcomingTitle => 'Незабаром';

  @override
  String get usDatesEmptyTitle => 'Дні, які варто пам’ятати';

  @override
  String get usDatesEmptyBody =>
      'Додайте дні народження, вашу річницю й особливі для вас дні. Вони з’являтимуться тут, коли наближатимуться.';

  @override
  String get usDatesEmptyAction => 'Додати дату';

  @override
  String get usDateAdd => 'Нова дата';

  @override
  String usCountdownDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'днів',
      few: 'дні',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String usCountdownMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'місяця',
      many: 'місяців',
      few: 'місяці',
      one: 'місяць',
    );
    return '$_temp0';
  }

  @override
  String usCountdownSemantics(String title, String date, String distance) {
    return '$title, $date, $distance';
  }

  @override
  String get usMemoriesEmptyTitle => 'Тут житиме ваш перший спогад';

  @override
  String get usMemoriesEmptyBody =>
      'Фото, місце, речення. Те, що ви зберігаєте, бачите лише ви двоє.';

  @override
  String usInsightsAnsweredLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'питання ви відповіли разом',
      many: 'питань ви відповіли разом',
      few: 'питання ви відповіли разом',
      one: 'питання ви відповіли разом',
    );
    return '$_temp0';
  }

  @override
  String get usInsightsEarly =>
      'Дайте разом відповідь ще на кілька питань — і тут з’являться маленькі нотатки про вас двох.';

  @override
  String get timelineGuide => 'Мандрівка';

  @override
  String get timelineAsk => 'Ваше власне питання';

  @override
  String insightsMonthDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Цього місяця ви обоє відповідали $count дня.',
      many: 'Цього місяця ви обоє відповідали $count днів.',
      few: 'Цього місяця ви обоє відповідали $count дні.',
      one: 'Цього місяця ви обоє відповідали $count день.',
      zero: 'Перша спільна відповідь цього місяця вже чекає на вас.',
    );
    return '$_temp0';
  }

  @override
  String insightsThemesThisMonth(String pack) {
    return 'Цього місяця ви найбільше говорили про тему «$pack».';
  }

  @override
  String insightsLearnedSentence(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ви дізналися одне про одного $count нової речі.',
      many: 'Ви дізналися одне про одного $count нових речей.',
      few: 'Ви дізналися одне про одного $count нові речі.',
      one: 'Ви дізналися одне про одного $count нову річ.',
    );
    return '$_temp0';
  }

  @override
  String get savedUnsave => 'Прибрати зі збережених';

  @override
  String get savedRemoved => 'Прибрано зі збережених.';

  @override
  String get savedUndo => 'Повернути';

  @override
  String savedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count відповіді',
      many: '$count відповідей',
      few: '$count відповіді',
      one: '$count відповідь',
    );
    return '$_temp0';
  }

  @override
  String get savedOpen => 'Відкрити відповіді';

  @override
  String get datesAnniversaryHint => 'Дата початку — в Налаштуваннях';

  @override
  String datesDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'дня',
      many: 'днів',
      few: 'дні',
      one: 'день',
    );
    return '$_temp0';
  }

  @override
  String get datesFieldKind => 'Що це за день?';

  @override
  String get datesLater => 'Згодом';

  @override
  String get datesNextUp => 'Наступне';

  @override
  String get datesPastSection => 'Минулі';

  @override
  String get datesRecurringHint => 'Якщо вимкнено, нагадаємо лише раз.';

  @override
  String get datesThisMonth => 'Цього місяця';

  @override
  String get datesTodayCheer => 'Сьогодні ваш день.';

  @override
  String datesYearCount(int count) {
    return '$count-й рік';
  }

  @override
  String welcomePage(int page, int total) {
    return 'Історія $page з $total';
  }

  @override
  String get lockedWaitEyebrow => 'Поки чекаєш';

  @override
  String get lockedWaitPlayTitle => 'Гра на двох';

  @override
  String get lockedWaitPlayBody =>
      'Почни короткий раунд; твоя половинка зіграє, коли настане її черга.';

  @override
  String get lockedWaitMemoryTitle => 'Додай спогад';

  @override
  String get lockedWaitMemoryBody =>
      'Хай фото з сьогоднішнього дня залишиться у вашій історії.';

  @override
  String get premiumForBoth => 'Одна підписка — для вас обох.';

  @override
  String premiumForBothDetail(String name) {
    return 'Платити окремо не потрібно: $name теж має доступ.';
  }

  @override
  String get premiumForBothSolo =>
      'Коли твоя половинка приєднається, усе відкриється і для неї.';

  @override
  String get premiumFeaturesTitle => 'З Atcha+';

  @override
  String get premiumFeatIdeas => 'Усі ідеї для побачень';

  @override
  String get premiumFeatIdeasDetail => 'Удома, надворі чи на відстані';

  @override
  String get premiumMonthlyDetail => 'Поновлюється щомісяця';

  @override
  String get premiumYearlyDetail => 'Поновлюється раз на рік';

  @override
  String get premiumPendingTitle => 'Очікує на підтвердження';

  @override
  String get premiumErrorTitle => 'Покупку не завершено';

  @override
  String get premiumRestoreTitle => 'Підписку не знайдено';

  @override
  String get premiumSuccessEyebrow => 'Вітаємо';

  @override
  String get premiumActiveUnlocked => 'Відкрито для вас обох';

  @override
  String premiumActiveManagedBy(String name) {
    return 'Підпискою керує $name.';
  }

  @override
  String get settingsHeaderEdit => 'Редагувати профіль';

  @override
  String settingsCoupleNames(String you, String partner) {
    return '$you & $partner';
  }

  @override
  String get settingsSectionRelationship => 'Ваші стосунки';

  @override
  String get settingsSectionAccount => 'Обліковий запис';

  @override
  String get settingsNotifSummaryAsk => 'Ще не дозволено';

  @override
  String get settingsFlirtyExplain =>
      'Твій вибір приватний. Якщо хтось із вас вимкне пікантні питання, вони зупиняться для обох.';

  @override
  String get settingsFlirtyYou => 'Ти';

  @override
  String get settingsFlirtyStateOn => 'Увімкнено';

  @override
  String get settingsFlirtyStateOff => 'Вимкнено';

  @override
  String get settingsFlirtyStateHidden => 'Приватно';

  @override
  String get settingsLicenses => 'Ліцензії та подяки';

  @override
  String get settingsLicensesDetail => 'Шрифти, ілюстрації та відкритий код';

  @override
  String get settingsPremiumTeaser =>
      'Усі три з «Сьогодні», усі ігри й мандрівки';

  @override
  String get settingsPremiumActiveDetail => 'Відкрито для вас обох';

  @override
  String get profileTitle => 'Твій профіль';

  @override
  String get profileAddPhoto => 'Додати фото';

  @override
  String get profileChangePhoto => 'Змінити фото';

  @override
  String get profileRemovePhoto => 'Прибрати фото';

  @override
  String profilePhotoPrivacy(String name) {
    return 'Твоє фото бачить лише $name.';
  }

  @override
  String get profilePhotoPrivacySolo =>
      'Твоє фото бачитиме лише твоя половинка.';

  @override
  String get profilePhotoClean =>
      'Перед завантаженням ми прибираємо з фото геолокацію та інші приховані дані.';

  @override
  String get profileUploading => 'Завантажуємо фото…';

  @override
  String get profilePhotoUpdated => 'Фото оновлено.';

  @override
  String get profilePhotoRemoved => 'Фото прибрано.';

  @override
  String get profilePhotoDenied =>
      'Atcha HS не має доступу до твоїх фото. Дозволити можна в налаштуваннях телефона.';

  @override
  String get profilePhotoUnreadable =>
      'Це фото не відкривається. Спробуй інше.';

  @override
  String get profilePhotoTooLarge => 'Це фото завелике. Спробуй менше.';

  @override
  String get profileRemoveTitle => 'Прибрати фото?';

  @override
  String get profileRemoveBody => 'Замість нього буде твоя перша літера.';

  @override
  String get profileRemoveConfirm => 'Прибрати';

  @override
  String get profilePhotoLabel => 'Твоє фото профілю';

  @override
  String get profileEditPhotoLabel => 'Змінити фото';

  @override
  String get profileSectionAbout => 'Про тебе';

  @override
  String get notifLead => 'Лише те, що важливо вам двом. Решта — тиша.';

  @override
  String get notifGrantedTitle => 'Увімкнено на цьому телефоні';

  @override
  String get notifGrantedDetail => 'Обери нижче, які сповіщення отримувати.';

  @override
  String get notifDeniedNote =>
      'Ці налаштування чекатимуть, доки ти не дозволиш сповіщення на телефоні.';

  @override
  String get pushPromptEyebrow => 'Відповіді відкрито';

  @override
  String get connectedNextEyebrow => 'Що на вас чекає тепер';

  @override
  String get connectedNextDaily => 'Питання дня чекає на вас обох';

  @override
  String get connectedNextPlay => 'Ігри для вас двох відкрито';

  @override
  String get connectedNextUs =>
      'Ваші спогади й дати збиратимуться в розділі «Ми»';

  @override
  String get settingsSectionAppearance => 'Вигляд';

  @override
  String get settingsThemeRed => 'Бордо';

  @override
  String get settingsThemeRedDetail => 'Нічне вино, троянда й слонова кістка';

  @override
  String get settingsThemeYellow => 'Сонце';

  @override
  String get settingsThemeYellowDetail => 'Мед, персик і крем';

  @override
  String get settingsThemeNote => 'Змінюється лише на цьому пристрої.';

  @override
  String get legalPrivacy => 'Політика конфіденційності';

  @override
  String get legalTerms => 'Умови користування';

  @override
  String get connectedSharedSpace => 'Тепер у вас один спільний простір.';

  @override
  String get authServerFailed =>
      'Зараз не вдалося надіслати код. Спробуй ще раз за кілька хвилин.';

  @override
  String get gameStartMixed => 'Почати мікс';

  @override
  String gameStartWithTheme(String theme) {
    return 'Почати · $theme';
  }

  @override
  String get gameThemeOptional => 'Тема';

  @override
  String get premiumPrivateBeta => 'Доступ до закритої бети';

  @override
  String get navExplore => 'Відкривати';

  @override
  String get navDiscuss => 'Розмова';

  @override
  String get navTimeline => 'Історія';

  @override
  String reactionChipSemantics(String emoji, int count, String who) {
    return '$emoji, $count: $who';
  }

  @override
  String get reactionAdd => 'Додати реакцію';

  @override
  String get reactionPickerTitle => 'Обери реакцію';

  @override
  String get reactionTypeHint => 'Введи будь-який інший емодзі';

  @override
  String get reactionGroupLove => 'Любов';

  @override
  String get reactionGroupLaugh => 'Сміх';

  @override
  String get reactionGroupFeel => 'Почуття';

  @override
  String get reactionGroupThink => 'Роздуми';

  @override
  String get reactionGroupHands => 'Руки';

  @override
  String get reactionGroupParty => 'Свято';

  @override
  String get reactionGroupThings => 'Дрібнички';

  @override
  String get discussNotFoundTitle => 'Цієї розмови тут уже немає';

  @override
  String get discussNotFoundBody =>
      'Можливо, її прибрано або вона вже не у вашому спільному просторі.';

  @override
  String get discussAnswerFirst =>
      'Спершу відповідай. Потім тут буде видно обидві відповіді та вашу розмову.';

  @override
  String get discussAnswerAction => 'Відповісти';

  @override
  String get discussKindDaily => 'Питання дня';

  @override
  String get discussKindCustom => 'Ваше питання';

  @override
  String get discussKindGuide => 'Мандрівка';

  @override
  String get discussKindQuiz => 'Квіз';

  @override
  String get discussKindGame => 'Гра';

  @override
  String discussPartnerPending(String name) {
    return '$name: ще немає відповіді';
  }

  @override
  String get discussPartnerPendingShort => 'чекаємо';

  @override
  String get discussSame => 'Ви на одній хвилі';

  @override
  String get discussDifferent => 'Різний вибір';

  @override
  String get discussThreadEmpty => 'Тут ще ніхто не писав. Скажи перше слово.';

  @override
  String get discussToday => 'Сьогодні';

  @override
  String get discussYesterday => 'Учора';

  @override
  String get discussThreadLabel => 'Розмова';

  @override
  String get discussRetry => 'Надіслати ще раз';

  @override
  String get discussFailedRetry => 'Не надіслано · Спробувати ще раз';

  @override
  String get discussSending => 'Надсилаємо…';

  @override
  String get discussSend => 'Надіслати';

  @override
  String get discussSaved => 'Збережені';

  @override
  String get discussSubtitle => 'На що ви відповіли разом і що про це сказали.';

  @override
  String get discussFilterAll => 'Усе';

  @override
  String get discussFilterQuestions => 'Питання';

  @override
  String get discussFilterQuizzes => 'Квізи';

  @override
  String get discussFilterGames => 'Ігри';

  @override
  String get discussEmptyTitle => 'Тут поки порожньо';

  @override
  String get discussEmptyBody =>
      'Відповідайте на питання дня — і воно з’явиться тут, готове до розмови.';

  @override
  String get discussEmptyFilteredBody => 'Такого поки немає.';

  @override
  String discussMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повідомлення',
      many: '$count повідомлень',
      few: '$count повідомлення',
      one: '$count повідомлення',
    );
    return '$_temp0';
  }

  @override
  String get todayQuizLabel => 'Квіз дня';

  @override
  String get todayGameLabel => 'Гра дня';

  @override
  String todayRoundWaiting(String name) {
    return 'Чекаємо: $name';
  }

  @override
  String get todayRoundDone => 'Результати відкрито';

  @override
  String get todayRoundNeedsPartner =>
      'Коли твоя половинка приєднається, тут щодня на вас чекатимуть квіз і гра.';

  @override
  String get todayRoundNone =>
      'Сьогодні не вдалося підготувати. Більше — в розділі «Відкривати».';

  @override
  String get introSideBySide =>
      'Кожен відповідає за себе; наприкінці побачите все поруч.';

  @override
  String get exploreQuizzesTitle => 'Квізи';

  @override
  String get exploreQuizzesSubtitle =>
      'По п’ять питань. Наприкінці побачите відповіді поруч.';

  @override
  String get exploreGamesTitle => 'Ігри';

  @override
  String get exploreGamesSubtitle =>
      'П’ять швидких виборів. Чи будете ви на одному боці?';

  @override
  String get bizPremiumTitle => 'Atcha+';

  @override
  String get bizPremiumActive => 'Відкрито для вас обох.';

  @override
  String get bizPremiumUpsell =>
      'Усі три з «Сьогодні», увесь розділ «Відкривати».';

  @override
  String get todayQuestionLabel => 'Питання дня';

  @override
  String get roundPrevious => 'Назад';

  @override
  String get roundSkip => 'Пропустити';

  @override
  String get roundFinish => 'Завершити';

  @override
  String get roundSkippedTitle => 'Деякі питання без відповіді';

  @override
  String roundSkippedBody(int count) {
    return 'Пропущено питань: $count. Завершити все одно?';
  }

  @override
  String get roundReturn => 'Повернутися';

  @override
  String get memoryConversation => 'Поговоріть про цей спогад';

  @override
  String get settingsNotifMessages => 'Повідомлення';

  @override
  String get settingsNotifMemories => 'Спогади';

  @override
  String get settingsNotifReactions => 'Реакції';

  @override
  String get discussOlderMessages => 'Попередні повідомлення';

  @override
  String get memoriesOlder => 'Попередні спогади';

  @override
  String get messageComposerHint => 'Напиши повідомлення…';

  @override
  String todayQuizInvitation(String topic) {
    return '$topic · Маленькі відкриття';
  }

  @override
  String todayGameInvitation(String topic) {
    return '$topic · Слухай серце';
  }

  @override
  String get settingsNotifReminderHour => 'Час нагадування';

  @override
  String settingsNotifReminderAt(String hour) {
    return '$hour:00';
  }

  @override
  String get waitingRoomTitle => 'Твою частину завершено';

  @override
  String waitingRoomBody(String name) {
    return 'Коли $name приєднається, ваші відповіді відкриються разом. А поки що:';
  }

  @override
  String get waitingRoomBodyAnonymous =>
      'Коли твоя половинка приєднається, ваші відповіді відкриються разом. А поки що:';

  @override
  String get waitingRoomAnswerFirst =>
      'Спершу залиш свою відповідь на питання дня; вона відкриється разом із відповіддю половинки, коли та приєднається.';

  @override
  String get waitingRoomShare => 'Поділитися запрошенням';

  @override
  String get waitingRoomIdea => 'Зберегти ідею для побачення';

  @override
  String get waitingRoomDate =>
      'Додати дату початку стосунків або особливий день';

  @override
  String get dailySkip => 'Пропустити це питання';

  @override
  String get dailySkipTitle => 'Пропустимо це?';

  @override
  String get dailySkipBody =>
      'Замість нього з’явиться нове питання для вас обох. Пропускати можна одне питання на день.';

  @override
  String get dailySkipAnother => 'Показати інше питання';

  @override
  String get dailySkipNotForUs => 'Не для нас';

  @override
  String get dailySkipNotForUsDetail =>
      'Воно більше вам не трапиться, а наша команда контенту це побачить.';

  @override
  String get failureAlreadyAnswered =>
      'На це питання вже є відповідь, тож його не можна пропустити.';

  @override
  String get failureSkipLimit =>
      'Сьогодні ви вже пропустили одне питання. Завтра буде нове.';

  @override
  String get failureNotToday => 'Це вже не питання дня. Онови сторінку.';

  @override
  String get failureQuestionChanged =>
      'Питання дня щойно змінилося. Повернися, щоб побачити нове.';

  @override
  String get whyTitle => 'Чому це питання?';

  @override
  String whyConstructBody(String construct) {
    String _temp0 = intl.Intl.selectLogic(construct, {
      'curiosity': 'Невелике цікаве питання, щоб знову пізнати одне одного.',
      'self_disclosure':
          'Поділитися частинкою себе; коли це взаємно, це може зближувати.',
      'responsiveness': 'Важлива не так відповідь, як те, як її приймають: бути почутим і зрозумілим.',
      'capitalization':
          'Разом радіти доброму — так гарні моменти стають помітнішими.',
      'appreciation': 'Назвати словами дрібні прояви турботи, які ти помічаєш.',
      'self_expansion': 'Разом мріяти про нове й захопливе або пробувати його.',
      'repair':
          'Поговорити про те, як ви знову знаходите одне одного після напруги.',
      'shared_meaning':
          'Поговорити про ваші мрії, ритуали й те, що робить вас «нами».',
      'family_boundaries':
          'Поговорити про «ми», яке ви будуєте між двома родинами.',
      'play': 'Разом сміятися й розважатися — теж частина стосунків.',
      'sexual_communication':
          'Уміти говорити про близькість спокійно й з повагою.',
      'other': 'Невелике цікаве питання, щоб знову пізнати одне одного.',
    });
    return '$_temp0';
  }

  @override
  String get whyNoEvidence =>
      'Ми не пов’язували це питання з дослідженням; воно тут для розмови й задоволення.';

  @override
  String revealBridge(String followup) {
    String _temp0 = intl.Intl.selectLogic(followup, {
      'capitalize': 'Порадійте добрій новині: що було найкращим?',
      'validate': 'Перш ніж щось розв’язувати: скажи одним реченням, що ти зрозумів(-ла).',
      'curiosity': 'Цікаво, чому саме такий вибір?',
      'action': 'Хочете перетворити це на маленький крок цього тижня?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get microUnderstood => 'Я тебе чую';

  @override
  String get microDidntKnow => 'Я цього не знав(-ла)';

  @override
  String get microCurious => 'Розкажи більше';

  @override
  String get microFeelsGood => 'Мені від цього добре';

  @override
  String get microSent => 'Надіслано в розмову';

  @override
  String get settingsSafety => 'Допомога й безпека';

  @override
  String get safetyLead =>
      'Atcha HS — це не терапія і не консультація. Питання допомагають почати розмову; вони не оцінюють ваші стосунки й не ставлять діагнозів.';

  @override
  String get safetyProfessional =>
      'Коли щось дається важко, розмова з психологом чи сімейним терапевтом може бути добрим кроком.';

  @override
  String get premiumFreeTitle => 'Завжди безкоштовно';

  @override
  String get premiumFreeList =>
      'Щодня одна річ із «Сьогодні» · Гра тижня · Розмови та всі діалоги · Спогади й фото · «Цього дня» · Важливі дні та плани · Наш рік і Капсула часу · Персоналізація, безпека й налаштування акаунта · Експорт даних';

  @override
  String premiumYearlyRenewal(String price, String date) {
    return 'Разом $price, раз на рік. Якщо почнеш сьогодні, поновиться $date; із безкоштовним пробним періодом перший платіж буде після нього.';
  }

  @override
  String premiumMonthlyRenewal(String price, String date) {
    return '$price, раз на місяць. Якщо почнеш сьогодні, поновиться $date.';
  }

  @override
  String get ideasNoneTitle => 'Поки що немає ідей для показу.';

  @override
  String get ideasNoneMessage =>
      'Ідеї скоро з’являться тут. Зазирни трохи згодом.';

  @override
  String get ideasShelfError => 'Не вдалося завантажити ідеї для побачень.';

  @override
  String get ideasShelfEmpty => 'Поки що немає ідей для побачень.';

  @override
  String get planMake => 'Скласти план';

  @override
  String get planOpen => 'Відкрити ваш план';

  @override
  String get planEditTitle => 'Ваш план';

  @override
  String get planEditLead =>
      'Усе необов’язково. Додайте, що знаєте; решта зачекає.';

  @override
  String get planVenueLabel => 'Місце';

  @override
  String get planVenueHint => 'Додай місце: кав’ярня, парк, удома…';

  @override
  String get planWhenLabel => 'Коли?';

  @override
  String get planWhenDate => 'Обрати день';

  @override
  String get planWhenThisWeek => 'Цього тижня';

  @override
  String get planWhenThisWeekend => 'Ці вихідні';

  @override
  String get planWhenNextWeek => 'Наступного тижня';

  @override
  String get planDatePickerTitle => 'Який день?';

  @override
  String get planPhotoLabel => 'Фото';

  @override
  String get planPhotoAdd => 'Додати фото';

  @override
  String get planPhotoReplace => 'Замінити';

  @override
  String get planPhotoRemove => 'Прибрати';

  @override
  String get planPhotoSemantics => 'Фото вашого плану';

  @override
  String get planRemindLabel => 'Нагадати напередодні';

  @override
  String get planBroadNote =>
      'Оберіть точний день — і ми нагадаємо напередодні.';

  @override
  String get planSave => 'Зберегти план';

  @override
  String get planEyebrow => 'Ваш план';

  @override
  String get planEdit => 'Змінити';

  @override
  String get planNoDetails =>
      'Збережено, більше поки нічого. Додайте день, місце чи фото, якщо хочете.';

  @override
  String get planRemindOn => 'Нагадування напередодні';

  @override
  String get planRemindOff => 'Без нагадування';

  @override
  String get planPast => 'Час цього плану минув.';

  @override
  String get planMissingNotice =>
      'Цього плану вже немає. Ось ваші ідеї для побачень.';

  @override
  String get planForget => 'Прибрати план';

  @override
  String get planForgetConfirmTitle => 'Прибрати цей план?';

  @override
  String get planForgetConfirmBody =>
      'Ідея зникне зі збережених; додані місце, день і фото буде видалено.';

  @override
  String get planShelfTitle => 'Ваші плани';

  @override
  String get togetherKindQuiz => 'Квіз';

  @override
  String get togetherKindGame => 'Гра';

  @override
  String get togetherKindGuide => 'Мандрівка';

  @override
  String togetherPartnerStarted(String name) {
    return '$name: почато · твоя черга';
  }

  @override
  String get togetherYouStarted => 'Продовж із того місця, де зупинився(-лася)';

  @override
  String togetherPartnerNext(String name) {
    return 'Ти завершив(-ла) · далі $name';
  }

  @override
  String get togetherResultsReady => 'Відповіді готові до відкриття';

  @override
  String togetherSemantics(String kind, String title, String status) {
    return '$kind: $title. $status';
  }

  @override
  String get guideHowTitle => 'Як це працює';

  @override
  String guideHowAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Кожен самостійно відповідає на $count питання.',
      many: 'Кожен самостійно відповідає на $count питань.',
      few: 'Кожен самостійно відповідає на $count питання.',
      one: 'Кожен самостійно відповідає на $count питання.',
    );
    return '$_temp0 Відповіді відкриються разом, коли ви обоє відповісте.';
  }

  @override
  String guideHowTogether(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кроку ви робите разом:',
      many: '$count кроків ви робите разом:',
      few: '$count кроки ви робите разом:',
      one: '$count крок ви робите разом:',
    );
    return '$_temp0 поруч або на дзвінку, розмовляючи.';
  }

  @override
  String guideHowTime(int minutes) {
    return 'Загалом близько $minutes хв. Можна будь-коли зробити паузу й продовжити пізніше.';
  }

  @override
  String get guideHowDone =>
      'Мандрівку завершено, коли відкриються відповіді вас обох; вона лишається в «Розмові».';

  @override
  String guideAnswerInstruction(String name) {
    return 'Напиши власну відповідь. $name поки її не бачить; вона відкриється, коли ви обоє відповісте.';
  }

  @override
  String guidePartnerNotStarted(String name) {
    return '$name: ще не почато';
  }

  @override
  String guidePartnerAnswering(String name, int done, int total) {
    return '$name: відповідає · $done/$total';
  }

  @override
  String guidePartnerDone(String name) {
    return '$name: відповіді завершено';
  }

  @override
  String get discussUnreadSemantics => 'Нове повідомлення';

  @override
  String get premiumFeatToday => 'Усе «Сьогодні»';

  @override
  String get premiumFeatTodayDetail => 'Питання, квіз і гра — усі три щодня';

  @override
  String get premiumFeatExplore => 'Увесь розділ «Відкривати»';

  @override
  String get premiumFeatExploreDetail =>
      'Усі ігри, вікторини й подорожі, власні запитання та особливі пакети';

  @override
  String get premiumFeatNew => 'Новий вміст Atcha+';

  @override
  String get premiumFeatNewDetail =>
      'Нові теми й мандрівки, щойно вони з’являються';

  @override
  String get atchaPlus => 'Atcha+';

  @override
  String get todayLockedStatus => 'Відкривається з Atcha+';

  @override
  String todayLockedSemantics(String title) {
    return '$title. Потрібен Atcha+. Торкнися, щоб переглянути Atcha+.';
  }

  @override
  String get todayFreeNote =>
      'Сьогодні для вас відкрита одна; усі три — з Atcha+.';

  @override
  String get exploreLockedTitle => 'Розділ «Відкривати» доступний з Atcha+';

  @override
  String get exploreLockedBody =>
      'Ігри, квізи, мандрівки та ідеї для побачень відкриваються для вас обох з Atcha+. Тут можна роззирнутися.';

  @override
  String previewPaywallNote(String date) {
    return 'Ваш триденний вітальний доступ завершується $date. Після цього одна активність із «Сьогодні» лишиться відкритою; з Atcha+ — усе.';
  }

  @override
  String get previewTitle => 'Вітальний доступ активний';

  @override
  String get personalizationTitle => 'Для вас';

  @override
  String get personalizationLead =>
      'Кілька необов’язкових уподобань. Вибір вас обох спрямовує пропозиції, і лишається місце для інших тем.';

  @override
  String get personalizationStage => 'Ваші стосунки зараз';

  @override
  String get personalizationOptional =>
      'Необов’язково; можна змінити будь-коли.';

  @override
  String get stageDiscovering => 'Ми щойно почали';

  @override
  String get stageEstablished => 'Ми давно разом';

  @override
  String get stageCommitted => 'Заручені / одружені';

  @override
  String get stageLongDistance => 'На відстані';

  @override
  String get personalizationTopics => 'Теми, які тобі цікаві';

  @override
  String get personalizationTopicsNote =>
      'До шести тем. Твій вибір по одній темі половинка не бачить.';

  @override
  String get personalizationSaved => 'Уподобання збережено.';

  @override
  String get memoryResurfacingTitle => 'Цього ж дня';

  @override
  String get memoryResurfacingLead =>
      'Спогади з цього самого дня в попередні роки.';

  @override
  String get reportTitle => 'Поскаржитися';

  @override
  String get reportLead =>
      'Ця скарга приватна й не надсилає половинці жодних сповіщень. Це не служба екстреної допомоги.';

  @override
  String get reportReason => 'Чому ти скаржишся?';

  @override
  String get reportHarassment => 'Образи чи переслідування';

  @override
  String get reportCoercion => 'Тиск чи погрози';

  @override
  String get reportSexual => 'Небажаний сексуальний вміст';

  @override
  String get reportSpam => 'Спам';

  @override
  String get reportOther => 'Інша причина';

  @override
  String get reportDetail => 'Хочеш щось додати? (Необов’язково)';

  @override
  String get reportSubmit => 'Надіслати скаргу';

  @override
  String get reportSent => 'Скаргу отримано. Твоя половинка її не побачить.';

  @override
  String get legalAcceptanceTitle => 'Перш ніж почати';

  @override
  String get legalAcceptanceAdult => 'Мені 18 або більше років.';

  @override
  String get legalAcceptanceTerms => 'Я приймаю Умови користування.';

  @override
  String get legalAcceptancePrivacy =>
      'Можеш прочитати нашу Політику конфіденційності. Це підтвердження не є згодою на маркетинг.';

  @override
  String get legalAcceptanceContinue => 'Підтвердити й продовжити';

  @override
  String get inboxTitle => 'Сповіщення';

  @override
  String get inboxLead => 'Останнє від твоєї половинки й те, що чекає на тебе.';

  @override
  String get inboxEmptyTitle => 'Нових сповіщень немає.';

  @override
  String get inboxEmptyBody =>
      'Коли половинка напише, відповість чи штовхне тебе, ти побачиш це тут.';

  @override
  String get inboxLoadError => 'Не вдалося завантажити сповіщення.';

  @override
  String get inboxMore => 'Показати давніші';

  @override
  String get inboxBell => 'Сповіщення';

  @override
  String inboxBellUnread(int count) {
    return 'Сповіщення, непрочитаних: $count';
  }

  @override
  String get inboxUnavailable => 'Цього вже немає; відкриваємо розділ.';

  @override
  String inboxMessageOne(String name) {
    return '$name: нове повідомлення для тебе';
  }

  @override
  String inboxMessageMany(String name, int count) {
    return '$name: нових повідомлень — $count';
  }

  @override
  String inboxMemoryMessage(String name) {
    return '$name: коментар до спогаду';
  }

  @override
  String inboxMemoryAdded(String name) {
    return '$name: новий спогад';
  }

  @override
  String inboxAnswered(String name) {
    return '$name: є відповідь на питання дня';
  }

  @override
  String get inboxRevealed => 'Ваші відповіді відкрилися разом';

  @override
  String inboxReacted(String name) {
    return '$name: реакція на твою відповідь';
  }

  @override
  String inboxAsked(String name) {
    return '$name: питання для тебе';
  }

  @override
  String inboxGameStarted(String name) {
    return '$name: нова гра почалася';
  }

  @override
  String inboxGameTurn(String name) {
    return '$name: хід завершено · твоя черга';
  }

  @override
  String get inboxGameResults => 'Результати гри відкрито';

  @override
  String inboxGuideStarted(String name) {
    return '$name: нова мандрівка почалася';
  }

  @override
  String inboxGuideTurn(String name) {
    return '$name: кроки мандрівки завершено · твоя черга';
  }

  @override
  String get inboxGuideResults => 'Ваші відповіді в мандрівці відкрито';

  @override
  String inboxNudge(String name) {
    return '$name: штовхає тебе';
  }

  @override
  String inboxJoined(String name) {
    return '$name: тепер ви вдвох';
  }

  @override
  String inboxPremium(String name) {
    return '$name: Atcha+ відкрито для вас обох';
  }

  @override
  String get inboxPlan => 'Ваш план наближається';

  @override
  String get inboxDate => 'Наближається важливий день';

  @override
  String get inboxOther => 'Є щось нове';

  @override
  String get strengthenTitle =>
      'Як ця активність допомагає зміцнити ваші стосунки?';

  @override
  String settingsTogetherDays(String name, int days) {
    return '$name і ти разом — днів: $days.';
  }

  @override
  String get settingsSectionLegal => 'Правова інформація';

  @override
  String get settingsNotifEnabled => 'Отримувати сповіщення';

  @override
  String get settingsNotifActivities => 'Активності';

  @override
  String get settingsNotifPlans => 'Плани й важливі дні';

  @override
  String get settingsUnlinkPartner => 'Роз’єднатися з половинкою';

  @override
  String get inboxWeeklyReport => 'Ваш тижневий підсумок готовий.';

  @override
  String memoryEditedBy(String name) {
    return 'змінено: $name';
  }

  @override
  String get strengthenDone => 'Зрозуміло';

  @override
  String askHintWith(String nameWith) {
    return 'Напиши питання для вас обох: ти і $nameWith відповісте разом.';
  }

  @override
  String get askHintHearts =>
      'Напиши твердження; кожен ставить від 1 до 5 сердець.';

  @override
  String get askHintRank =>
      'Що впорядковуватимемо? Напиши й додай пункти нижче.';

  @override
  String get askKindQuestion => 'Питання';

  @override
  String get askKindHearts => 'Скільки сердець?';

  @override
  String get askKindRank => 'Упорядкуй';

  @override
  String inboxDuelInvite(String name) {
    return '$name: запрошення на Дуель тижня';
  }

  @override
  String get todayExploreCta => 'Більше ігор чекає в розділі «Відкривати»';

  @override
  String get historyAnswerLabel => 'Відповідь';

  @override
  String get duelDuelWeek => 'Дуель тижня';

  @override
  String get duelDuelWeek2 => 'ДУЕЛЬ ТИЖНЯ';

  @override
  String duelOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count варіанта',
      many: '$count варіантів',
      few: '$count варіанти',
      one: '$count варіант',
    );
    return '$_temp0';
  }

  @override
  String get duelAreBothHere => 'Ви обоє тут';

  @override
  String duelJoinedWaitingFor(String partner) {
    return 'Ти тут · чекаємо: $partner';
  }

  @override
  String duelJoinedWaitingFor2(String partner) {
    return '$partner: уже тут · чекає на тебе';
  }

  @override
  String get duelWaitingForBoth => 'Чекаємо на вас обох';

  @override
  String get duelDuelStartsWhenAre =>
      'Дуель почнеться, коли ви обоє будете тут. Кожен раунд іде далі, коли ви обираєте той самий бік.';

  @override
  String get duelAgree => 'Ви погодилися';

  @override
  String duelDifferPickAgainUntil(String value, String partner, String value2) {
    return 'Різний вибір: ти — «$value», $partner — «$value2». Обирайте знову, доки не погодитеся.';
  }

  @override
  String duelChoosing(String partner) {
    return '$partner: обирає…';
  }

  @override
  String duelPickedTurn(String partner) {
    return '$partner: вибір зроблено, твоя черга';
  }

  @override
  String get duelBothPick => 'Обирайте обоє';

  @override
  String get duelLeaderStays => 'Лідер лишається';

  @override
  String duelLeaderWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перемоги',
      many: '$count перемог',
      few: '$count перемоги',
      one: '$count перемога',
    );
    return 'Лідер · $_temp0';
  }

  @override
  String get duelLeader => 'Лідер';

  @override
  String get duelOr => 'або';

  @override
  String get duelChallenger => 'Суперник';

  @override
  String get duelPick => 'Твій вибір';

  @override
  String get duelSharedChampion => 'Ваш спільний чемпіон';

  @override
  String get duelNewDuelArrivesOn => 'Нова дуель — у понеділок.';

  @override
  String get duelNewTopicEveryWeek =>
      'Щотижня нова тема: відсійте варіанти разом і знайдіть спільного фаворита.';

  @override
  String duelNotificationSent(String partner, String partnerDative) {
    return 'Сповіщення надіслано: $partner';
  }

  @override
  String duelInvite(String partner, String partnerAccusative) {
    return 'Запросити: $partner';
  }

  @override
  String get soloText => 'Ти';

  @override
  String get soloPartner => 'Твоя половинка';

  @override
  String get soloNoQuestionsYet => 'Поки немає питань';

  @override
  String get soloNothingLeftForThis =>
      'Для цієї гри на одному телефоні питань більше немає. Спробуйте іншу.';

  @override
  String get soloStart => 'Почати';

  @override
  String get soloOnOnePhone => 'НА ОДНОМУ ТЕЛЕФОНІ';

  @override
  String get soloOneAnswersThenHands =>
      'Один відповідає й передає телефон іншому; коли ви обоє завершите, відповіді відкриються разом.';

  @override
  String get soloFirstPlayer => 'Грає першим';

  @override
  String get soloSecondPlayer => 'Грає другим';

  @override
  String soloIAmReady(String second) {
    return 'Це $second, починаймо';
  }

  @override
  String soloHandPhone(String second, String secondDative) {
    return 'Передай телефон: $second';
  }

  @override
  String soloSAnswersStayClosed(String first, String firstGenitive) {
    return '$first: відповіді закриті, доки ви обоє не завершите.';
  }

  @override
  String get soloNext => 'Далі';

  @override
  String get soloFinish => 'Завершити';

  @override
  String soloSTurn(String player) {
    return 'ЧЕРГА: $player';
  }

  @override
  String get soloDone => 'Готово';

  @override
  String get soloAnswers => 'ВАШІ ВІДПОВІДІ';

  @override
  String get soloOncePartnerLinksFrom =>
      'Коли твоя половинка під’єднається зі свого телефона, відкриються щоденні питання, запечатані відповіді й спільна «Історія». Цей раунд теж туди перейде.';

  @override
  String get soloInvitePartner => 'Запроси свою половинку';

  @override
  String get soloPlayOnOnePhone => 'Грайте на одному телефоні';

  @override
  String get soloSideBySideTake =>
      'Поруч, по черзі; відкрийте відповіді разом.';

  @override
  String get checkinCloseness => 'Близькість';

  @override
  String get checkinSupport => 'Підтримка';

  @override
  String get checkinTalking => 'Спілкування';

  @override
  String get checkinTimeTogether => 'Час разом';

  @override
  String get checkinFun => 'Радість';

  @override
  String get checkinSaveMyHearts => 'Зберегти мої серця';

  @override
  String get checkinOptionalFiveThemesFew =>
      'Необов’язково: п’ять тем, кілька сердець на кожну. Ви побачите відповіді одне одного, коли обоє заповните.';

  @override
  String get checkinFillIn => 'Заповнити';

  @override
  String get checkinNotThisMonth => 'Не цього місяця';

  @override
  String get checkinBothDone => 'Ви обоє заповнили.';

  @override
  String get checkinHeartsAreSavedThey =>
      'Твої серця збережено. Вони відкриються поруч, щойно половинка заповнить свої.';

  @override
  String get checkinChange => 'Змінити';

  @override
  String checkinLeftRightPartnerWorth(String topic) {
    return 'Ліворуч ти, праворуч твоя половинка. Варто поговорити про: «$topic».';
  }

  @override
  String get heartsTapHearts => 'Торкнися сердець';

  @override
  String heartsHearts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count серця',
      many: '$count сердець',
      few: '$count серця',
      one: '$count серце',
    );
    return '$_temp0';
  }

  @override
  String get heartsNoHearts => 'Без сердець';

  @override
  String get heartsNone => 'Жодного';

  @override
  String heartsText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count серця',
      many: '$count сердець',
      few: '$count серця',
      one: '$count серце',
    );
    return '$_temp0';
  }

  @override
  String get heartsMostImportantAtTop => 'Найважливіше — вгорі';

  @override
  String get heartsMoveUp => 'Вгору';

  @override
  String get heartsMoveDown => 'Вниз';

  @override
  String get heartsThisMyOrder => 'Ось мій порядок';

  @override
  String get resultAnswersSideBySide => 'Ваші відповіді поруч.';

  @override
  String get resultAnswersAreReady => 'Твої відповіді готові.';

  @override
  String get resultFoundCommonGroundThis =>
      'У цьому раунді ви думали однаково.';

  @override
  String get resultDifferentPerspectivesCanOpen =>
      'Різні погляди можуть відкрити нову розмову.';

  @override
  String get resultSomeAnswersMatchedOthers =>
      'У чомусь ви зійшлися, а в чомусь можете відкрити одне одного по-новому.';

  @override
  String get resultBothKnewIt => 'Ви обоє вгадали';

  @override
  String get resultKnewIt => 'Ти вгадав(-ла)';

  @override
  String resultKnewIt2(String partnerName) {
    return '$partnerName: вгадано';
  }

  @override
  String get resultNeitherThisTime => 'Цього разу ніхто не вгадав';

  @override
  String get resultAnswer => 'Відповідь';

  @override
  String get resultExactlySameOrder => 'Точно той самий порядок';

  @override
  String resultDifferMostOn(String apart) {
    return 'Найбільше ви розходитеся в пункті «$apart»';
  }

  @override
  String resultHeartsApartWorthTalking(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap серця',
      many: '$gap сердець',
      few: '$gap серця',
      one: '$gap серце',
    );
    return 'Різниця $_temp0: варто поговорити';
  }

  @override
  String get resultSameNumberHearts => 'Однаково сердець';

  @override
  String get resultClose => 'Дуже близько';

  @override
  String get personalSaved => 'Збережено.';

  @override
  String get personalForTwoUs => 'Для нас двох';

  @override
  String get personalNameForTwoOn =>
      'Назва для вас двох у розділі «Ми». Ви обоє її бачите й можете змінити.';

  @override
  String get personalOurNickname => 'Наше прізвисько';

  @override
  String get personalEGTwoUs => 'Напр. Ми вдвох';

  @override
  String get personalSaveForTwoUs => 'Зберегти для нас двох';

  @override
  String convoTyping(String name) {
    return '$name пише';
  }

  @override
  String get threadWhatSaidEachOther => 'Що ви написали одне одному того дня';

  @override
  String get weeklySharedAnswers => 'Спільні відповіді';

  @override
  String get weeklyGames => 'Ігри';

  @override
  String get weeklyJourneys => 'Мандрівки';

  @override
  String get weeklyColorsOurAnswers => 'Кольори наших відповідей';

  @override
  String weeklySameDifferentOpenAnswers(int same, int different, int openText) {
    return 'однакових: $same, різних: $different, відкритих: $openText';
  }

  @override
  String get weeklySame => 'Однакові';

  @override
  String get weeklyDifferent => 'Різні';

  @override
  String get weeklyOpenAnswers => 'Відкриті';

  @override
  String get weeklyCanTryAgain => 'Можна спробувати ще раз.';

  @override
  String get weeklyCouldNotLoadWeek => 'Не вдалося завантажити ваш тиждень.';

  @override
  String get weeklyOurWeek => 'Наш тиждень';

  @override
  String get weeklyTopics => 'Теми';

  @override
  String get weeklyDiscoveries => 'Відкриття';

  @override
  String get weeklyWeekTakesShapeHere =>
      'Ваш тиждень набуде форми тут, щойно ви з’єднаєтеся.';

  @override
  String get weeklyOurPastWeeks => 'Наші минулі тижні';

  @override
  String get weeklyWhenWeekEndsThis =>
      'Коли тиждень завершиться, цей короткий підсумок лишиться у вашій історії.';

  @override
  String get weeklyTopicsFromThisWeek => 'Теми цього тижня';

  @override
  String get weeklyNoTopicAnsweredBy =>
      'Цього тижня ще немає теми, на яку відповіли ви обоє.';

  @override
  String get weeklyQuestions => 'Ваші питання';

  @override
  String get weeklyRecentOpenEndedAnswers => 'Останні відкриті відповіді';

  @override
  String get weeklyOpenQuestionsBothAnswer =>
      'Відкриті питання, на які відповісте ви обоє, з’являться тут.';

  @override
  String get usOurCalendar => 'Наш календар';

  @override
  String get calendarOurCalendar => 'Наш календар';

  @override
  String get calendarCouldNotLoadCalendar => 'Не вдалося завантажити календар';

  @override
  String get calendarPleaseTryAgain => 'Спробуй ще раз.';

  @override
  String get calendarConnectWithPartnerSee =>
      'З’єднайся з половинкою, щоб бачити ваш календар.';

  @override
  String calendarDayStreak(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak дня',
      many: '$streak днів',
      few: '$streak дні',
      one: '$streak день',
    );
    return 'Ваш ритм: $_temp0';
  }

  @override
  String get calendarPreviousMonth => 'Попередній місяць';

  @override
  String get calendarNextMonth => 'Наступний місяць';

  @override
  String get calendarDailyQuestionsCompletedActivity =>
      'Питання дня завершено   · Активність';

  @override
  String get calendarNoActivitiesOnThis => 'Цього дня ще немає активностей.';

  @override
  String get calendarLoadMore => 'Завантажити ще';

  @override
  String get calendarDailyQuestionsCompleted => ', питання дня завершено';

  @override
  String get calendarAnsweredTogether => 'Відповіли разом';

  @override
  String get calendarAddedMemory => 'Додали спогад';

  @override
  String get calendarJourneyCompleted => 'Мандрівку завершено';

  @override
  String get calendarGameCompleted => 'Гру завершено';

  @override
  String get calendarRetry => 'Спробувати ще раз';

  @override
  String get calendarTodayDone => 'Сьогоднішні питання завершено';

  @override
  String get calendarRhythmContinues => 'Ваш ритм триває · сьогодні наступне';

  @override
  String get calendarRhythmStart => 'Сьогодні може початися новий ритм';

  @override
  String get weeklyNoDistributionSaved =>
      'Для цього минулого тижня розподіл не збережено.';

  @override
  String get weeklyNoSharedAnswersYet => 'Спільних відповідей поки немає.';

  @override
  String get weeklyTitleThisWeek => 'Наш тиждень';

  @override
  String get weeklyTitlePastWeek => 'Наш спільний тиждень';

  @override
  String historyAnswersAlikeDifferent(int structured, int same, int different) {
    return 'Із відповідей ($structured) однакових — $same, різних — $different.';
  }

  @override
  String historyOpenedAnswersTogether(int answered) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: 'Ви разом відкрили $answered відповіді.',
      many: 'Ви разом відкрили $answered відповідей.',
      few: 'Ви разом відкрили $answered відповіді.',
      one: 'Ви разом відкрили $answered відповідь.',
    );
    return '$_temp0';
  }

  @override
  String historyWhatLearned(String text) {
    return 'Що ти дізнався(-лася): $text';
  }

  @override
  String get historyQuestionDay => 'Питання дня';

  @override
  String historyOnePhoneAlike(int same, int different) {
    return 'Один телефон · однакових: $same, різних: $different';
  }

  @override
  String historyHowWas(String title) {
    return 'Як було «$title»?';
  }

  @override
  String get historyAddMemory => 'Додати спогад';

  @override
  String get historyNotNow => 'Не зараз';

  @override
  String historyLearnedAbout(String partnerName) {
    return 'Що ти дізнаєшся про: $partnerName';
  }

  @override
  String get nudgeCouldNotSendRight => 'Зараз не вдалося надіслати.';

  @override
  String get nudgeNudged => 'Штовхнуто';

  @override
  String get nudgePartnerSActivityNotifications =>
      'У твоєї половинки вимкнено сповіщення про активності.';

  @override
  String get nudgeCanNudgeAgainTomorrow =>
      'На сьогодні досить. Завтра можна штовхнути знову.';

  @override
  String get nudgeCanNudgeAgainLater => 'Трохи згодом можна штовхнути знову.';

  @override
  String get nudgeNudge => 'Штовхнути';

  @override
  String get themesAll => 'Усі';

  @override
  String get themesQuestions => 'Питання';

  @override
  String get themesGames => 'Ігри';

  @override
  String get themesNoTopicsInThis => 'За цим фільтром немає тем.';

  @override
  String get gameStartOurQuiz => 'Почати наш квіз';

  @override
  String get discussConversations => 'Ваші розмови';

  @override
  String todayHLeft(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Залишилося $hours години',
      many: 'Залишилося $hours годин',
      few: 'Залишилося $hours години',
      one: 'Залишилася $hours година',
    );
    return '$_temp0';
  }

  @override
  String get settingsTopicsPreferences => 'Теми й уподобання';

  @override
  String get settingsSupport => 'Допомога';

  @override
  String get settingsThanks => 'Подяки';

  @override
  String get settingsSupportReveal =>
      'Ваші відповіді відкриваються одне одному, коли ви обоє відповіли. Відкрити активність — ще не означає відповісти.';

  @override
  String get settingsSupportControls =>
      'Дозвіл на сповіщення й час нагадувань налаштовуються в розділі сповіщень у Налаштуваннях. «Завантажити мої дані» дає копію всього, чим ти поділився(-лася).';

  @override
  String get settingsThanksBody =>
      'Дякуємо парам, які разом із нами розвивають Atcha, і всім, хто долучається до відкритого коду.';

  @override
  String get settingsOpenSystemSettings => 'Відкрити налаштування';

  @override
  String get personalHomeScreenWidget => 'Віджет головного екрана';

  @override
  String get personalThisWeek => 'Цей тиждень';

  @override
  String get personalOurDays => 'Наші дні';

  @override
  String get memoryEditorNoPlans => 'У вас ще немає збережених планів.';

  @override
  String get memoryEditorPlanPhotoFailed =>
      'Дані плану перенесено, а фото — ні. Спробуй ще раз або обери фото.';

  @override
  String get timeJustNow => 'Щойно';

  @override
  String timeMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes хв тому',
      many: '$minutes хв тому',
      few: '$minutes хв тому',
      one: '$minutes хв тому',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Учора';

  @override
  String timeHoursAgo(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours год тому',
      many: '$hours год тому',
      few: '$hours год тому',
      one: '$hours год тому',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня тому',
      many: '$days днів тому',
      few: '$days дні тому',
      one: '$days день тому',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryAllDone => 'Сьогодні ви разом зробили всі три.';

  @override
  String todaySummaryWaitingFor(String name) {
    return 'Твою частину завершено; чекаємо: $name.';
  }

  @override
  String get todaySummaryPartnerFallback => 'твоя половинка';

  @override
  String get todaySummaryQuestion => 'Питання дня чекає на вас.';

  @override
  String get todaySummaryQuiz => 'Квіз дня чекає на вас.';

  @override
  String get todaySummaryGame => 'Гра чекає на вас.';

  @override
  String get todaySummaryQuizAndGame => 'На вас чекають квіз і гра.';

  @override
  String get todaySummaryQuestionAndQuiz =>
      'На вас чекають питання й квіз дня.';

  @override
  String get todaySummaryQuestionAndGame => 'На вас чекають питання дня й гра.';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get settingsLanguageSystem => 'Системна за замовчуванням';

  @override
  String get settingsLanguageSelected => 'Вибрано';

  @override
  String get localReminderBody => 'Знайдеш хвилинку для сьогоднішніх питань?';

  @override
  String get widgetStateBoth => 'Ви обоє відповіли';

  @override
  String get widgetStateMine => 'Ти відповів(-ла)';

  @override
  String get widgetStatePartner => 'Твоя черга';

  @override
  String get widgetStateOpen => 'Чекає на вас';

  @override
  String get widgetOpen => 'Відкрити';

  @override
  String get widgetOpenSpace => 'Відкрийте свій приватний простір';

  @override
  String widgetWeekLine(
    String answers,
    String games,
    String same,
    String different,
  ) {
    return 'Цього тижня · відповідей: $answers · раундів: $games\nоднакових: $same · різних: $different';
  }

  @override
  String widgetWeekShort(String answers) {
    return 'Цього тижня · відповідей: $answers';
  }

  @override
  String widgetDaysTogether(int days) {
    return 'Разом — днів: $days';
  }

  @override
  String widgetActionLine(String name, String action) {
    return '$name · $action';
  }

  @override
  String get widgetActionMessage => 'Нове повідомлення';

  @override
  String get widgetActionAnswered => 'Є відповідь на питання';

  @override
  String get widgetActionGame => 'Хід у грі зроблено';

  @override
  String get widgetActionJourney => 'Крок у мандрівці';

  @override
  String get widgetActionMemory => 'Новий спогад';

  @override
  String get widgetActionNudge => 'Штовхає тебе';

  @override
  String get widgetActionReveal => 'Ваші відповіді відкрито';

  @override
  String get widgetActionDefault => 'Ваш спільний простір чекає';

  @override
  String get widgetJustNow => 'Щойно';

  @override
  String widgetMinutesAgo(String n) {
    return '$n хв тому';
  }

  @override
  String widgetHoursAgo(String n) {
    return '$n год тому';
  }

  @override
  String get widgetYesterday => 'Учора';

  @override
  String widgetDaysAgo(String n) {
    return '$n дн. тому';
  }

  @override
  String get rhythmTitle => 'Наш ритм';

  @override
  String rhythmDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Цього тижня ви відповідали разом $count дня',
      many: 'Цього тижня ви відповідали разом $count днів',
      few: 'Цього тижня ви відповідали разом $count дні',
      one: 'Цього тижня ви відповідали разом $count день',
    );
    return '$_temp0';
  }

  @override
  String get rhythmFresh => 'Ваш тиждень лише починається.';

  @override
  String rhythmDayMet(String day) {
    return '$day: відповідали разом';
  }

  @override
  String rhythmDayQuiet(String day) {
    return '$day: тихо';
  }

  @override
  String get personalizationEffect =>
      'Ці вибори трохи впливають на питання дня, раунди квізів та ігор у розділі «Сьогодні» й порядок тем у розділі «Відкривати». Вибір кожного з вас важить однаково, а деякі дні лишаються однаковими для всіх. Без ШІ й без стеження.';

  @override
  String personalizationTopicCount(int count) {
    return 'Обрано: $count/6';
  }

  @override
  String get albumsTitle => 'Альбоми';

  @override
  String get albumAll => 'Усе';

  @override
  String get albumFirstYear => 'Наш перший рік';

  @override
  String albumYear(int year) {
    return 'Рік $year разом';
  }

  @override
  String get albumTrips => 'Подорожі';

  @override
  String get albumDates => 'Побачення';

  @override
  String get albumHome => 'Наш дім';

  @override
  String get albumMilestones => 'Важливі події';

  @override
  String get albumEveryday => 'Щоденне';

  @override
  String get albumOlderHint =>
      'Завантаж старіші спогади внизу, щоб побачити їх і тут.';

  @override
  String rewindTitle(int years) {
    return 'Ваша річниця · років разом: $years';
  }

  @override
  String rewindBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Спогадів за цей рік: $count. Перегляньте їх разом.',
      zero: 'Ще не пізно додати перший спогад цього року.',
    );
    return '$_temp0';
  }

  @override
  String get rewindAction => 'Переглянути рік';

  @override
  String get discussReply => 'Відповісти';

  @override
  String discussReplyingTo(String name) {
    return 'Відповідь для: $name';
  }

  @override
  String get discussCancelReply => 'Скасувати відповідь';

  @override
  String get discussQuotedPhoto => 'Фото';

  @override
  String discussQuoteSemantics(String name, String text) {
    return 'Відповідь на повідомлення · $name: $text';
  }

  @override
  String get discussReplyHint =>
      'Проведи повідомлення праворуч, щоб відповісти; утримуй для інших дій.';

  @override
  String todayUnreadMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового повідомлення',
      many: '$count нових повідомлень',
      few: '$count нові повідомлення',
      one: '$count нове повідомлення',
    );
    return '$_temp0';
  }

  @override
  String get todayInviteStart => 'Сьогодні на вас чекають три маленькі речі.';

  @override
  String get duelBothChose => 'Ви обоє обрали це';

  @override
  String duelChampionRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Тримав першість $count раунду',
      many: 'Тримав першість $count раундів',
      few: 'Тримав першість $count раунди',
      one: 'Тримав першість $count раунд',
    );
    return '$_temp0';
  }

  @override
  String get duelRunnersUp => 'Слідом';

  @override
  String get checkinTitle => 'Як ми цього місяця?';

  @override
  String get checkinSkipped =>
      'Ти пропустив(-ла) цей місяць. Ще можна заповнити.';

  @override
  String get checkinFillAnyway => 'Усе ж заповнити';

  @override
  String checkinPartnerDoneYourTurn(String partner) {
    return '$partner: заповнено. Щойно заповниш ти, відповіді відкриються поруч.';
  }

  @override
  String get discussCopy => 'Копіювати';

  @override
  String get discussCopied => 'Скопійовано';

  @override
  String get discussEdit => 'Редагувати';

  @override
  String get discussDelete => 'Видалити';

  @override
  String get discussDeleteTitle => 'Видалити це повідомлення?';

  @override
  String get discussDeleteBody =>
      'Його буде видалено для вас обох. Це не можна скасувати.';

  @override
  String get discussEditing => 'Редагування повідомлення';

  @override
  String get discussCancelEdit => 'Скасувати редагування';

  @override
  String get discussEdited => 'змінено';

  @override
  String get discussMessageActions => 'Повідомлення';

  @override
  String get weeklyAuctionName => 'Аукціон тижня';

  @override
  String get weeklyEntryAuctionLine =>
      'Цього тижня: складіть склад за однаковий бюджет і проголосуйте, чий кращий.';

  @override
  String get weeklyEmpty =>
      'Список цього тижня ще не готовий. Зазирніть за мить.';

  @override
  String get weeklyAnswerSealed => 'Твою відповідь запечатано';

  @override
  String weeklyWaitingFor(String name) {
    return '$name ще не відповів(-ла). Ви побачите все разом, щойно відповісте обоє.';
  }

  @override
  String weeklyPartnerAnswered(String name) {
    return '$name уже відповів(-ла). Твоя черга.';
  }

  @override
  String weeklyPoints(int points) {
    return '$points балів';
  }

  @override
  String weeklyAuctionBudget(int left, int total) {
    return 'Залишилось балів: $left / $total';
  }

  @override
  String weeklyAuctionPicked(int n, int max) {
    return 'Обрано $n / $max';
  }

  @override
  String get weeklyAuctionConfirm => 'Зафіксувати мій склад';

  @override
  String get weeklyAuctionOverBudget => 'Твій вибір перевищує бюджет.';

  @override
  String weeklyRosterOf(String name) {
    return 'Склад: $name';
  }

  @override
  String get weeklyAuctionVoteTitle => 'Чий склад кращий?';

  @override
  String weeklyAuctionVoted(String name) {
    return 'Ти проголосував(-ла). Результат з’явиться, коли проголосує й $name.';
  }

  @override
  String weeklyAuctionWinner(String name) {
    return 'Переможний склад: $name';
  }

  @override
  String get weeklyAuctionSplit =>
      'Голоси розділилися. Цю суперечку залишаємо вам.';

  @override
  String weeklySource(String name, String license) {
    return 'Джерело: $name · $license';
  }

  @override
  String get weeklyNextWeek => 'Наступного тижня буде наступна гра.';

  @override
  String get failureOverBudget => 'Твій вибір перевищує бюджет.';

  @override
  String get capsuleEyebrow => 'Для вас обох';

  @override
  String get capsuleTitle => 'Капсула часу';

  @override
  String get capsuleLead =>
      'Лист вам обом у майбутньому: до 1000 символів і одне фото. Після запечатування його не прочитає ніхто, навіть ви. Коли настане день, ви відкриєте його разом, і він стане спогадом.';

  @override
  String get capsuleWrite => 'Підготувати капсулу';

  @override
  String get capsuleBodyLabel => 'Вам у майбутньому';

  @override
  String get capsuleBodyHint =>
      'Що, на твою думку, має статися до того, як ти це прочитаєш?';

  @override
  String get capsulePhotoAdd => 'Додати фото (необов’язково)';

  @override
  String get capsulePhotoRemove => 'Прибрати фото';

  @override
  String get capsuleOpensLabel => 'Коли її відкрити?';

  @override
  String capsulePresetMonths(int n) {
    return 'Через $n міс.';
  }

  @override
  String get capsulePresetYear => 'Через 1 рік';

  @override
  String get capsulePresetAnniversary => 'На нашу річницю';

  @override
  String get capsulePresetPick => 'Обрати дату';

  @override
  String get capsuleDatePickerTitle => 'Дата відкриття';

  @override
  String capsuleOpensOn(String date) {
    return 'Відкриється $date';
  }

  @override
  String get capsuleSealButton => 'Запечатати';

  @override
  String get capsuleSealConfirmTitle => 'Запечатати цю капсулу?';

  @override
  String capsuleSealConfirmBody(String date) {
    return 'Її не прочитає ніхто до $date, навіть ти. Після запечатування її не можна редагувати, лише видалити.';
  }

  @override
  String get capsuleSealed => 'Запечатано';

  @override
  String capsuleDaysLeft(int n) {
    return 'Залишилось $n дн.';
  }

  @override
  String get capsuleHasPhoto => 'є фото';

  @override
  String capsulePartnerSealed(String name, String date) {
    return '$name теж запечатав(-ла) капсулу. Відкриється $date';
  }

  @override
  String capsulePartnerReady(String name) {
    return 'Капсула від $name відкривається сьогодні.';
  }

  @override
  String get capsuleReadyTitle => 'Готова до відкриття';

  @override
  String get capsuleReadyBody =>
      'Настав день твоєї капсули. Відкрийте її разом.';

  @override
  String get capsuleOpenMine => 'Відкрити мою капсулу';

  @override
  String capsuleOpenPartner(String name) {
    return 'Відкрити капсулу від $name';
  }

  @override
  String get capsuleDelete => 'Видалити капсулу';

  @override
  String get capsuleDeleteConfirmTitle => 'Видалити цю капсулу?';

  @override
  String get capsuleDeleteConfirmBody =>
      'Вміст буде видалено назавжди. Це не можна скасувати.';

  @override
  String get capsuleOpenedTitle => 'Відкриті капсули';

  @override
  String get capsuleOpenedMine => 'Твоя капсула';

  @override
  String capsuleOpenedPartner(String name) {
    return 'Капсула від $name';
  }

  @override
  String get capsuleOpenedDetail => 'У спогадах';

  @override
  String get capsuleMemoryTitle => 'Капсула часу';

  @override
  String get bizCapsuleTitle => 'Капсула часу';

  @override
  String get bizCapsuleDetail => 'Лист вам у майбутньому';

  @override
  String bizCapsuleSealedDetail(int n) {
    return 'Запечатано · залишилось $n дн.';
  }

  @override
  String get bizCapsuleReadyDetail => 'Готова до відкриття';

  @override
  String get inboxCapsule => 'Ваша капсула часу відкривається сьогодні.';

  @override
  String get failureCapsuleExists => 'У тебе вже є запечатана капсула.';

  @override
  String get yearTitle => 'Наш рік';

  @override
  String get yearEyebrow => 'Підсумок року';

  @override
  String yearHeading(int year) {
    return 'Наш $year';
  }

  @override
  String get yearEmpty =>
      'З цього року поки нічого показувати. Усе з’явиться, коли ви відповідатимете й гратимете.';

  @override
  String yearDaysTogether(int n) {
    return '$n днів разом';
  }

  @override
  String yearDaysThisYear(int n) {
    return '$n із них — цього року';
  }

  @override
  String get yearAnswersEyebrow => 'Відповіді';

  @override
  String get yearAnswersLine => 'відповідей від вас обох';

  @override
  String yearRounds(int n) {
    return '$n запитань, вікторин та ігор';
  }

  @override
  String get yearGamesEyebrow => 'Ігри';

  @override
  String yearTopGame(int n) {
    return 'ваша найулюбленіша, $n разів';
  }

  @override
  String yearWeeklyGames(int n) {
    return '$n тижневих ігор завершено';
  }

  @override
  String get yearMemoriesEyebrow => 'Спогади';

  @override
  String get yearMemoriesLine => 'спогадів збережено';

  @override
  String yearPhotos(int n) {
    return 'із $n фото';
  }

  @override
  String get yearRhythmEyebrow => 'Ваш ритм';

  @override
  String get yearStreakLine => 'днів поспіль, ваша найдовша серія';

  @override
  String yearActiveDays(int n) {
    return '$n різних днів';
  }

  @override
  String yearBusiestDay(String weekday) {
    return 'найчастіше: $weekday';
  }

  @override
  String yearBusiestMonth(String month) {
    return 'найактивніший місяць: $month';
  }

  @override
  String get yearShare => 'Поділитися цією карткою';

  @override
  String get yearShareText => 'Наш рік з Atcha HS';

  @override
  String get yearSharePrivacy =>
      'У картинці, якою ви ділитеся, лише цифри цієї картки: без імен, відповідей і фото.';

  @override
  String get yearToCapsule => 'Залишити капсулу на наступний рік';

  @override
  String get bizYearTitle => 'Наш рік';

  @override
  String bizYearDetail(int year) {
    return 'Підсумок $year готовий';
  }

  @override
  String settingsVersion(String version) {
    return 'Atcha HS $version';
  }

  @override
  String get settingsIntimate => 'Пакет «Близькість» (18+)';

  @override
  String get settingsIntimateDetail =>
      'Дбайливі запитання про бажання й близькість. З’являється лише якщо ви обоє це ввімкнули; вибору іншого ти не бачиш.';

  @override
  String get settingsIntimateWaiting =>
      'Твій бік увімкнено. Пакет з’явиться, коли партнер теж його ввімкне.';

  @override
  String get settingsIntimateMutual =>
      'Ви обоє це ввімкнули. Пакет з’являється в «Відкрити» та «Сьогодні»; вимкни — і він одразу зникне.';

  @override
  String get premiumFreeToday =>
      'Щодня одна річ із «Сьогодні»: запитання, вікторина або гра';

  @override
  String get premiumFreeWeekly =>
      'Haftanın oyunu: düello, sıralama ve açık artırma';

  @override
  String get premiumFreeTalk => 'Розмови та всі ваші діалоги';

  @override
  String get premiumFreeMemories => 'Спогади й фото, «Цього дня»';

  @override
  String get premiumFreeDays => 'Важливі дні та ваші плани';

  @override
  String get premiumFreeUs => 'Наш рік і Капсула часу';

  @override
  String get premiumFreeYou =>
      'Персоналізація, безпека, налаштування акаунта й експорт даних';

  @override
  String get authReviewSignIn => 'Вхід для перевірки магазину';

  @override
  String get authReviewTitle => 'Вхід для перевірки магазину';

  @override
  String authReviewBody(String email) {
    return 'Лише для двох демо-акаунтів перевіряльників. Введи парольну фразу для $email.';
  }

  @override
  String get authReviewPassphrase => 'Парольна фраза для перевірки';

  @override
  String get authReviewContinue => 'Увійти';

  @override
  String get todaySummaryBrowse => 'Ось що на сьогодні.';

  @override
  String presenceHere(Object name) {
    return '$name тут';
  }

  @override
  String get presenceOnThis => 'Ви зараз обоє тут';

  @override
  String get togetherOpen => 'Відкрити разом';

  @override
  String get togetherOpenHint =>
      'Ви обоє тут: відкриється на обох екранах одночасно.';

  @override
  String togetherOpenedBy(Object name) {
    return '$name відкриває';
  }

  @override
  String get settingsPresenceTitle => 'Показувати, коли я тут';

  @override
  String get settingsPresenceBody =>
      'Поки Atcha відкрита, твоя половинка бачить, що ти тут; якщо вимкнеш, ти теж не бачитимеш. Час та історія не зберігаються.';

  @override
  String get noteAdd => 'Додати нотатку';

  @override
  String get noteEdit => 'Змінити нотатку';

  @override
  String get noteSheetTitle => 'Нотатка до відповіді';

  @override
  String get noteHint => 'Чому саме це? Момент, який воно нагадує?';

  @override
  String noteSealed(Object name) {
    return 'Нотатка закрита, доки $name теж не відповість.';
  }

  @override
  String noteVisible(Object name) {
    return 'Відповіді відкриті: $name одразу побачить нотатку.';
  }

  @override
  String get noteRemove => 'Прибрати нотатку';

  @override
  String noteSemantics(Object note) {
    return 'Нотатка: $note';
  }

  @override
  String get noteAdded => 'Нотатку додано';

  @override
  String get talkTonight => 'Поговоримо ввечері';

  @override
  String get talkTonightSaved => 'Відкладено на вечір';

  @override
  String get talkTonightTitle => 'Поговоримо ввечері';

  @override
  String talkTonightByPartner(Object name) {
    return '$name: відкладено';
  }

  @override
  String get talkTonightByMe => 'Відкладено тобою';

  @override
  String get talkDone => 'Ми поговорили';

  @override
  String get talkDoneState => 'Ви вже поговорили';

  @override
  String get talkLimit => 'Можна відкласти до трьох тем.';

  @override
  String get failureNotRevealed => 'Це відкриється, коли ви обоє відповісте.';

  @override
  String get localTonightBody => 'Ви відклали тему для розмови на вечір.';

  @override
  String get todayFocusReady => 'Ви обоє відповіли';

  @override
  String get todayFocusQuestionOpen => 'Ваші відповіді відкриються разом';

  @override
  String todayPartnerWaitingOnYou(Object name) {
    return '$name: відповідь є, твоя черга';
  }

  @override
  String todayRoundPartnerProgress(String name, int done, int total) {
    return '$name: $done/$total відповідей';
  }

  @override
  String todayRoundYourProgress(int done, int total) {
    return 'Ти: $done/$total';
  }

  @override
  String get todayOpenConversation => 'Відкрити розмову';

  @override
  String get todayClosureTitle => 'Сьогоднішня розмова';

  @override
  String get todayClosureBody =>
      'Усі три готові. Тепер найкраще: поговорити про ваші відповіді.';

  @override
  String get deepAnniversaryTitle => 'Ваша річниця вже близько';

  @override
  String get deepAnniversaryBody =>
      'Напишіть капсулу часу в майбутнє й відкрийте її разом.';

  @override
  String get deepYearTitle => 'Наш рік';

  @override
  String get deepYearBody => 'Що ви відповідали й пережили разом цього року.';

  @override
  String get deepTimeTitle => 'Маєте трохи часу на двох?';

  @override
  String get deepTimeBody => 'Довша гра, мандрівка чи план побачення.';

  @override
  String get exploreLead =>
      'Коли сьогоднішні три вже позаду або маєте час на двох.';

  @override
  String get exploreQuickTitle => 'Щось коротке';

  @override
  String get exploreQuickSubtitle => 'П’ять запитань, кілька хвилин.';

  @override
  String exploreAllGames(int count) {
    return 'Усі ігри ($count)';
  }

  @override
  String get exploreFewerGames => 'Показати менше';

  @override
  String get exploreDeepTitle => 'Коли маєте час на двох';

  @override
  String get exploreDeepSubtitle => 'На вечір або на вихідні.';

  @override
  String get exploreCapsuleTitle => 'Капсула часу';

  @override
  String get exploreCapsuleBody => 'Лист вашому майбутньому.';

  @override
  String get exploreAskTitle => 'Постав своє питання';

  @override
  String get exploreAskBody => 'Відкривається, коли відповісте обоє.';

  @override
  String get konusTurnTitle => 'Твоя черга';

  @override
  String get konusTonightTitle => 'Сьогодні ввечері';

  @override
  String get konusAllTitle => 'Усі розмови';

  @override
  String get konusFilterUnread => 'Непрочитані';

  @override
  String konusRowYou(Object text) {
    return 'Ти: $text';
  }

  @override
  String konusRowPartner(Object name, Object text) {
    return '$name: $text';
  }

  @override
  String konusRowPartnerNote(Object name) {
    return '$name додає нотатку';
  }

  @override
  String get konusRowNoMessages => 'Ще немає повідомлень';

  @override
  String get settingsReminderAuto => 'У мій звичний час';

  @override
  String get settingsReminderAutoHint =>
      'Приблизно тоді, коли ти зазвичай відповідаєш, не частіше разу на день.';

  @override
  String get konusStartersTitle => 'Почни розмову';

  @override
  String get konusStarterWhy => 'Чому саме це?';

  @override
  String get konusStarterDidntKnow => 'Оце для мене новина.';

  @override
  String get konusStarterRemind => 'Це мені дещо нагадало…';

  @override
  String get bizHistoryTitle => 'Історія';

  @override
  String get bizHistoryDetail =>
      'Ваші спогади, спільні відповіді й те, про що ви говорили.';

  @override
  String get todayClosureTomorrow => 'Завтра на вас чекає нове запитання.';

  @override
  String get exploreHeroEyebrow => 'На цей вечір';

  @override
  String weeklyInsightAnswers(int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'Цього тижня ви разом відповіли на $answers запитання.',
      many: 'Цього тижня ви разом відповіли на $answers запитань.',
      few: 'Цього тижня ви разом відповіли на $answers запитання.',
      one: 'Цього тижня ви разом відповіли на $answers запитання.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightSame(int same) {
    String _temp0 = intl.Intl.pluralLogic(
      same,
      locale: localeName,
      other: 'У $same з них ви думали однаково.',
      many: 'У $same з них ви думали однаково.',
      few: 'У $same з них ви думали однаково.',
      one: 'В $same з них ви думали однаково.',
    );
    return '$_temp0';
  }

  @override
  String weeklyInsightPlay(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'Цього тижня ви разом зіграли $games гри.',
      many: 'Цього тижня ви разом зіграли $games ігор.',
      few: 'Цього тижня ви разом зіграли $games гри.',
      one: 'Цього тижня ви разом зіграли $games гру.',
    );
    return '$_temp0';
  }

  @override
  String get usCalendarDetail => 'Ваш ритм, важливі дати та плани';

  @override
  String get discussNewMessages => 'Нові повідомлення';

  @override
  String get discussJumpLatest => 'До останнього повідомлення';

  @override
  String get profilePickCharacter => 'Або обери персонажа';

  @override
  String profileUseCharacter(String name) {
    return 'Використати персонажа $name';
  }

  @override
  String get reactionGroupSpicy => 'Гаряче';

  @override
  String get reactionMore => 'Усі емодзі';

  @override
  String get bondStageCuriosity => 'Цікавість';

  @override
  String get bondStageCloseness => 'Близькість';

  @override
  String get bondStageTrust => 'Довіра';

  @override
  String get bondStageSecureBase => 'Безпечна база';

  @override
  String get bondStageDeepBond => 'Глибокий зв’язок';

  @override
  String bondStageLine(String stage) {
    return 'Етап: $stage';
  }

  @override
  String bondNextLine(int n, String stage) {
    return 'Ще $n запитань до етапу «$stage»';
  }

  @override
  String get bondDeepest => 'У цій темі ви на найглибшому етапі';

  @override
  String get bondHeroEyebrow => 'Ваш наступний крок';

  @override
  String get bondPlayNow => 'Грати зараз';

  @override
  String get bondAnother => 'Інша тема';

  @override
  String bondPlaying(String game, int n) {
    return '$game · $n запитань';
  }

  @override
  String get bondKeepGoing => 'Продовжуйте';

  @override
  String bondNextTopic(String topic) {
    return 'Далі: $topic';
  }

  @override
  String bondCoverSemantics(String stage, String topic) {
    return '$topic, $stage';
  }

  @override
  String journeyProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String journeyProgressSemantics(int done, int total) {
    return 'Devam ediyor. Yanıtlanan soru: $done, toplam: $total';
  }

  @override
  String get guideHowIntro =>
      'Yolculuk, bir konuya tek soruyla değil, birkaç adımla birlikte bakmaktır.';

  @override
  String get bondWhy => 'Neden bu?';

  @override
  String get bondWhyTitle => 'Bu konuyu neden önerdik?';

  @override
  String get bondWhyLead =>
      'Bir not ya da puan değil; yalnızca Atcha\'da birlikte yaptıklarınıza bakıyoruz.';

  @override
  String bondWhyKinTitle(String topic) {
    return 'Az önce $topic konusuna baktınız';
  }

  @override
  String get bondWhyKinDetail => 'Bu konu ona yakın duruyor.';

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
  String get bondStarsNote =>
      'Yıldızlar, bu konuda birlikte ne kadar yol aldığınızı gösterir; bir not değildir.';

  @override
  String get weeklyRankingName => 'Haftanın Sıralama Oyunu';

  @override
  String get weeklyEntryRankingLine =>
      'Bu hafta bir listeyi doğru sıraya dizmek ister misiniz? Sonra sonucu birlikte görürsünüz.';

  @override
  String get weeklyRankingHint =>
      'Sürükleyerek ya da oklarla sıralayabilirsiniz. En üstte, sizce listenin başında olan yer alsın.';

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
  String get todayAnswerKept => 'Cevabın saklandı';

  @override
  String get talkSheetTitle => 'Konuşalım mı?';

  @override
  String talkSheetLead(String name) {
    return 'Bir konu yazabilir ya da bir saat seçebilirsin. $name de görür.';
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
  String get talkSaveFailed => 'Kaydedilemedi. Bir daha dener misin?';

  @override
  String inboxTalkTopic(String name) {
    return '$name konuşmak istediği bir konu bıraktı';
  }

  @override
  String get convoGuideLater =>
      'Bütün adımları bitirince burada konuşabilirsiniz.';

  @override
  String get bondInvite =>
      'Birbirinizi bu konuda biraz daha tanımak ister misiniz?';

  @override
  String get monthlyTitle => 'Bu Ay Biz';

  @override
  String get monthlyEntryEyebrow => 'Bu Ay Biz';

  @override
  String get monthlyEntryInviteBody =>
      'Sekiz kısa adım; önce ayrı ayrı, sonra birlikte. İsterseniz bir adımı atlayabilirsiniz.';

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
  String get monthlyEntryWaitingTitle => 'Cevaplarınız <i>kapalı zarfta</i>';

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
  String get monthlyIntroBody =>
      'Her soruyu önce kendi başınıza yanıtlarsınız. Sonunda ikiniz birlikte açarsınız.';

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
  String get monthlyHeartHint =>
      'Doğru ya da yanlış yok; yalnızca bu ay nasıl hissettiğiniz.';

  @override
  String get monthlyWordHint => 'Tek bir kelime';

  @override
  String get monthlyTextHint => 'Birkaç kelime yeter';

  @override
  String get monthlyStarLabel => 'Bunu konuşmak isterim';

  @override
  String get monthlyPrivateLabel => 'Yalnızca bende kalsın';

  @override
  String get monthlyPrivateHint => 'Cevabınız açılışta görünmez.';

  @override
  String get monthlySkip => 'Bu soruyu atla';

  @override
  String get monthlyNext => 'Devam';

  @override
  String get monthlySend => 'Gönder';

  @override
  String get monthlyStartersLabel =>
      'İsterseniz bunlardan biriyle başlayabilirsiniz:';

  @override
  String get monthlyStarter1 => 'Bana çay yaptı';

  @override
  String get monthlyStarter2 => 'Beni güldürdü';

  @override
  String get monthlyStarter3 => 'Beni dinledi';

  @override
  String get monthlyStarter4 => 'Bir şey fark etti';

  @override
  String get monthlyWaitTitle => 'Cevaplarınız <i>kapalı zarfta</i>';

  @override
  String monthlyWaitBody(String partner) {
    return '$partner de bitirince ikiniz birlikte açarsınız. Acele yok.';
  }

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
  String get monthlyTopicLead =>
      'Cevaplarınızdan birkaç öneri; hiçbirini seçmeyebilirsiniz.';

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
  String get monthlyPauseLead => 'Çözmek gerekmiyor. Birbirinizi duymak yeter.';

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
  String get monthlyAfterLead =>
      'İsterseniz küçük bir dilek ve küçük bir niyet bırakabilirsiniz. İkisi de boş kalabilir.';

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
  String get monthlyAfterShareHint => 'Kapatırsanız yalnızca sizde kalır.';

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
  String get monthlyCardPrivate =>
      'Kelimeleriniz ve ayın bir sahnesi. Yalnızca ikinizin görebileceği bir yerde saklanır.';

  @override
  String get monthlyCardShareNote =>
      'Paylaşırsanız yalnızca kartpostalda görünen sözcükler gider.';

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
  String get monthlySealHalf =>
      'Mührünüzün yarısı hazır. Mühür, ikiniz de konuştuğunuzu söylediğinizde tamamlanır.';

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
  String get monthlyBizSealedBody => 'Birlikte baktığınız bir ay daha.';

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
      'Kartpostallar, tamamladığınız yolculuklar ve özel günler.';

  @override
  String get monthlyMementosTitle => 'Hatıralarımız';

  @override
  String get monthlyMementosLead =>
      'Birlikte biriktirdiğiniz kartpostallar, yolculuklar ve özel günler.';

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
  String get monthlyWaitPrivate =>
      'Cevaplarınız yalnızca ikiniz de bitirince açılır';

  @override
  String get weeklyQuietWeek => 'Bu haftanın ilk ortak anı burada görünecek.';

  @override
  String get monthlyBizIdleTitle =>
      'Her ayın son günlerinde birlikte <i>dönüp bakabilirsiniz</i>';

  @override
  String get monthlyBizIdleBody =>
      'Cevaplarınızdan ve iki kelimenizden bir kartpostal çıkar.';

  @override
  String get memoriesSubtitle => 'Birlikte biriktirdikleriniz.';

  @override
  String get memoriesPromptEyebrow => 'Bir an ekleyin';

  @override
  String get memoriesEmptyHeadline =>
      'İlk anınızı birlikte <i>saklamak</i> ister misiniz?';

  @override
  String get konusLead => 'Cevaplarınızın üzerine, kendi hızınızda.';

  @override
  String get konusEmptyTitle => 'Henüz konuşmadınız';

  @override
  String get konusEmptyBody =>
      'Bir cevabı açtığınızda, üzerine konuşmak için burada bir yer olur.';

  @override
  String get konusEmptyAction => 'Günün sorusuna git';

  @override
  String konusPickedByPartner(String name) {
    return '$name bu saati seçti';
  }

  @override
  String get konusPickedByMe => 'Bu saati siz seçtiniz';

  @override
  String get konusThreadMore => 'Seçenekler';

  @override
  String get konusThreadBack => 'Geri';

  @override
  String get konusSendSemantics => 'Gönder';

  @override
  String get konusSavedLink => 'Kaydettiğiniz cevaplar';

  @override
  String get konusFilterEmpty => 'Bu türden bir konuşmanız henüz yok.';

  @override
  String get welcomeAtTitle1 => 'İkiniz için,\n<i>sakin</i> bir yer';

  @override
  String get welcomeAtBody1 =>
      'Her gün küçük bir soru. Cevaplarınız ikiniz de bitirince açılır.';

  @override
  String get welcomeAtTitle2 => 'Önce <i>kendi</i>\ncevabınız';

  @override
  String get welcomeAtBody2 =>
      'Siz yazarken eşiniz göremez. Cevabınız mühürlü kalır.';

  @override
  String get welcomeAtTitle3 => 'Sonra <i>birlikte</i>\naçılır';

  @override
  String get welcomeAtBody3 =>
      'İkiniz de yazınca cevaplar aynı anda açılır. Gülmek, şaşırmak, konuşmak size kalmış.';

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
  String get authCodeEyebrow => 'Giriş kodunuz';

  @override
  String get onboardingNameLabel => 'Adınız';

  @override
  String get onboardingInviteBody =>
      'Bir bağlantı paylaşın; o da katılınca sorular başlar. Beklerken tek başınıza da başlayabilirsiniz.';

  @override
  String get connectEnterTitle => 'Davet <i>kodunuzu</i> girin';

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
  String get connectShowInvite => 'Eşimi ben davet edeyim';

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
  String get exploreTimeQuestion =>
      'Bugün birbiriniz için ne kadar vaktiniz var?';

  @override
  String get exploreTimeEvening => 'Bir akşam';

  @override
  String exploreTimeSemantics(String label) {
    return 'Bugünkü vakit: $label';
  }

  @override
  String get exploreQuickMeta => 'Üç dört soru, birkaç dakika';

  @override
  String get exploreQuickMore => 'Tüm oyunlar';

  @override
  String get exploreTogetherTitle => 'Birlikte';

  @override
  String get exploreTogetherLead => 'Acele etmeden; canınız isteyince.';

  @override
  String exploreIdeaHours(String hours) {
    return '$hours saat';
  }

  @override
  String exploreIdeaMinutes(int count) {
    return '$count dk';
  }

  @override
  String bondRemaining(int n) {
    return 'Birbirinizi bu konuda tanımak için $n soru kaldı.';
  }

  @override
  String get bondLess => 'Daha az göster';

  @override
  String get bondWhySheetTitle => 'Size bunu <i>önerdik</i>';

  @override
  String get bondWhyTimeTitle => 'Seçtiğiniz süreye uygun';

  @override
  String bondWhyTimeDetail(int n) {
    return 'Bu tur yaklaşık $n dakika sürer.';
  }

  @override
  String get bondStarsCaption =>
      'Birlikte ne kadar yol aldığınızı gösterir; bir not değildir.';

  @override
  String bondStagesSemantics(String stages) {
    return 'Aşamalar: $stages';
  }

  @override
  String get themeEyebrow => 'Konu';

  @override
  String get themeMoreLabel => 'Diğer';

  @override
  String get themesFilterTitle => 'Neye bakmak istersiniz?';

  @override
  String get themesFilterLabel => 'Filtre';

  @override
  String resultHeadlineSome(String total, String same) {
    return '$total sorunun <i>$same</i>\naynı yerdeydiniz';
  }

  @override
  String resultHeadlineAll(String total) {
    return '<i>Hepsinde</i> aynı yerdeydiniz;\nnedenleri de aynı mı?';
  }

  @override
  String get resultHeadlineNone => 'Bu turda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineOneSame => 'Bu soruda <i>aynı yerdeydiniz</i>';

  @override
  String get resultHeadlineOneDiff => 'Bu soruda <i>farklı yerlerdeydiniz</i>';

  @override
  String get resultHeadlineWaiting => 'Senin cevapların <i>hazır</i>';

  @override
  String get resultHeadlineOpen => 'İkinizin cevapları <i>yan yana</i>';

  @override
  String get resultLead =>
      'Bu bir uyum puanı değil. Farklı cevaplar, birbirinizi tanımanın en kısa yolu.';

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
  String get answerHint =>
      'Birkaç cümle yeter; istersen tek bir kelime de olur.';

  @override
  String get answerLater => 'Sonra devam ederim';

  @override
  String get answerMoreWhy => 'Bu soru neden burada?';

  @override
  String get answerSealedTitle => 'Cevabınız <i>kapalı zarfta</i>';

  @override
  String answerSealedBody(String name) {
    return '$name cevaplayınca ikiniz birlikte açarsınız. Acele yok.';
  }

  @override
  String get answerSealedPanelTitle => 'Senin cevabın mühürlendi';

  @override
  String get answerSealedPanelBody => 'Yalnızca ikiniz açabilirsiniz';

  @override
  String get answerReadyTitle => 'İki zarf da <i>hazır</i>';

  @override
  String get revealStarterWhy => 'Neden bunu seçtin?';

  @override
  String get revealStarterRemind => 'Bana bir şey hatırlattı';

  @override
  String get revealReactHeart => 'Kalp bırak';

  @override
  String get revealReactHand => 'Eller havada';

  @override
  String get revealReactBulb => 'Aklımda kaldı';

  @override
  String get revealReactTalk => 'Konuşalım';

  @override
  String get revealReactMore => 'Başka bir tepki';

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
  String get monthlyTodayMetaReady => '6 dk · ayrı ayrı';

  @override
  String get monthlyTodayMetaContinue => 'Kaldığınız yerden';

  @override
  String get monthlyTodayMetaOpened => 'Birlikte bakabilirsiniz';

  @override
  String get monthlyTodayMetaTalk => 'Konuşma sizi bekliyor';

  @override
  String get monthlyEyebrowWord => 'Tek kelime';

  @override
  String monthlyWordTitle(String month) {
    return '$month tek kelimeyle <i>anlatsan?</i>';
  }

  @override
  String get monthlyWordNote => 'Sonra kartpostalınıza birlikte yazılır.';

  @override
  String get monthlyScaleNone => 'Cevabınız';

  @override
  String get monthlySealedNote =>
      'Bu cevap yalnızca ikiniz de bitirince açılır.';

  @override
  String get monthlyWhyShort => 'Neden bunu soruyoruz?';

  @override
  String get monthlyRevealStar => 'Aynı ayı iki <i>bakıştan</i> gördünüz';

  @override
  String get monthlyRevealSame => 'İkiniz de aynı <i>kelimeyi</i> seçtiniz';

  @override
  String get monthlyPrevCards => 'Önceki kartpostallar';

  @override
  String get monthlyDeckLead =>
      'Her ayın bir sahnesi ve iki kelime. Yukarı kaydırarak eskilere dönebilirsiniz.';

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
  String get yearBookCover => 'Kapak';

  @override
  String get jestEyebrow => 'Küçük bir jest';

  @override
  String get jestTitle => 'Bugün <i>küçük</i> bir şey?';

  @override
  String get jestPaperEyebrow => 'İsterseniz';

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
  String get jestDoneBody => 'Bunu yalnızca siz bilirsiniz.';

  @override
  String get jestEmptyTitle => 'Bugün için bir <i>istek</i> yok';

  @override
  String get jestEmptyBody =>
      'Bir ayı birlikte değerlendirdiğinizde, yazdığınız küçük istekler burada görünür.';

  @override
  String get jestTodayTitle => 'Küçük bir jest';

  @override
  String get jestTodayMeta => 'İsterseniz · bir dakika';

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
  String get todayHeadWaiting => 'Cevabın <i>zarfta</i>';

  @override
  String todayHeadWaitingBody(String name) {
    return '$name de cevaplayınca ikiniz birlikte açarsınız. Acele yok.';
  }

  @override
  String todayHeadPartner(String name) {
    return '<i>$name</i> cevapladı';
  }

  @override
  String get todayHeadPartnerBody => 'Sıra sende. İstediğin zaman.';

  @override
  String get todayHeadReady => 'İkiniz de <i>cevapladınız</i>';

  @override
  String get todayHeadReadyBody => 'Birlikte açmaya hazır. Acele yok.';

  @override
  String get todayInviteCaption => 'Cevaplarınız ikiniz de bitirince açılır';

  @override
  String get todayNext => 'Bugünün devamı';

  @override
  String get todayDoneList => 'Bugün tamamladıklarınız';

  @override
  String get todaySealedTitle => 'Senin cevabın mühürlendi';

  @override
  String get todaySealedBody => 'Yalnızca ikiniz açabilirsiniz';

  @override
  String get todayStartersEyebrow => 'Konuşmaya bir yerden başlamak için';

  @override
  String get todayStarterRemind => 'Bu bana bir şey hatırlattı';

  @override
  String get settingsGroupForYou => 'Sizin için';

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
  String get askHeadline => 'Hangi <i>soruyu</i> sormak istersiniz?';

  @override
  String get exploreTimeBusyTitle => 'Bugün yoğunum';

  @override
  String get exploreTimeBusyBody => 'Kısa, hafif bir şey yeter';

  @override
  String get exploreTimeBalancedTitle => 'Dengeli bir gün';

  @override
  String get exploreTimeBalancedBody => 'Birkaç dakikamızı ayırabiliriz';

  @override
  String get exploreTimeFreeTitle => 'Bugün tamamen partnerimin olabilirim';

  @override
  String get exploreTimeFreeBody => 'Uzun, derin bir şey olsun';

  @override
  String get exploreJourneysDetail => 'Birlikte, adım adım. Canınız isteyince';

  @override
  String get exploreIdeasDetail => 'Buluşma ve gün fikirleri. İsterseniz bakın';

  @override
  String get guidesDoneSection => 'Tamamladıklarınız';

  @override
  String get deckQuizTitle => 'Quizler';

  @override
  String get deckGamesTitle => 'Oyunlar';

  @override
  String get deckJourneysTitle => 'Yolculuklar';

  @override
  String deckCount(int count) {
    return '$count seçenek';
  }

  @override
  String get deckRandomStart => 'Rastgele başla';

  @override
  String deckNextUp(String name) {
    return 'Bu sefer: $name';
  }

  @override
  String get deckChoose => 'Kendim seçeyim';

  @override
  String get deckChooseTitle => 'Hangisini oynayalım?';

  @override
  String get deckChooseJourney => 'Hangi yolculuk?';

  @override
  String celebrateStreakDays(int count) {
    return '$count gün üst üste';
  }

  @override
  String get celebrateStreakFirst => 'Seriniz bugün başladı';

  @override
  String get celebrateWellDone => 'Bugün de birlikteydiniz';

  @override
  String celebrateLevelUp(String stage) {
    return 'Yeni yıldız: $stage';
  }

  @override
  String celebrateLevelUpTopic(String topic) {
    return '$topic konusunda';
  }

  @override
  String get celebrateContinue => 'Devam';

  @override
  String celebrateSemantics(String line) {
    return 'Tebrikler. $line';
  }

  @override
  String get celebrateStreakUnit => 'gün üst üste';

  @override
  String get explorePlacesTitle => 'Yolculuklar ve buluşma fikirleri';

  @override
  String get explorePlacesButton => 'Yolculuklar ve buluşma fikirleri';

  @override
  String get exploreSuggestEyebrow => 'Size bir öneri';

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
  String get answerDepthIdle => 'Yazdıkça yıldızlar dolar';

  @override
  String answerDepthStars(int count) {
    return '$count yıldızlı cevap';
  }

  @override
  String get answerDepthSemantics => 'Cevabın ne kadar dolu olduğu';

  @override
  String get flowBridgeEyebrow => 'Isınma tamam';

  @override
  String get flowBridgeTitle => 'Sırada <i>günün sorusu</i>';

  @override
  String get flowBridgeBody =>
      'Isınma cevapların mühürlendi. İstersen şimdi günün sorusuna geçebilirsin; cevaplarınız ikiniz de bitirince birlikte açılır.';

  @override
  String get flowBridgeNext => 'Soruya geç';

  @override
  String get flowBridgeLater => 'Sonra';

  @override
  String get todayFlowEyebrow => 'Bugünün turu';

  @override
  String todayFlowMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adım · acele yok',
    );
    return '$_temp0';
  }

  @override
  String todayFlowWarmup(String game) {
    return 'Isınma · $game';
  }

  @override
  String get todayFlowQuestion => 'Günün sorusu';

  @override
  String get todayFlowReveal => 'Birlikte açılış';

  @override
  String get todayFlowRevealWaiting => 'İkiniz de bitirince açılır';

  @override
  String get todayFlowRevealReady => 'Açılmaya hazır';

  @override
  String get todayFlowStart => 'Isınmayla başla';

  @override
  String get todayFlowToQuestion => 'Soruya geç';

  @override
  String get todayFlowBackToWarmup => 'Isınmaya dön';

  @override
  String get todayFlowClosureBody =>
      'Turu birlikte bitirdiniz. Asıl güzel kısım şimdi: cevaplarınız üzerine konuşmak.';

  @override
  String get todayRevealEyebrow => 'Günün sorusu · açıldı';

  @override
  String get todayEncore => 'İsterseniz bir tur daha';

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
    return 'Yarın <i>$theme</i> günü. Yeni bir tur sizi bekliyor.';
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
  String get todayFlowShortWarmup => 'Isınma';

  @override
  String get todayFlowShortQuestion => 'Soru';

  @override
  String get todayFlowShortReveal => 'Açılış';

  @override
  String get echoEyebrow => 'Sözlerinizden';

  @override
  String get echoOpen => 'Bu konuşmayı yeniden aç';

  @override
  String get echoLead =>
      'Bir zamanlar böyle demiştiniz. Bugün olsa ne derdiniz?';

  @override
  String weeklyInsightDifferent(int different) {
    String _temp0 = intl.Intl.pluralLogic(
      different,
      locale: localeName,
      other:
          '$different tanesinde farklı yerdeydiniz; en güzel sohbetler orada.',
    );
    return '$_temp0';
  }

  @override
  String exploreContinueTitle(String topic) {
    return 'Bugünün sorusu $topic konusundandı';
  }

  @override
  String get exploreContinueMeta => 'Bu konuda bir tur daha ister misiniz?';

  @override
  String get todayFullTitle => 'Bugün <i>tam gün</i>';

  @override
  String get todayFullBody =>
      'Üçünü de birlikte yaptınız. Bugün ikiniz için güzel bir gündü.';

  @override
  String get todayCountedBody =>
      'Bugün birlikte bir şey yaptınız, ritminiz sürüyor. Gerisi isterseniz burada.';

  @override
  String todayRhythm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ritminiz: $count gün',
    );
    return '$_temp0';
  }

  @override
  String get togetherEyebrow => 'Bu akşam birlikte';

  @override
  String togetherMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get togetherAtHome => 'evde';

  @override
  String get togetherOutside => 'dışarıda';

  @override
  String get togetherRemote => 'uzaktan da olur';

  @override
  String get togetherAnywhere => 'her yerde';

  @override
  String get togetherDone => 'Yaptık';

  @override
  String get togetherSwap => 'Başka bir fikir';

  @override
  String get togetherDidLine =>
      'Yaptınız. Bugün birlikte bir şey daha biriktirdiniz.';

  @override
  String get togetherPhoto => 'Fotoğrafını Geçmiş\'e ekle';

  @override
  String get togetherUndo => 'Geri al';

  @override
  String get todayFlowShortTogether => 'Bu akşam';

  @override
  String todayFlowTogether(String title) {
    return 'Bu akşam · $title';
  }

  @override
  String get togetherDoneShort => 'Yaptınız';

  @override
  String todayFlowQuestionSealed(String name) {
    return 'Senin cevabın mühürlendi · $name bekleniyor';
  }

  @override
  String get todayFlowWarmupOptional => 'Isınmayı bitir, istersen';

  @override
  String todayMonthDays(int count) {
    return 'Bu ay birlikte $count gün';
  }

  @override
  String get togetherOnCall => 'telefonda da olur';

  @override
  String get flagHintRed => 'Olmaz';

  @override
  String get flagHintGrey => 'Duruma göre';

  @override
  String get flagHintGreen => 'Çok iyi';

  @override
  String get stageLivesApart => 'Ayrı evlerde yaşıyoruz';

  @override
  String todayThemeTonight(String theme, String title) {
    return 'Bugün $theme günü. Bu akşam: $title.';
  }

  @override
  String get todayFlowSeeTonight => 'Bu arada bu akşama göz at';

  @override
  String get todayFlowShortJourney => 'Yolculuk';

  @override
  String todayFlowJourney(String title) {
    return 'Yolculuk · $title';
  }

  @override
  String get todayFlowSeeJourney => 'Bu arada yolculuk adımına göz at';

  @override
  String todayTopicLine(String topic) {
    return 'Bugünün konusu: $topic';
  }

  @override
  String get todayJourneyEyebrow => 'Yolculuktan bir adım';

  @override
  String get todayJourneyStart => 'Adıma geç';

  @override
  String todayJourneyFresh(int minutes) {
    return '$minutes dk · tek soru';
  }

  @override
  String get todayJourneyOpened => 'Birlikte açtınız';

  @override
  String todayJourneyPartner(String name) {
    return '$name cevapladı · sıra sende';
  }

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
    return '$played/$total eşleşme';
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
      'Her eşleşmede iki seçenek var. İkiniz aynısını seçince o seçenek bir sonraki tura geçer; ayrı düşerseniz biraz konuşup birlikte karar verirsiniz.';

  @override
  String get quizReady => 'Hazırım';

  @override
  String quizReadyWaiting(String name) {
    return 'Sen hazırsın; $name hazır olunca başlıyor.';
  }

  @override
  String get quizApart =>
      'Ayrı düştünüz. Biraz konuşunca biriniz fikrini değiştirebilir; isterseniz yazı tura da olur.';

  @override
  String quizWaitingPick(String name) {
    return '$name henüz seçmedi…';
  }

  @override
  String quizPartnerPicked(String name) {
    return '$name seçimini yaptı. Sıra sende.';
  }

  @override
  String get quizPickHint =>
      'Hangisi sizin için daha önemli? Seçtiğin kartta yüzün belirir.';

  @override
  String get quizVs => 'ya da';

  @override
  String get quizChampionEyebrow => 'Bu haftanın kazananı';

  @override
  String get quizChampionBody =>
      'İkinizin birlikte seçtiği. Neden bu olduğunu konuşmak ister misiniz?';

  @override
  String get quizEntryAgain =>
      'Bu haftanın quizi bitti. Bir tane daha ister misiniz?';

  @override
  String quizEntryDone(String champion) {
    return 'Bu haftanın kazananı: $champion. Bir tane daha?';
  }

  @override
  String get quizEntryContinue =>
      'Yarım kalan quiziniz kaldığı yerden devam ediyor.';

  @override
  String get quizEntryLine =>
      'İki seçenek, tek kazanan. Her turu ikiniz birlikte seçiyorsunuz.';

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
  String get capsuleNudgeQuiz =>
      'Bu haftanın seçimini kapsülü açtığınız gün okumak çok tatlı olur.';

  @override
  String get capsuleNudgeBody =>
      'Az önce paylaştıklarınız tazeyken gelecekteki ikinize birkaç satır yazmaya ne dersin?';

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
  String get todayTomorrowTopic =>
      'Yarın <i>yeni bir konu</i>. Yeni bir tur sizi bekliyor.';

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
  String todayFlowWarmupContinue(int done, int total) {
    return 'Isınmayı bitir · $done/$total';
  }

  @override
  String get todayNextJourney => 'Sırada: yolculuktan bir adım';

  @override
  String get settingsSceneFigures => 'Sahnelerde Hilo & Selo';

  @override
  String get settingsSceneFiguresDetail =>
      'Kapalıyken sahnelerde bir çift yerine küçük kâğıt nesneler görünür. Yalnızca bu telefonda.';

  @override
  String get quizChampionCoin =>
      'Finali yazı tura seçti. Sizce doğru mu seçti?';

  @override
  String get boardTitle => 'Atchapoly';

  @override
  String get boardEntryLine =>
      'İkiniz için bir masa oyunu: zar, kart ve biraz cesaret.';

  @override
  String get boardLockedLineMine =>
      'Yetişkinler için; Yakınlık paketi ikinizde de açık olunca başlar.';

  @override
  String boardLockedLinePartner(String name) {
    return 'Senin tarafın açık; $name da Yakınlık paketini açınca başlar.';
  }

  @override
  String get boardLockedTitle => 'Atchapoly 18+';

  @override
  String get boardLockedBodyMine =>
      'Oyunda yakın kartlar ve pozisyon çizimleri var. Ayarlar’daki “Yakınlık paketi (18+)” ikinizde de açık olunca buradan başlar.';

  @override
  String boardLockedBodyPartner(String name) {
    return 'Senin tarafın açık. $name da Ayarlar’dan “Yakınlık paketi (18+)”i açınca oyun buradan başlar.';
  }

  @override
  String get boardLockedSettings => 'Ayarlara git';

  @override
  String get boardIntro =>
      'Zar atılır, taş ilerler. Her karede iki seçenek çıkar; biri seçilir, yapılır, puanı yazılır.';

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
  String get boardConsent => 'Pas her zaman var; oyun istendiği an biter.';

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
    return '$name oyuna çağır';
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
  String get boardLeaveTitle => 'Oyunu bitir?';

  @override
  String get boardLeaveBody =>
      'Oyun ikiniz için de biter. İstediğiniz zaman yenisini kurabilirsiniz.';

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
  String get boardPickedDone => 'Yaptık';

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
}
