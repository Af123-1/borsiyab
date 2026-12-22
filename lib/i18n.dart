// UI strings for Dari (fa) and Pashto (ps). All user-facing text lives here.
import 'verdict.dart';

/// Convert Latin digits to Persian/Arabic-Indic digits for fa/ps display.
String localNum(Object value) {
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value.toString().replaceAllMapped(
      RegExp(r'[0-9]'), (m) => fa[int.parse(m.group(0)!)]);
}

class L {
  final String lang; // 'fa' | 'ps'
  const L(this.lang);
  bool get isFa => lang == 'fa';

  String _p(String fa, String ps) => isFa ? fa : ps;

  String get appName => _p('بورسیه‌یاب', 'بورسیه‌یاب');
  String get tabHome => _p('خانه', 'کور');
  String get tabList => _p('بورسیه‌ها', 'بورسونه');
  String get tabMatches => _p('مناسب من', 'زما لپاره مناسب');
  String get tabSaved => _p('ذخیره‌ها', 'خوندي شوي');
  String get tabMore => _p('بیشتر', 'نور');

  String get searchHint =>
      _p('بورسیه، کشور یا رشته را جستجو کن', 'بورس، هېواد یا رشته ولټوه');
  String get nearestDeadlines =>
      _p('نزدیک‌ترین ددلاین‌ها', 'نږدې ډیډلاینونه');
  String get allScholarships => _p('همه بورسیه‌ها', 'ټول بورسونه');
  String get viewAll => _p('دیدن همه', 'ټول وګوره');
  String get buildProfile => _p('پروفایلت را بساز', 'خپل پروفایل جوړ کړه');
  String get buildProfileSub => _p(
      'به ۷ سؤال جواب بده؛ بورسیه‌های مناسب خودت را ببین',
      '۷ پوښتنو ته ځواب ورکړه؛ خپل مناسب بورسونه وګوره');
  String get profileReady => _p('پروفایلت آماده است', 'ستا پروفایل چمتو دی');
  String get seeMatches => _p('مناسب‌های من را ببین', 'زما مناسب وګوره');
  String get start => _p('شروع کن', 'پیل کړه');
  String get skip => _p('رد کن', 'پرېږده');
  String get next => _p('بعدی', 'بل');
  String get back => _p('برگرد', 'شاته');
  String get continueLabel => _p('ادامه بده', 'دوام ورکړه');
  String get chooseOne => _p('یک گزینه را انتخاب کن', 'یو انتخاب وټاکه');

  String daysLeft(int n) => n == 0
      ? _p('امروز آخرین روز است', 'نن وروستۍ ورځ ده')
      : _p('${localNum(n)} روز مانده', '${localNum(n)} ورځې پاتې دي');
  String get daysLeftLabel => _p('روز مانده', 'ورځې پاتې دي');
  String get closed => _p('بسته شده', 'بند شوی');
  String get expected => _p('منتظره', 'تمه ده');
  String get rolling => _p('باز است', 'خلاص دی');
  String get deadline => _p('ددلاین', 'ډیډلاین');
  String get opensOn => _p('باز شدن ثبت نام', 'د نوم لیکنې پیل');

  String get filterAll => _p('همه', 'ټول');
  String get filterSoon => _p('بسته‌شدن نزدیک', 'نږدې بندېږي');
  String get filterWomen => _p('زنان', 'مېرمنې');
  String get filterOnline => _p('آنلاین از خانه', 'له کوره آنلاین');
  String get filterExpected => _p('منتظره', 'تمه ده');
  String foundCount(int n) =>
      _p('${localNum(n)} بورسیه پیدا شد', '${localNum(n)} بورسونه وموندل شول');
  String get emptyList => _p('بورسیه‌ای پیدا نشد', 'بورس ونه موندل شو');
  String get clearSearch => _p('جستجو را پاک کن', 'لټون پاک کړه');

  String levelName(String key) {
    switch (key) {
      case 'bachelor':
        return _p('لیسانس', 'لیسانس');
      case 'master':
        return _p('ماستری', 'ماسټري');
      case 'phd':
        return _p('دوکتورا', 'دوکتورا');
      default:
        return key;
    }
  }

