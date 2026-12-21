// Data models for Borsiyab. Pure Dart, no Flutter imports.

/// One scholarship record from assets/scholarships.json (or the remote update).
class Scholarship {
  final String id;
  final String nameLatin;
  final String nameFa;
  final String namePs;
  final String countryFa;
  final String countryPs;
  final String tileCode;
  final List<String> levels; // bachelor | master | phd
  final List<String> fields; // field groups, or ["all"]
  final String? deadlineISO; // ISO date or datetime, null when expected/rolling
  final String? opensISO;
  final String? expectedLabelFa;
  final String? expectedLabelPs;
  final String deadlineNoteFa;
  final String deadlineNotePs;
  final String fundingFa;
  final String fundingPs;
  final String englishMin; // none | basic | ielts_lt6 | ielts_6_65 | ielts_65plus
  final int? minGpa;
  final int? maxAge;
  final Map<String, int>? minGpaByLevel;
  final Map<String, int>? maxAgeByLevel;
  final String residenceRule; // any | inside_af | af_or_neighbours
  final bool womenOnly;
  final bool online;
  final String status; // open | expected | rolling
  final String officialUrl;
  final List<String> checklistFa;
  final List<String> checklistPs;
  final String? honestyNoteFa;
  final String? honestyNotePs;
  final String lastChecked;

  const Scholarship({
    required this.id,
    required this.nameLatin,
    required this.nameFa,
    required this.namePs,
    required this.countryFa,
    required this.countryPs,
    required this.tileCode,
    required this.levels,
    required this.fields,
    required this.deadlineISO,
    required this.opensISO,
    required this.expectedLabelFa,
    required this.expectedLabelPs,
    required this.deadlineNoteFa,
    required this.deadlineNotePs,
    required this.fundingFa,
    required this.fundingPs,
    required this.englishMin,
    required this.minGpa,
    required this.maxAge,
    required this.minGpaByLevel,
    required this.maxAgeByLevel,
    required this.residenceRule,
    required this.womenOnly,
    required this.online,
    required this.status,
    required this.officialUrl,
    required this.checklistFa,
    required this.checklistPs,
    required this.honestyNoteFa,
    required this.honestyNotePs,
    required this.lastChecked,
  });

  factory Scholarship.fromJson(Map<String, dynamic> j) {
    List<String> strs(String k) =>
        ((j[k] as List?) ?? const []).map((e) => e.toString()).toList();
    Map<String, int>? intMap(String k) {
      final v = j[k];
      if (v == null) return null;
      return (v as Map).map((key, value) =>
          MapEntry(key.toString(), (value as num).toInt()));
    }

    return Scholarship(
      id: j['id'] as String,
      nameLatin: j['nameLatin'] as String? ?? '',
      nameFa: j['nameFa'] as String? ?? '',
      namePs: j['namePs'] as String? ?? '',
      countryFa: j['countryFa'] as String? ?? '',
      countryPs: j['countryPs'] as String? ?? '',
      tileCode: j['tileCode'] as String? ?? '??',
      levels: strs('levels'),
      fields: strs('fields'),
      deadlineISO: j['deadlineISO'] as String?,
      opensISO: j['opensISO'] as String?,
      expectedLabelFa: j['expectedLabelFa'] as String?,
      expectedLabelPs: j['expectedLabelPs'] as String?,
      deadlineNoteFa: j['deadlineNoteFa'] as String? ?? '',
      deadlineNotePs: j['deadlineNotePs'] as String? ?? '',
      fundingFa: j['fundingFa'] as String? ?? '',
      fundingPs: j['fundingPs'] as String? ?? '',
      englishMin: j['englishMin'] as String? ?? 'none',
      minGpa: (j['minGpa'] as num?)?.toInt(),
      maxAge: (j['maxAge'] as num?)?.toInt(),
      minGpaByLevel: intMap('minGpaByLevel'),
      maxAgeByLevel: intMap('maxAgeByLevel'),
      residenceRule: j['residenceRule'] as String? ?? 'any',
      womenOnly: j['womenOnly'] as bool? ?? false,
      online: j['online'] as bool? ?? false,
      status: j['status'] as String? ?? 'open',
      officialUrl: j['officialUrl'] as String? ?? '',
      checklistFa: strs('checklistFa'),
      checklistPs: strs('checklistPs'),
      honestyNoteFa: j['honestyNoteFa'] as String?,
      honestyNotePs: j['honestyNotePs'] as String?,
      lastChecked: j['lastChecked'] as String? ?? '',
    );
  }

