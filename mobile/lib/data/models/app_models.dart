enum ServiceType {
  health('health', 'Healthcare'),
  legal('legal', 'Legal Aid'),
  counseling('counselling', 'Counseling'),
  shelter('shelter', 'Shelter'),
  police('police', 'Police');

  final String apiValue;
  final String displayLabel;
  const ServiceType(this.apiValue, this.displayLabel);

  String localizedLabel(String langCode) {
    switch (this) {
      case ServiceType.health:
        if (langCode == 'am') return 'የጤና አገልግሎት';
        if (langCode == 'om') return 'Yaala Fayyaa';
        if (langCode == 'ti') return 'ክንክን ጥዕና';
        return 'Healthcare';
      case ServiceType.legal:
        if (langCode == 'am') return 'የህግ ድጋፍ';
        if (langCode == 'om') return 'Gargaarsa Seeraa';
        if (langCode == 'ti') return 'ሕጋዊ ሓገዝ';
        return 'Legal Aid';
      case ServiceType.counseling:
        if (langCode == 'am') return 'የስነ-ልቦና ምክር';
        if (langCode == 'om') return 'Gorsa Sammuu';
        if (langCode == 'ti') return 'ስነ-ልቦናዊ ምኽሪ';
        return 'Counseling';
      case ServiceType.shelter:
        if (langCode == 'am') return 'ደህንነቱ የተጠበቀ መጠለያ';
        if (langCode == 'om') return 'Iddoo Nageenyaa';
        if (langCode == 'ti') return 'ውሑስ መዕቆቢ';
        return 'Safe Shelter';
      case ServiceType.police:
        if (langCode == 'am') return 'ፖሊስ (የሴቶችና ህፃናት ክፍል)';
        if (langCode == 'om') return 'Poolisii';
        if (langCode == 'ti') return 'ፖሊስ';
        return 'Police';
    }
  }

  static ServiceType fromApi(String value) {
    final v = value.toLowerCase().trim();
    if (v == 'counseling' || v == 'counselling') return ServiceType.counseling;
    return ServiceType.values.firstWhere(
      (e) => e.apiValue == v,
      orElse: () => ServiceType.health,
    );
  }
}

class SupportServiceModel {
  final String id;
  final ServiceType type;
  final String nameEn;
  final String nameAm;
  final double lat;
  final double lng;
  final String phone;
  final String hours;
  final List<String> languages;
  final String cost;
  final bool verified;
  final double distanceKm;

  const SupportServiceModel({
    required this.id,
    required this.type,
    required this.nameEn,
    required this.nameAm,
    required this.lat,
    required this.lng,
    required this.phone,
    required this.hours,
    required this.languages,
    required this.cost,
    this.verified = false,
    this.distanceKm = 1.2,
  });

  String localizedName(String langCode) =>
      (langCode == 'am' && nameAm.isNotEmpty) ? nameAm : nameEn;

  factory SupportServiceModel.fromJson(Map<String, dynamic> json) {
    final nameObj = json['name'];
    String en = (json['name_en'] ?? '').toString();
    String am = (json['name_am'] ?? '').toString();
    if (nameObj is Map) {
      en = (nameObj['en'] ?? en).toString();
      am = (nameObj['am'] ?? am).toString();
    } else if (nameObj is String && nameObj.isNotEmpty) {
      en = nameObj;
      if (am.isEmpty) am = nameObj;
    }
    if (en.isEmpty) en = (json['name'] ?? '').toString();
    if (am.isEmpty) am = en;

    final langsRaw = json['languages'];
    List<String> langs;
    if (langsRaw is List) {
      langs = langsRaw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    } else if (langsRaw is String) {
      langs = langsRaw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    } else {
      langs = const ['Amharic', 'English'];
    }

    return SupportServiceModel(
      id: (json['id'] ?? '').toString(),
      type: ServiceType.fromApi((json['type'] ?? 'health').toString()),
      nameEn: en,
      nameAm: am,
      lat: (json['lat'] as num?)?.toDouble() ?? 9.0192,
      lng: (json['lng'] as num?)?.toDouble() ?? 38.7525,
      phone: (json['phone'] ?? '+251110000001').toString(),
      hours: (json['hours'] ?? 'Mon–Sat, 8am–5pm').toString(),
      languages: langs.isNotEmpty ? langs : const ['Amharic', 'English'],
      cost: (json['cost'] ?? 'Free').toString(),
      verified: json['verified'] == true,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 1.2,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.apiValue,
        'name': {'en': nameEn, 'am': nameAm},
        'name_en': nameEn,
        'name_am': nameAm,
        'lat': lat,
        'lng': lng,
        'phone': phone,
        'hours': hours,
        'languages': languages,
        'cost': cost,
        'verified': verified,
        'distance_km': distanceKm,
      };
}

class ChatOptionAction {
  final String label;
  final ServiceType? targetServiceType;
  final bool openReport;
  final String iconKey; // 'medical', 'legal', 'counseling', 'shelter'

  const ChatOptionAction({
    required this.label,
    this.targetServiceType,
    this.openReport = false,
    this.iconKey = 'medical',
  });
}

class ChatRecommendedService {
  final String id;
  final ServiceType type;
  final String name;
  final String nameAm;
  final String phone;
  final String hours;
  final double? distanceKm;

  const ChatRecommendedService({
    required this.id,
    required this.type,
    required this.name,
    required this.nameAm,
    required this.phone,
    required this.hours,
    this.distanceKm,
  });

