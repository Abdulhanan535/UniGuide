/// UniGuide Pakistan — domain models.
/// These mirror the Firestore documents described in the product brief.

class University {
  final String id;
  final String name;
  final String shortName;
  final String monogram;
  final String type;
  final String city;
  final String campus;
  final String address;
  final String website;
  final String admissionPortal;
  final String description;
  final List<String> faculties;
  final int color1;
  final int color2;
  final bool featured;
  final String verificationDate;
  final String sourceUrl;

  const University({
    required this.id,
    required this.name,
    required this.shortName,
    required this.monogram,
    required this.type,
    required this.city,
    required this.campus,
    required this.address,
    required this.website,
    required this.admissionPortal,
    required this.description,
    required this.faculties,
    required this.color1,
    required this.color2,
    this.featured = false,
    required this.verificationDate,
    required this.sourceUrl,
  });
}

class Program {
  final String id;
  final String universityId;
  final String name;
  final String category;
  final String degree;
  final String duration;
  final String discipline;
  final double minInter;
  final List<String> subjects;
  final List<String> tests;
  final String formulaId;
  final List<String> backgrounds;
  final List<String> sessions;
  final int fee;
  final double? closing2025;
  final double? closing2024;

  const Program({
    required this.id,
    required this.universityId,
    required this.name,
    required this.category,
    required this.degree,
    required this.duration,
    required this.discipline,
    required this.minInter,
    required this.subjects,
    required this.tests,
    required this.formulaId,
    required this.backgrounds,
    required this.sessions,
    required this.fee,
    this.closing2025,
    this.closing2024,
  });

  List<MeritYear> get meritHistory {
    final out = <MeritYear>[];
    if (closing2025 != null) out.add(MeritYear.build(2025, closing2025!));
    if (closing2024 != null) out.add(MeritYear.build(2024, closing2024!));
    return out;
  }
}

class FormulaComponent {
  final String key;
  final String label;
  final double weight;
  const FormulaComponent(this.key, this.label, this.weight);
}

class MeritFormula {
  final String id;
  final String universityId;
  final String label;
  final String admissionRoute;
  final List<FormulaComponent> components;
  final String calculationType;
  final String eligibilityReference;
  final String effectiveFrom;
  final String sourceUrl;
  final String verificationDate;
  final String verificationStatus;
  final String note;

  const MeritFormula({
    required this.id,
    required this.universityId,
    required this.label,
    required this.admissionRoute,
    required this.components,
    required this.calculationType,
    required this.eligibilityReference,
    required this.effectiveFrom,
    required this.sourceUrl,
    required this.verificationDate,
    required this.verificationStatus,
    required this.note,
  });

  double get weightSum => components.fold(0, (s, c) => s + c.weight);
}

class EntryTest {
  final String id;
  final String short;
  final String name;
  final String fullName;
  final String org;
  final String purpose;
  final String format;
  final String questions;
  final String duration;
  final String validity;
  final String minScore;
  final String registration;
  final String prep;
  final List<String> acceptedBy;
  final int color;

  const EntryTest({
    required this.id,
    required this.short,
    required this.name,
    required this.fullName,
    required this.org,
    required this.purpose,
    required this.format,
    required this.questions,
    required this.duration,
    required this.validity,
    required this.minScore,
    required this.registration,
    required this.prep,
    required this.acceptedBy,
    required this.color,
  });
}

class AdmissionUpdate {
  final String id;
  final String universityId;
  final String category;
  final String title;
  final String description;
  final String published;
  final String? deadline;
  final String session;
  final String sourceUrl;
  final String verified;

  const AdmissionUpdate({
    required this.id,
    required this.universityId,
    required this.category,
    required this.title,
    required this.description,
    required this.published,
    this.deadline,
    required this.session,
    required this.sourceUrl,
    required this.verified,
  });
}

class MeritRound {
  final int listNumber;
  final String label;
  final double closing;
  const MeritRound(this.listNumber, this.label, this.closing);
}

class MeritYear {
  final int year;
  final String session;
  final bool illustrative;
  final String sourceUrl;
  final List<MeritRound> rounds;

  const MeritYear({
    required this.year,
    required this.session,
    required this.illustrative,
    required this.sourceUrl,
    required this.rounds,
  });

  factory MeritYear.build(int year, double closing) {
    final r = (double v) => (v * 10).round() / 10;
    return MeritYear(
      year: year,
      session: 'Fall $year',
      illustrative: true,
      sourceUrl: '',
      rounds: [
        MeritRound(1, '1st merit list', r(closing + 2.4)),
        MeritRound(2, '2nd merit list', r(closing + 1.2)),
        MeritRound(3, '3rd merit list', r(closing + 0.4)),
        MeritRound(4, 'Final closing merit', closing),
      ],
    );
  }