  DateTime? get deadline =>
      deadlineISO == null ? null : DateTime.tryParse(deadlineISO!);
  DateTime? get opens => opensISO == null ? null : DateTime.tryParse(opensISO!);

  /// Whole days from [today] (date only) until the deadline date; null if none.
  int? daysLeft(DateTime today) {
    final d = deadline;
    if (d == null) return null;
    final t = DateTime(today.year, today.month, today.day);
    final dd = DateTime(d.year, d.month, d.day);
    return dd.difference(t).inDays;
  }

  bool isClosed(DateTime today) {
    final left = daysLeft(today);
    return left != null && left < 0;
  }

  bool get isExpected => status == 'expected';
  bool get isRolling => status == 'rolling';

  int? minGpaFor(String level) => minGpaByLevel?[level] ?? minGpa;
  int? maxAgeFor(String level) => maxAgeByLevel?[level] ?? maxAge;
}

/// The user's answers to the 7 profile questions. Null fields = not answered.
class Profile {
  String? degree; // bachelor | master | phd
  String? field; // field group key
  String? gpaBand; // lt60 | 60_70 | 70_80 | 80plus | unknown
  String? english; // none | basic | ielts_lt6 | ielts_6_65 | ielts_65plus
  String? ageBand; // lt21 | 21_24 | 25_30 | 31_35 | gt35
  String? residence; // afghanistan | abroad
  String? gender; // female | male | unspecified

  Profile({
    this.degree,
    this.field,
    this.gpaBand,
    this.english,
    this.ageBand,
    this.residence,
    this.gender,
  });

  bool get isComplete =>
      degree != null &&
      field != null &&
      gpaBand != null &&
      english != null &&
      ageBand != null &&
      residence != null &&
      gender != null;

  Map<String, dynamic> toJson() => {
        'degree': degree,
        'field': field,
        'gpaBand': gpaBand,
        'english': english,
        'ageBand': ageBand,
        'residence': residence,
        'gender': gender,
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        degree: j['degree'] as String?,
        field: j['field'] as String?,
        gpaBand: j['gpaBand'] as String?,
        english: j['english'] as String?,
        ageBand: j['ageBand'] as String?,
        residence: j['residence'] as String?,
        gender: j['gender'] as String?,
      );
}

/// Field groups used by the wizard and the data file.
const fieldGroups = <String>[
  'cs_it',
  'engineering',
  'medicine_health',
  'business_econ',
  'social_sciences',
  'humanities_law',
  'natural_sciences',
  'agriculture_env',
  'other',
];

/// Rank of an English level so requirements can be compared numerically.
int englishRank(String level) {
  switch (level) {
    case 'none':
      return 0;
    case 'basic':
      return 1;
    case 'ielts_lt6':
      return 2;
    case 'ielts_6_65':
      return 3;
    case 'ielts_65plus':
      return 4;
    default:
      return 0;
  }
}

/// Lower bound of a GPA band as a percentage; null when unknown.
int? gpaBandFloor(String band) {
  switch (band) {
    case 'lt60':
      return 0;
    case '60_70':
      return 60;
    case '70_80':
      return 70;
    case '80plus':
      return 80;
    default:
      return null;
  }
}

/// Upper bound of a GPA band as a percentage; null when unknown.
int? gpaBandCeil(String band) {
  switch (band) {
    case 'lt60':
      return 59;
    case '60_70':
      return 69;
    case '70_80':
      return 79;
    case '80plus':
      return 100;
    default:
      return null;
  }
}

/// Upper bound of an age band; null when open-ended (gt35).
int? ageBandCeil(String band) {
  switch (band) {
    case 'lt21':
      return 20;
    case '21_24':
      return 24;
    case '25_30':
      return 30;
    case '31_35':
      return 35;
    default:
      return null;
  }
}

/// Lower bound of an age band.
int ageBandFloor(String band) {
  switch (band) {
    case 'lt21':
      return 0;
    case '21_24':
      return 21;
    case '25_30':
      return 25;
    case '31_35':
      return 31;
    case 'gt35':
      return 36;
    default:
      return 0;
  }
}