  String fieldName(String key) {
    switch (key) {
      case 'cs_it':
        return _p('کمپیوتر و تکنالوژی', 'کمپیوټر او ټکنالوژي');
      case 'engineering':
        return _p('انجنیری', 'انجینري');
      case 'medicine_health':
        return _p('طب و صحت', 'طب او روغتیا');
      case 'business_econ':
        return _p('تجارت و اقتصاد', 'سوداګري او اقتصاد');
      case 'social_sciences':
        return _p('علوم اجتماعی', 'ټولنیز علوم');
      case 'humanities_law':
        return _p('علوم انسانی و حقوق', 'انساني علوم او حقوق');
      case 'natural_sciences':
        return _p('علوم طبیعی', 'طبیعي علوم');
      case 'agriculture_env':
        return _p('زراعت و محیط زیست', 'کرنه او چاپېریال');
      case 'other':
        return _p('دیگر', 'نور');
      case 'all':
        return _p('همه رشته‌ها', 'ټولې رشتې');
      default:
        return key;
    }
  }

  String englishName(String key) {
    switch (key) {
      case 'none':
        return _p('بدون سند زبان', 'بې ژبې سند');
      case 'basic':
        return _p('انگلیسی ابتدایی', 'ابتدايي انګلیسي');
      case 'ielts_lt6':
        return _p('آیلتس کمتر از ۶', 'IELTS له ۶ کم');
      case 'ielts_6_65':
        return _p('آیلتس ۶ تا ۶.۵', 'IELTS ۶ تر ۶.۵');
      case 'ielts_65plus':
        return _p('آیلتس ۶.۵ یا بالاتر', 'IELTS ۶.۵ یا لوړ');
      default:
        return key;
    }
  }

  String gpaName(String key) {
    switch (key) {
      case 'lt60':
        return _p('کمتر از ۶۰٪', 'له ۶۰٪ کم');
      case '60_70':
        return _p('۶۰ تا ۷۰٪', '۶۰ تر ۷۰٪');
      case '70_80':
        return _p('۷۰ تا ۸۰٪', '۷۰ تر ۸۰٪');
      case '80plus':
        return _p('۸۰٪ یا بالاتر', '۸۰٪ یا لوړ');
      case 'unknown':
        return _p('نمی‌دانم', 'نه پوهېږم');
      default:
        return key;
    }
  }

  String ageName(String key) {
    switch (key) {
      case 'lt21':
        return _p('کمتر از ۲۱', 'له ۲۱ کم');
      case '21_24':
        return _p('۲۱ تا ۲۴', '۲۱ تر ۲۴');
      case '25_30':
        return _p('۲۵ تا ۳۰', '۲۵ تر ۳۰');
      case '31_35':
        return _p('۳۱ تا ۳۵', '۳۱ تر ۳۵');
      case 'gt35':
        return _p('بیشتر از ۳۵', 'له ۳۵ ډېر');
      default:
        return key;
    }
  }

  String residenceName(String key) {
    switch (key) {
      case 'afghanistan':
        return _p('داخل افغانستان', 'په افغانستان کې دننه');
      case 'abroad':
        return _p('خارج از افغانستان', 'له افغانستان بهر');
      default:
        return key;
    }
  }

  String genderName(String key) {
    switch (key) {
      case 'female':
        return _p('زن', 'مېرمن');
      case 'male':
        return _p('مرد', 'نارینه');
      case 'unspecified':
        return _p('نمی‌گویم', 'نه وایم');
      default:
        return key;
    }
  }

