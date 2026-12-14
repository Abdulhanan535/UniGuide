import 'models.dart';

MeritFormula _formula(
  String id,
  String universityId,
  String label,
  String route,
  double matric,
  double inter,
  double test,
  String testLabel,
  String sourceUrl,
  String date,
  String note,
) =>
    MeritFormula(
      id: id,
      universityId: universityId,
      label: label,
      admissionRoute: route,
      components: [
        FormulaComponent('matric', 'Matric / O-Level equivalence', matric),
        FormulaComponent('inter', 'Intermediate / A-Level equivalence', inter),
        FormulaComponent('test', testLabel, test),
      ],
      calculationType: 'weighted_percentage',
      eligibilityReference: 'Programme-specific minimum intermediate percentage and required subjects.',
      effectiveFrom: '2026-11-01',
      sourceUrl: sourceUrl,
      verificationDate: date,
      verificationStatus: 'illustrative',
      note: note,
    );

final Map<String, MeritFormula> seedFormulas = {
  'nust-default': _formula(
    'nust-default', 'nust', 'NUST undergraduate merit (illustrative)', 'National test route (NET)',
    10, 40, 50, 'NUST Entry Test (NET)', 'https://ugadmissions.nust.edu.pk', '2026-12-10',
    'A commonly cited NUST pattern is 10% Matric + 40% FSc + 50% NET. Confirm the exact formula for your admission year and route.',
  ),
  'air-default': _formula(
    'air-default', 'air', 'Air University undergraduate merit (illustrative)', 'University test / NAT',
    10, 40, 50, 'Air University test / NAT', 'https://www.au.edu.pk/admissions', '2026-12-08',
    'Weights are provided for demonstration. Weightages may differ by programme, campus and admission route.',
  ),
  'comsats-default': _formula(
    'comsats-default', 'comsats', 'COMSATS undergraduate merit (illustrative)', 'NTS-NAT route',
    10, 40, 50, 'NTS-NAT', 'https://admission.comsats.edu.pk', '2026-12-06',
    'Weightages are illustrative. Check the official COMSATS admission policy for your session.',
  ),
  'fast-default': _formula(
    'fast-default', 'fast', 'FAST-NUCES undergraduate merit (illustrative)', 'FAST entry test',
    0, 50, 50, 'FAST entry test', 'https://admissions.nu.edu.pk', '2026-12-05',
    'Illustrative 50/50 split. Confirm the current prospectus; some routes also consider Matric.',
  ),
  'bahria-default': _formula(
    'bahria-default', 'bahria', 'Bahria University undergraduate merit (illustrative)', 'Bahria test / NAT',
    10, 40, 50, 'Bahria test / NAT', 'https://www.bahria.edu.pk/admissions', '2026-12-04',
    'Weights are illustrative and may vary by programme and campus.',
  ),
  'iiui-default': _formula(
    'iiui-default', 'iiui', 'IIUI undergraduate merit (illustrative)', 'IIUI admission test',
    10, 40, 50, 'IIUI admission test', 'https://www.iiu.edu.pk/admissions', '2026-12-03',
    'Weights are illustrative. Some IIUI programmes use different assessment routes.',
  ),
  'qau-default': _formula(
    'qau-default', 'qau', 'QAU test-based merit (illustrative)', 'Departmental test route',
    0, 70, 30, 'QAU departmental test', 'https://admissions.qau.edu.pk', '2026-12-02',
    'Illustrative split for test-based QAU programmes. Several QAU departments admit purely on intermediate merit.',
  ),
  'qau-pure': _formula(
    'qau-pure', 'qau', 'QAU intermediate-only merit (illustrative)', 'Intermediate merit route',
    0, 100, 0, 'Entry test', 'https://admissions.qau.edu.pk', '2026-12-02',
    'Illustrative intermediate-only route. Confirm whether your department requires a test or interview.',
  ),
  'nums-default': _formula(
    'nums-default', 'nums', 'NUMS medical & allied-health merit (illustrative)', 'MDCAT / NUMS test route',
    10, 40, 50, 'MDCAT / NUMS admission test', 'https://admissions.nums.edu.pk', '2026-12-09',
    'Illustrative 10/40/50 split. Medical admissions are governed by PMDC and provincial/central policies; always verify.',
  ),
  'ndu-default': _formula(
    'ndu-default', 'ndu', 'NDU undergraduate merit (illustrative)', 'NDU test & interview',
    10, 40, 50, 'NDU test / HAT', 'https://www.ndu.edu.pk/admissions', '2026-12-01',
    'Illustrative weightages. NDU may combine test, interview and academic merit differently.',
  ),
};
