import 'models.dart';

const List<String> _preeng = ['Pre-Engineering', 'ICS', 'A-Level'];
const List<String> _premed = ['Pre-Medical', 'A-Level'];
const List<String> _all = ['Pre-Engineering', 'Pre-Medical', 'ICS', 'FA', 'A-Level'];
const List<String> _business = ['Pre-Engineering', 'Pre-Medical', 'ICS', 'FA', 'A-Level'];
const List<String> _fallOnly = ['Fall 2027'];
const List<String> _bothSessions = ['Fall 2027', 'Spring 2027'];

const Map<String, int> _fees = {
  'nust': 168000,
  'air': 98000,
  'comsats': 112000,
  'fast': 185000,
  'bahria': 104000,
  'iiui': 62000,
  'qau': 48000,
  'nums': 140000,
  'ndu': 86000,
};

Program _p(
  String uid,
  String key,
  String name,
  String category, {
  String degree = 'BS',
  String duration = '4 years',
  String? discipline,
  double minInter = 60,
  List<String> subjects = const ['As per official prospectus'],
  List<String> tests = const [],
  String? formulaId,
  List<String>? backgrounds,
  List<String> sessions = _bothSessions,
  int? fee,
  double? c25,
  double? c24,
}) =>
    Program(
      id: '$uid-$key',
      universityId: uid,
      name: name,
      category: category,
      degree: degree,
      duration: duration,
      discipline: discipline ?? name.replaceFirst(RegExp(r'^BS '), '').replaceFirst('BBA', 'Business Administration'),
      minInter: minInter,
      subjects: subjects,
      tests: tests,
      formulaId: formulaId ?? '$uid-default',
      backgrounds: backgrounds ?? _preeng,
      sessions: sessions,
      fee: fee ?? _fees[uid]!,
      closing2025: c25,
      closing2024: c24,
    );