  // Wizard questions
  String get qDegree => _p('کدام مقطع را می‌خواهی؟', 'کومه کچه غواړې؟');
  String get qField => _p('رشته‌ات چیست؟', 'ستا رشته څه ده؟');
  String get qGpa => _p('نمره‌هایت حدوداً چقدر است؟', 'ستا نمرې شاوخوا څومره دي؟');
  String get qEnglish =>
      _p('انگلیسی‌ات در چه سطحی است؟', 'ستا انګلیسي په کومه کچه ده؟');
  String get qAge => _p('سنت چقدر است؟', 'ستا عمر څومره دی؟');
  String get qResidence =>
      _p('حالا کجا زندگی می‌کنی؟', 'اوس چېرته اوسېږې؟');
  String get qGender => _p('جنسیتت چیست؟', 'ستا جنس څه دی؟');
  String wizardStep(int i, int total) => _p(
      'سؤال ${localNum(i)} از ${localNum(total)}',
      'پوښتنه ${localNum(i)} له ${localNum(total)}');
  String get profileDoneTitle => _p('پروفایلت ساخته شد', 'ستا پروفایل جوړ شو');
  String get profileDoneBody => _p(
      'حالا بورسیه‌ها را بر اساس شرایط خودت می‌بینی.',
      'اوس بورسونه ستا د شرایطو له مخې ګورې.');

  // Verdicts
  String get verdictEligible => _p('مناسب تو است', 'ستا لپاره مناسب دی');
  String get verdictMaybe => _p('شاید مناسب باشد', 'شاید مناسب وي');
  String get verdictNot => _p('مناسب نیست', 'مناسب نه دی');
  String get groupEligible => _p('مناسب تو', 'ستا لپاره مناسب');
  String get groupMaybe => _p('شاید مناسب', 'شاید مناسب');
  String get groupNot => _p('مناسب نیست', 'مناسب نه دي');
  String get buildProfileFirst => _p(
      'اول پروفایلت را بساز تا بورسیه‌های مناسب خودت را ببینی.',
      'لومړی خپل پروفایل جوړ کړه چې خپل مناسب بورسونه وګورې.');
  String get nextActionApply =>
      _p('اسناد را آماده کن و اپلای کن', 'اسناد چمتو کړه او غوښتنه وکړه');
  String get nextActionFix =>
      _p('این کمبود را جبران کن', 'دا نیمګړتیا پوره کړه');
  String get noMatchesYet => _p(
      'فعلاً بورسیه‌ای با شرایط تو پیدا نشد. پروفایلت را چک کن یا بعداً دوباره بیا.',
      'اوس ستا له شرایطو سره بورس ونه موندل شو. پروفایل دې وګوره یا وروسته بیا راشه.');
  String matchesCount(int n) => _p(
      '${localNum(n)} بورسیه برای تو', '${localNum(n)} بورسونه ستا لپاره');

  String reasonText(VerdictReason r) {
    final d = r.detail ?? '';
    switch (r.key) {
      case 'closed':
        return _p('ددلاین این بورسیه گذشته است.', 'د دې بورس ډیډلاین تېر شوی دی.');
      case 'eligibleOk':
        return _p('شرایط اصلی را داری؛ اسناد را آماده کن و اپلای کن.',
            'اصلي شرایط لرې؛ اسناد چمتو کړه او غوښتنه وکړه.');
      case 'levelMismatch':
        return _p('این بورسیه برای مقطع انتخابی تو نیست.',
            'دا بورس ستا د ټاکلې کچې لپاره نه دی.');
      case 'fieldMismatch':
        return _p('رشته تو در این بورسیه شامل نیست.',
            'ستا رشته په دې بورس کې شامله نه ده.');
      case 'womenOnly':
        return _p('این بورسیه فقط برای زنان است.', 'دا بورس یوازې د مېرمنو لپاره دی.');
      case 'womenOnlyConfirm':
        return _p(
            'این بورسیه فقط برای زنان است؛ در پروفایل جنسیتت را مشخص کن.',
            'دا بورس یوازې د مېرمنو لپاره دی؛ په پروفایل کې خپل جنس مشخص کړه.');
      case 'residenceInsideAf':
        return _p('فقط برای متقاضیان داخل افغانستان است.',
            'یوازې په افغانستان کې دننه غوښتونکو لپاره دی.');
      case 'residenceNeighbours':
        return _p(
            'برای افغان‌های داخل افغانستان و کشورهای همسایه است؛ محل زندگی‌ات را چک کن.',
            'د افغانستان دننه او ګاونډیو هېوادونو افغانانو لپاره دی؛ خپل استوګنځی وګوره.');
      case 'gpaUnknown':
        return _p('حداقل نمره ${localNum(d)}٪ لازم است؛ نمره‌ات را مشخص کن.',
            'لږ تر لږه ${localNum(d)}٪ نمره په کار ده؛ خپله نمره مشخص کړه.');
      case 'gpaBelow':
        return _p('حداقل نمره ${localNum(d)}٪ لازم است.',
            'لږ تر لږه ${localNum(d)}٪ نمره په کار ده.');
      case 'gpaBorderline':
        return _p('حداقل نمره ${localNum(d)}٪ است؛ نمره دقیق‌ات را چک کن.',
            'لږ تر لږه نمره ${localNum(d)}٪ ده؛ کرې نمره دې وګوره.');
      case 'ageAbove':
        return _p('حد سن ${localNum(d)} سال است.',
            'د عمر حد ${localNum(d)} کاله دی.');
      case 'ageBorderline':
        return _p('حد سن ${localNum(d)} سال است؛ سن دقیق‌ات را چک کن.',
            'د عمر حد ${localNum(d)} کاله دی؛ کرې عمر دې وګوره.');
      case 'englishBelow':
        return _p('سند زبان لازم است: ${englishName(d)}.',
            'د ژبې سند په کار دی: ${englishName(d)}.');
      default:
        return r.key;
    }
  }