  factory ChatRecommendedService.fromJson(Map<String, dynamic> json) {
    return ChatRecommendedService(
      id: (json['id'] ?? '').toString(),
      type: ServiceType.fromApi((json['type'] ?? 'health').toString()),
      name: (json['name'] ?? '').toString(),
      nameAm: (json['name_am'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      hours: (json['hours'] ?? '').toString(),
      distanceKm: (json['distance_km'] as num?)?.toDouble(),
    );
  }
}

class ChatMessageModel {
  final String id;
  final bool isUser;
  final String text;
  final bool dangerFlag;
  final List<ChatOptionAction> options;
  final List<ChatRecommendedService> recommendedServices;

  const ChatMessageModel({
    required this.id,
    required this.isUser,
    required this.text,
    this.dangerFlag = false,
    this.options = const [],
    this.recommendedServices = const [],
  });
}

class ChatApiResponse {
  final String answer;
  final List<ServiceType> suggestedServiceTypes;
  final bool dangerFlag;
  final List<ChatRecommendedService> recommendedServices;

  const ChatApiResponse({
    required this.answer,
    required this.suggestedServiceTypes,
    required this.dangerFlag,
    this.recommendedServices = const [],
  });

  factory ChatApiResponse.fromJson(Map<String, dynamic> json) {
    final types = (json['suggested_service_types'] as List? ?? [])
        .map((e) => ServiceType.fromApi(e.toString()))
        .toList();
    final recs = (json['recommended_services'] as List? ?? [])
        .whereType<Map>()
        .map((e) => ChatRecommendedService.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return ChatApiResponse(
      answer: (json['answer'] ?? '').toString(),
      suggestedServiceTypes: types,
      dangerFlag: json['danger_flag'] == true || json['emergency'] == true,
      recommendedServices: recs,
    );
  }
}

class AlertStateModel {
  final String code;
  final double lat;
  final double lng;
  final double accuracyM;
  final String status;
  final DateTime startedAt;

  const AlertStateModel({
    required this.code,
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.status,
    required this.startedAt,
  });

  AlertStateModel copyWith({
    double? lat,
    double? lng,
    double? accuracyM,
    String? status,
  }) {
    return AlertStateModel(
      code: code,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracyM: accuracyM ?? this.accuracyM,
      status: status ?? this.status,
      startedAt: startedAt,
    );
  }
}

class ProviderReferralItem {
  final String id;
  final String codeHashPreview;
  final String status; // sent, seen, appointment_offered
  final DateTime createdAt;
  final Map<String, dynamic> consentedFields;

  const ProviderReferralItem({
    required this.id,
    required this.codeHashPreview,
    required this.status,
    required this.createdAt,
    required this.consentedFields,
  });

  ProviderReferralItem copyWith({String? status}) {
    return ProviderReferralItem(
      id: id,
      codeHashPreview: codeHashPreview,
      status: status ?? this.status,
      createdAt: createdAt,
      consentedFields: consentedFields,
    );
  }

  factory ProviderReferralItem.fromJson(Map<String, dynamic> json) {
    return ProviderReferralItem(
      id: (json['id'] ?? '').toString(),
      codeHashPreview: (json['code'] ?? json['id'] ?? '').toString(),
      status: (json['status'] ?? 'sent').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      consentedFields:
          (json['consented_fields'] as Map<String, dynamic>?) ?? const {},
    );
  }
}

class LearnTopicModel {
  final String id;
  final String title;
  final String summary;
  final List<String> keyPoints;
  final List<MythFactPair> mythsAndFacts;
  final ServiceType relatedServiceType;

  const LearnTopicModel({
    required this.id,
    required this.title,
    required this.summary,
    required this.keyPoints,
    required this.mythsAndFacts,
    required this.relatedServiceType,
  });
}

class MythFactPair {
  final String myth;
  final String fact;

  const MythFactPair({required this.myth, required this.fact});
}

class QuizQuestionModel {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final ServiceType linkToServiceType;

  const QuizQuestionModel({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.linkToServiceType,
  });
}

class StaffAuthSession {
  final String token;
  final String username;
  final String role; // 'provider' | 'dispatcher' | 'admin'
  final int? serviceId;
  final String? serviceName;

  const StaffAuthSession({
    required this.token,
    required this.username,
    required this.role,
    this.serviceId,
    this.serviceName,
  });

  bool get isDispatcher => role == 'dispatcher' || role == 'admin';
  bool get isProvider => role == 'provider' || role == 'admin';
  bool get isAdmin => role == 'admin';
}

class DispatchAlertItem {
  final int id;
  final String code;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final String status; // 'received' | 'acknowledged' | 'dispatched' | 'closed' | 'cancelled'
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? contact;

  const DispatchAlertItem({
    required this.id,
    required this.code,
    this.lat,
    this.lng,
    this.accuracyM,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.contact,
  });

  DispatchAlertItem copyWith({
    String? status,
    DateTime? updatedAt,
  }) {
    return DispatchAlertItem(
      id: id,
      code: code,
      lat: lat,
      lng: lng,
      accuracyM: accuracyM,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      contact: contact,
    );
  }

  factory DispatchAlertItem.fromJson(Map<String, dynamic> json) {
    return DispatchAlertItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: (json['code'] ?? '').toString(),
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      accuracyM: (json['accuracy_m'] as num?)?.toDouble(),
      status: (json['status'] ?? 'received').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? DateTime.now(),
      contact: json['contact'] is Map ? Map<String, dynamic>.from(json['contact'] as Map) : null,
    );
  }
}