  double get finalClosing => rounds.last.closing;
}

class StudentProfile {
  String fullName;
  String email;
  String background;
  String matricO;
  String matricT;
  String interO;
  String interT;
  String testId;
  String testO;
  String testT;
  String discipline;

  StudentProfile({
    this.fullName = 'Ayesha Khan',
    this.email = 'ayesha.khan@example.com',
    this.background = 'Pre-Engineering',
    this.matricO = '1040',
    this.matricT = '1100',
    this.interO = '990',
    this.interT = '1100',
    this.testId = 'net',
    this.testO = '170',
    this.testT = '200',
    this.discipline = 'Computing',
  });

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'background': background,
        'matricO': matricO,
        'matricT': matricT,
        'interO': interO,
        'interT': interT,
        'testId': testId,
        'testO': testO,
        'testT': testT,
        'discipline': discipline,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) => StudentProfile(
        fullName: json['fullName'] as String? ?? 'Ayesha Khan',
        email: json['email'] as String? ?? 'ayesha.khan@example.com',
        background: json['background'] as String? ?? 'Pre-Engineering',
        matricO: json['matricO'] as String? ?? '1040',
        matricT: json['matricT'] as String? ?? '1100',
        interO: json['interO'] as String? ?? '990',
        interT: json['interT'] as String? ?? '1100',
        testId: json['testId'] as String? ?? 'net',
        testO: json['testO'] as String? ?? '170',
        testT: json['testT'] as String? ?? '200',
        discipline: json['discipline'] as String? ?? 'Computing',
      );
}

class SavedCalculation {
  final String id;
  final String programId;
  final String universityId;
  final String session;
  final double aggregate;
  final String date;
  final MeritInput input;

  const SavedCalculation({
    required this.id,
    required this.programId,
    required this.universityId,
    required this.session,
    required this.aggregate,
    required this.date,
    required this.input,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'programId': programId,
        'universityId': universityId,
        'session': session,
        'aggregate': aggregate,
        'date': date,
        'input': input.toJson(),
      };

  factory SavedCalculation.fromJson(Map<String, dynamic> json) => SavedCalculation(
        id: json['id'] as String,
        programId: json['programId'] as String,
        universityId: json['universityId'] as String,
        session: json['session'] as String? ?? '',
        aggregate: (json['aggregate'] as num).toDouble(),
        date: json['date'] as String? ?? '',
        input: MeritInput.fromJson((json['input'] as Map).cast<String, dynamic>()),
      );
}

class MeritInput {
  String background;
  String testId;
  String matricO;
  String matricT;
  String interO;
  String interT;
  String testO;
  String testT;

  MeritInput({
    this.background = 'Pre-Engineering',
    this.testId = 'net',
    this.matricO = '',
    this.matricT = '',
    this.interO = '',
    this.interT = '',
    this.testO = '',
    this.testT = '',
  });

  MeritInput copy() => MeritInput(
        background: background,
        testId: testId,
        matricO: matricO,
        matricT: matricT,
        interO: interO,
        interT: interT,
        testO: testO,
        testT: testT,
      );

  Map<String, dynamic> toJson() => {
        'background': background,
        'testId': testId,
        'matricO': matricO,
        'matricT': matricT,
        'interO': interO,
        'interT': interT,
        'testO': testO,
        'testT': testT,
      };

  factory MeritInput.fromJson(Map<String, dynamic> json) => MeritInput(
        background: json['background'] as String? ?? 'Pre-Engineering',
        testId: json['testId'] as String? ?? 'net',
        matricO: json['matricO']?.toString() ?? '',
        matricT: json['matricT']?.toString() ?? '',
        interO: json['interO']?.toString() ?? '',
        interT: json['interT']?.toString() ?? '',
        testO: json['testO']?.toString() ?? '',
        testT: json['testT']?.toString() ?? '',
      );
}

class PartResult {
  final String key;
  final String label;
  final double weight;
  final double? percent;
  final double? contribution;
  const PartResult(this.key, this.label, this.weight, this.percent, this.contribution);
}

class EligibilityCheck {
  final String text;
  final EligibilityKind kind;
  const EligibilityCheck(this.text, this.kind);
}

enum EligibilityKind { ok, fail, info }

class McqQuestion {
  final String id;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String topic;

  const McqQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.topic,
  });
}

class McqTest {
  final String universityId;
  final String title;
  final String description;
  final String entryTestId;
  final int minutes;
  final List<McqQuestion> questions;

  const McqTest({
    required this.universityId,
    required this.title,
    required this.description,
    required this.entryTestId,
    required this.minutes,
    required this.questions,
  });
}