final List<Program> seedPrograms = [
  // NUST
  _p('nust', 'cs', 'BS Computer Science', 'Computing', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], sessions: _fallOnly, c25: 86.4, c24: 84.9),
  _p('nust', 'se', 'BS Software Engineering', 'Computing', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], sessions: _fallOnly, c25: 85.2, c24: 83.8),
  _p('nust', 'ai', 'BS Artificial Intelligence', 'Computing', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], sessions: _fallOnly, c25: 84.6, c24: 82.7),
  _p('nust', 'ee', 'BE Electrical Engineering', 'Engineering', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], backgrounds: _preeng, sessions: _fallOnly, c25: 80.5, c24: 78.9),
  _p('nust', 'me', 'BE Mechanical Engineering', 'Engineering', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], backgrounds: _preeng, sessions: _fallOnly, c25: 79.2, c24: 77.8),
  _p('nust', 'ce', 'BE Civil Engineering', 'Engineering', tests: ['net', 'sat'], subjects: ['Mathematics', 'Physics'], backgrounds: _preeng, sessions: _fallOnly, c25: 78.1, c24: 76.4),

  // Air University
  _p('air', 'cs', 'BS Computer Science', 'Computing', tests: ['air-test', 'nat'], subjects: ['Mathematics'], c25: 78.6, c24: 76.9),
  _p('air', 'se', 'BS Software Engineering', 'Computing', tests: ['air-test', 'nat'], subjects: ['Mathematics'], c25: 77.2, c24: 75.6),
  _p('air', 'cyber', 'BS Cyber Security', 'Computing', tests: ['air-test', 'nat'], subjects: ['Mathematics'], c25: 76.5, c24: 74.8),
  _p('air', 'ee', 'BE Electrical Engineering', 'Engineering', tests: ['air-test', 'nat'], subjects: ['Mathematics', 'Physics'], backgrounds: _preeng, c25: 72.4, c24: 70.8),
  _p('air', 'bba', 'BBA', 'Business', degree: 'BBA', tests: ['air-test', 'nat'], minInter: 50, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 70.2, c24: 68.9),

  // COMSATS
  _p('comsats', 'cs', 'BS Computer Science', 'Computing', tests: ['nat'], subjects: ['Mathematics'], c25: 81.5, c24: 79.8),
  _p('comsats', 'se', 'BS Software Engineering', 'Computing', tests: ['nat'], subjects: ['Mathematics'], c25: 80.2, c24: 78.6),
  _p('comsats', 'ai', 'BS Artificial Intelligence', 'Computing', tests: ['nat'], subjects: ['Mathematics'], c25: 79.4, c24: 77.7),
  _p('comsats', 'ds', 'BS Data Science', 'Computing', tests: ['nat'], subjects: ['Mathematics'], c25: 78.8, c24: 77.1),
  _p('comsats', 'ee', 'BE Electrical Engineering', 'Engineering', tests: ['nat'], subjects: ['Mathematics', 'Physics'], backgrounds: _preeng, c25: 75.3, c24: 73.9),
  _p('comsats', 'bba', 'BBA', 'Business', degree: 'BBA', tests: ['nat'], minInter: 50, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 70.8, c24: 69.4),

  // FAST
  _p('fast', 'cs', 'BS Computer Science', 'Computing', tests: ['fast-test', 'sat'], subjects: ['Mathematics'], sessions: _fallOnly, c25: 84.8, c24: 83.1),
  _p('fast', 'se', 'BS Software Engineering', 'Computing', tests: ['fast-test', 'sat'], subjects: ['Mathematics'], sessions: _fallOnly, c25: 83.6, c24: 82.0),
  _p('fast', 'ai', 'BS Artificial Intelligence', 'Computing', tests: ['fast-test', 'sat'], subjects: ['Mathematics'], sessions: _fallOnly, c25: 82.4, c24: 80.7),
  _p('fast', 'ds', 'BS Data Science', 'Computing', tests: ['fast-test', 'sat'], subjects: ['Mathematics'], sessions: _fallOnly, c25: 81.8, c24: 80.2),
  _p('fast', 'cyber', 'BS Cyber Security', 'Computing', tests: ['fast-test', 'sat'], subjects: ['Mathematics'], sessions: _fallOnly, c25: 80.9, c24: 79.4),

  // Bahria
  _p('bahria', 'cs', 'BS Computer Science', 'Computing', tests: ['bahria-test', 'nat'], subjects: ['Mathematics'], c25: 74.2, c24: 72.6),
  _p('bahria', 'se', 'BS Software Engineering', 'Computing', tests: ['bahria-test', 'nat'], subjects: ['Mathematics'], c25: 73.1, c24: 71.8),
  _p('bahria', 'ds', 'BS Data Science', 'Computing', tests: ['bahria-test', 'nat'], subjects: ['Mathematics'], c25: 72.4, c24: 70.9),
  _p('bahria', 'bba', 'BBA', 'Business', degree: 'BBA', tests: ['bahria-test', 'nat'], minInter: 50, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 66.8, c24: 65.4),

  // IIUI
  _p('iiui', 'cs', 'BS Computer Science', 'Computing', tests: ['iiui-test'], minInter: 50, subjects: ['Mathematics'], c25: 70.4, c24: 68.8),
  _p('iiui', 'se', 'BS Software Engineering', 'Computing', tests: ['iiui-test'], minInter: 50, subjects: ['Mathematics'], c25: 69.2, c24: 67.7),
  _p('iiui', 'bba', 'BBA', 'Business', degree: 'BBA', tests: ['iiui-test'], minInter: 50, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 63.5, c24: 62.1),
  _p('iiui', 'af', 'BS Accounting and Finance', 'Business', tests: ['iiui-test'], minInter: 50, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 62.4, c24: 61.2),

  // QAU
  _p('qau', 'cs', 'BS Computer Science', 'Computing', tests: ['qau-test'], formulaId: 'qau-default', subjects: ['Mathematics'], c25: 82.7, c24: 81.2),
  _p('qau', 'ds', 'BS Data Science', 'Computing', tests: ['qau-test'], formulaId: 'qau-default', subjects: ['Mathematics'], c25: 80.9, c24: 79.4),
  _p('qau', 'phy', 'BS Physics', 'Sciences', tests: [], formulaId: 'qau-pure', subjects: ['Physics', 'Mathematics'], backgrounds: _preeng, c25: 74.3, c24: 72.8),
  _p('qau', 'econ', 'BS Economics', 'Business', tests: [], formulaId: 'qau-pure', subjects: ['Mathematics (recommended)'], backgrounds: _business, c25: 72.8, c24: 71.3),

  // NUMS
  _p('nums', 'mbbs', 'MBBS', 'Medical', degree: 'MBBS', duration: '5 years', tests: ['mdcat'], minInter: 70, subjects: ['Biology', 'Chemistry', 'Physics'], backgrounds: _premed, fee: 220000, sessions: _fallOnly, c25: 89.4, c24: 88.7),
  _p('nums', 'bds', 'BDS', 'Medical', degree: 'BDS', duration: '4 years', tests: ['mdcat'], minInter: 65, subjects: ['Biology', 'Chemistry', 'Physics'], backgrounds: _premed, fee: 190000, sessions: _fallOnly, c25: 86.2, c24: 85.4),
  _p('nums', 'dpt', 'Doctor of Physical Therapy (DPT)', 'Medical', degree: 'DPT', duration: '5 years', tests: ['nums-test'], minInter: 60, subjects: ['Biology', 'Chemistry', 'Physics'], backgrounds: _premed, fee: 120000, c25: 79.8, c24: 78.5),
  _p('nums', 'mlt', 'BS Medical Laboratory Technology', 'Medical', tests: ['nums-test'], minInter: 50, subjects: ['Biology', 'Chemistry'], backgrounds: _premed, fee: 90000, c25: 71.4, c24: 70.2),

  // NDU
  _p('ndu', 'ir', 'BS International Relations', 'Social Sciences', tests: ['ndu-test', 'hat'], minInter: 55, subjects: ['No specific subject requirement'], backgrounds: _all, c25: 72.6, c24: 71.2),
  _p('ndu', 'pcs', 'BS Peace and Conflict Studies', 'Social Sciences', tests: ['ndu-test', 'hat'], minInter: 55, subjects: ['No specific subject requirement'], backgrounds: _all, c25: 70.8, c24: 69.5),
  _p('ndu', 'bba', 'BBA', 'Business', degree: 'BBA', tests: ['ndu-test', 'hat'], minInter: 55, subjects: ['No specific subject requirement'], backgrounds: _business, c25: 68.4, c24: 67.1),
];
