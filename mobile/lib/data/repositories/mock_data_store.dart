import '../models/app_models.dart';

/// Strictly fictional mock data matching the Backend Task List (Phase 1b)
/// so the app works offline and while the backend is unavailable.
class MockDataStore {
  MockDataStore._();

  static const List<SupportServiceModel> fictionalServices = [
    SupportServiceModel(
      id: 'svc-health-01',
      type: ServiceType.health,
      nameEn: 'Sample Health Centre',
      nameAm: 'ምሳሌ የጤና ጣቢያ (Fictional)',
      lat: 9.0192,
      lng: 38.7525,
      phone: '+251110000001',
      hours: 'Open Mon–Sat, 8am–5pm',
      languages: ['Amharic', 'Oromo', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 1.2,
    ),
    SupportServiceModel(
      id: 'svc-health-02',
      type: ServiceType.health,
      nameEn: 'Addis Hope Clinic (Fictional)',
      nameAm: 'አዲስ ተስፋ ክሊኒክ (Fictional)',
      lat: 9.0310,
      lng: 38.7610,
      phone: '+251110000002',
      hours: 'Open 24/7 Emergency Care',
      languages: ['Amharic', 'Tigrinya', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 2.4,
    ),
    SupportServiceModel(
      id: 'svc-legal-01',
      type: ServiceType.legal,
      nameEn: 'Sisters Legal Aid Desk (Fictional)',
      nameAm: 'የእህቶች የህግ ድጋፍ (Fictional)',
      lat: 9.0125,
      lng: 38.7460,
      phone: '+251110000003',
      hours: 'Mon–Fri, 8:30am–4:30pm',
      languages: ['Amharic', 'Oromo', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 1.8,
    ),
    SupportServiceModel(
      id: 'svc-legal-02',
      type: ServiceType.legal,
      nameEn: 'Bole Women Rights Center (Fictional)',
      nameAm: 'ቦሌ የሴቶች መብት ማዕከል (Fictional)',
      lat: 9.0054,
      lng: 38.7845,
      phone: '+251110000004',
      hours: 'Mon–Sat, 9am–5pm',
      languages: ['Amharic', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 3.5,
    ),
    SupportServiceModel(
      id: 'svc-counsel-01',
      type: ServiceType.counseling,
      nameEn: 'Selam Psychosocial Hub (Fictional)',
      nameAm: 'ሰላም የስነ-ልቦና ማዕከል (Fictional)',
      lat: 9.0265,
      lng: 38.7390,
      phone: '+251110000005',
      hours: 'Daily, 8am–8pm',
      languages: ['Amharic', 'Oromo', 'Tigrinya', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 1.9,
    ),
    SupportServiceModel(
      id: 'svc-shelter-01',
      type: ServiceType.shelter,
      nameEn: 'Safe Haven House (Fictional)',
      nameAm: 'ደህንነቱ የተጠበቀ መጠለያ (Fictional)',
      lat: 9.0350,
      lng: 38.7490,
      phone: '+251110000006',
      hours: '24/7 Confidential Intake',
      languages: ['Amharic', 'Oromo', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 2.7,
    ),
    SupportServiceModel(
      id: 'svc-police-01',
      type: ServiceType.police,
      nameEn: 'Women & Child Protection Unit (Fictional)',
      nameAm: 'የሴቶችና ህጻናት ጥበቃ ክፍል (Fictional)',
      lat: 9.0155,
      lng: 38.7630,
      phone: '+251110000007',
      hours: '24/7',
      languages: ['Amharic', 'Oromo', 'English'],
      cost: 'Free',
      verified: false,
      distanceKm: 1.5,
    ),
  ];

  static const List<LearnTopicModel> learnTopics = [
    LearnTopicModel(
      id: 'what-is-gbv',
      title: 'What is GBV?',
      summary:
          'Gender-Based Violence (GBV) is any harmful act directed at a person because of their gender. It includes physical, emotional, sexual, and economic harm.',
      keyPoints: [
        'GBV is never the survivor’s fault.',
        'Harm can happen at home, at work, in school, or online.',
        'Confidential medical, legal, and counseling support is available.',
      ],
      mythsAndFacts: [
        MythFactPair(
          myth: 'Family matters should always stay private.',
          fact: 'Everyone has the right to safety. Seeking help protects your health and future.',
        ),
        MythFactPair(
          myth: 'Only physical injury counts as violence.',
          fact: 'Threats, isolation, controlling money, and verbal abuse are also forms of GBV.',
        ),
      ],
      relatedServiceType: ServiceType.counseling,
    ),
    LearnTopicModel(
      id: 'healthy-relationships',
      title: 'Healthy Relationships',
      summary:
          'Healthy relationships are built on mutual respect, trust, honesty, and equal decision-making without fear or intimidation.',
      keyPoints: [
        'You should always feel safe to say no.',
        'Respect means supporting your friendships, education, and independence.',
        'Jealousy and monitoring your phone are warning signs, not love.',
      ],
      mythsAndFacts: [
        MythFactPair(
          myth: 'Checking your partner’s phone shows they care.',
          fact: 'Controlling who you talk to or tracking your movement is a sign of abuse.',
        ),
      ],
      relatedServiceType: ServiceType.counseling,
    ),
    LearnTopicModel(
      id: 'consent-rights',
      title: 'Consent & Your Rights',
      summary:
          'Consent must be freely given, clear, and ongoing. Under Ethiopian law, violence, coercion, and harassment are punishable offenses.',
      keyPoints: [
        'Silence or fear is never consent.',
        'You have the right to free emergency medical care and legal aid.',
        'You can report anonymously or request a confidential referral.',
      ],
      mythsAndFacts: [
        MythFactPair(
          myth: 'You must pay for a medical report before getting help.',
          fact: 'One-stop centers and public clinics provide survivor-centered care without upfront barriers.',
        ),
      ],
      relatedServiceType: ServiceType.legal,
    ),
    LearnTopicModel(
      id: 'safety-tips',
      title: 'Safety Tips',
      summary:
          'Practical steps to protect your physical and digital safety when planning to seek support.',
      keyPoints: [
        'Use the calculator Quick Exit button or shake your phone anytime.',
        'Memorise your referral reference code instead of writing it down.',
        'Identify a trusted friend, neighbor, or safe public place you can reach quickly.',
      ],
      mythsAndFacts: [
        MythFactPair(
          myth: 'Deleting browser history is enough to hide app use.',
          fact: 'EnatSafe disguises itself as a working calculator and locks automatically after 1 minute.',
        ),
      ],
      relatedServiceType: ServiceType.shelter,
    ),
  ];

  static const List<QuizQuestionModel> quizQuestions = [
    QuizQuestionModel(
      question: 'If someone feels unsafe at home, which statement is true?',
      options: [
        'They must handle it alone.',
        'Confidential medical, legal, and shelter support is available.',
        'They can only get help if they have money.',
      ],
      correctIndex: 1,
      explanation:
          'Support centers offer confidential care, counseling, and legal aid regardless of ability to pay.',
      linkToServiceType: ServiceType.health,
    ),
    QuizQuestionModel(
      question: 'What does genuine consent mean?',
      options: [
        'Saying nothing out of fear',
        'Agreeing once means agreeing forever',
        'A free, clear, and enthusiastic choice that can be withdrawn anytime',
      ],
      correctIndex: 2,
      explanation:
          'Consent is always voluntary and can be taken back at any moment.',
      linkToServiceType: ServiceType.legal,
    ),
    QuizQuestionModel(
      question: 'How does EnatSafe protect your referral code?',
      options: [
        'It saves it on the phone forever',
        'It shows the code once and never stores it unencrypted on the phone',
        'It posts it publicly',
      ],
      correctIndex: 1,
      explanation:
          'Your reference code is shown once so no one inspecting the phone can find it.',
      linkToServiceType: ServiceType.counseling,
    ),
  ];

  static List<ProviderReferralItem> initialProviderReferrals = [
    ProviderReferralItem(
      id: 'ref-101',
      codeHashPreview: 'K7M-4XQ',
      status: 'sent',
      createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
      consentedFields: const {
        'nickname': 'Selamawit (Nickname)',
        'support_needs': ['Medical Care', 'Counseling'],
        'notes': 'Requesting confidential clinic visit tomorrow morning.',
      },
    ),
    ProviderReferralItem(
      id: 'ref-102',
      codeHashPreview: 'P9R-2TL',
      status: 'seen',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      consentedFields: const {
        'support_needs': ['Legal Support'],
        'area': 'Bole Sub-city',
      },
    ),
    ProviderReferralItem(
      id: 'ref-103',
      codeHashPreview: 'N4W-8VB',
      status: 'appointment_offered',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      consentedFields: const {
        'nickname': 'Mimi',
        'phone': '+251900000099',
        'support_needs': ['Safe Shelter', 'Counseling'],
      },
    ),
  ];

  static List<DispatchAlertItem> initialDispatchAlerts = [
    DispatchAlertItem(
      id: 1,
      code: 'A-78K2M1',
      lat: 9.0108,
      lng: 38.7613,
      accuracyM: 12.0,
      status: 'received',
      createdAt: DateTime.now().subtract(const Duration(minutes: 4)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 4)),
      contact: const {
        'nickname': 'Confidential Caller',
        'phone': '+251911000011',
      },
    ),
    DispatchAlertItem(
      id: 2,
      code: 'A-49X90B',
      lat: 9.0305,
      lng: 38.7492,
      accuracyM: 8.5,
      status: 'acknowledged',
      createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      contact: const {
        'nickname': 'Almaz',
      },
    ),
    DispatchAlertItem(
      id: 3,
      code: 'A-21W55C',
      lat: 8.9945,
      lng: 38.7890,
      accuracyM: 15.0,
      status: 'dispatched',
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 25)),
      contact: const {
        'phone': '+251922000022',
      },
    ),
  ];
}