  // Detail
  String get detailTitle => _p('جزئیات بورسیه', 'د بورس جزئیات');
  String get eligibility => _p('شرایط', 'شرایط');
  String get documents => _p('اسناد لازم', 'اړین اسناد');
  String documentsProgress(int done, int total) => _p(
      '${localNum(done)} از ${localNum(total)} آماده است',
      '${localNum(done)} له ${localNum(total)} چمتو دي');
  String get howToApply => _p('چطور اپلای کنم؟', 'څنګه غوښتنه وکړم؟');
  String get howToApplyBody => _p(
      'اسناد را آماده کن، بعد در سایت رسمی ثبت نام کن. ثبت نام بورسیه‌های واقعی رایگان است.',
      'اسناد چمتو کړه، بیا په رسمي سایټ کې نوم لیکنه وکړه. د ریښتینو بورسونو نوم لیکنه وړیا ده.');
  String get applyOfficial =>
      _p('اپلای در سایت رسمی', 'په رسمي سایټ کې غوښتنه');
  String get save => _p('ذخیره', 'خوندي کړه');
  String get savedLabel => _p('ذخیره شده', 'خوندي شوی');
  String get remind => _p('یادآوری', 'یادونه');
  String get share => _p('اشتراک', 'شریکول');
  String get lastChecked => _p('آخرین چک', 'وروستی چیک');
  String get antiFraudTitle => _p('مراقب فریب باش', 'له فریب څخه ځان وساته');
  String get antiFraudBody => _p(
      'بورسیه واقعی برای ثبت نام پول نمی‌گیرد و سیت تضمینی وجود ندارد. فقط از لینک رسمی اپلای کن.',
      'ریښتینی بورس د نوم لیکنې لپاره پیسې نه اخلي او تضمیني څوکۍ نشته. یوازې له رسمي لینک څخه غوښتنه وکړه.');
  String get shareCardTitle => _p('کارت اشتراک', 'د شریکولو کارت');
  String get copyText => _p('متن را کپی کن', 'متن کاپي کړه');
  String get copied => _p('کپی شد', 'کاپي شو');
  String get checkEligibility =>
      _p('ببین برای تو مناسب است؟', 'وګوره ستا لپاره مناسب دی؟');

  String shareText(String name, String days, String url) => _p(
      '🎓 $name\n⏳ $days\nاپلای رایگان در سایت رسمی:\n$url\n\nبا بورسیه‌یاب پیدا شد.',
      '🎓 $name\n⏳ $days\nپه رسمي سایټ کې وړیا غوښتنه:\n$url\n\nد بورسیه‌یاب له لارې وموندل شو.');

  // Saved / reminders
  String get noSaved => _p(
      'هنوز بورسیه‌ای ذخیره نکرده‌ای.', 'تر اوسه دې بورس نه دی خوندي کړی.');
  String get remindersTitle => _p('یادآوری‌ها', 'یادونې');
  String get remind7 => _p('۷ روز قبل', '۷ ورځې مخکې');
  String get remind2 => _p('۲ روز قبل', '۲ ورځې مخکې');
  String get noReminders => _p(
      'برای یک بورسیه یادآوری را فعال کن تا ددلاینش را از دست ندهی.',
      'د یوه بورس یادونه فعاله کړه چې ډیډلاین یې له لاسه ورنه کړې.');
  String notifTitle(String name) => _p('ددلاین نزدیک است', 'ډیډلاین نږدې دی');
  String notifBody(String name, int days) => _p(
      '$name: ${localNum(days)} روز تا ددلاین مانده است.',
      '$name: تر ډیډلاین ${localNum(days)} ورځې پاتې دي.');
  String get notifChannelName => _p('یادآوری ددلاین', 'د ډیډلاین یادونه');
  String get notifDenied => _p(
      'اجازه اعلان داده نشده است؛ از تنظیمات گوشی فعالش کن.',
      'د خبرتیا اجازه نه ده ورکړل شوې؛ د ټیلیفون له تنظیماتو یې فعاله کړه.');

  // Settings
  String get settings => _p('تنظیمات', 'تنظیمات');
  String get language => _p('زبان', 'ژبه');
  String get appearance => _p('حالت نمایش', 'د ښودلو حالت');
  String get appearanceAuto => _p('خودکار', 'اتومات');
  String get appearanceLight => _p('روز', 'ورځ');
  String get appearanceDark => _p('شب', 'شپه');
  String get myProfile => _p('پروفایل من', 'زما پروفایل');
  String get editProfile => _p('ویرایش پروفایل', 'پروفایل سم کړه');
  String get about => _p('درباره بورسیه‌یاب', 'د بورسیه‌یاب په اړه');
  String get aboutBody => _p(
      'بورسیه‌یاب بورسیه‌های تاییدشده را با ددلاین دقیق نشان می‌دهد و بر اساس شرایط خودت می‌گوید کدام برای تو مناسب است. داده‌ها از سایت‌های رسمی چک می‌شوند.',
      'بورسیه‌یاب تایید شوي بورسونه له کرې ډیډلاین سره ښيي او ستا د شرایطو له مخې وايي کوم ستا لپاره مناسب دي. معلومات له رسمي سایټونو چیک کېږي.');
  String get dataCheckedOn => _p('داده‌ها چک شده در', 'معلومات چیک شوي په');

  // Onboarding
  String get ob1Title => _p('بورسیه مناسب خودت را پیدا کن',
      'خپل مناسب بورس ومومه');
  String get ob1Body => _p(
      'به ۷ سؤال کوتاه جواب بده؛ اپ می‌گوید کدام بورسیه برای تو مناسب است و چرا.',
      '۷ لنډو پوښتنو ته ځواب ورکړه؛ اپ وايي کوم بورس ستا لپاره مناسب دی او ولې.');
  String get ob2Title => _p('ددلاین را از دست نده', 'ډیډلاین له لاسه مه ورکوه');
  String get ob2Body => _p(
      'برای هر بورسیه روزهای مانده را می‌بینی و قبل از بسته‌شدن یادآوری می‌گیری.',
      'د هر بورس پاتې ورځې ګورې او له بندېدو مخکې یادونه اخلې.');
  String get ob3Title => _p('بدون فریب اپلای کن', 'بې فریبه غوښتنه وکړه');
  String get ob3Body => _p(
      'لینک رسمی و چک‌لیست اسناد به دری و پشتو؛ بورسیه واقعی پول نمی‌گیرد.',
      'رسمي لینک او د اسنادو چک‌لېست په دري او پښتو؛ ریښتینی بورس پیسې نه اخلي.');
}
