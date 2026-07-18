import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EducationItem {
  final String id;
  final String school;
  final String degree;
  final String year;

  EducationItem({
    required this.id,
    required this.school,
    required this.degree,
    required this.year,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'school': school,
        'degree': degree,
        'year': year,
      };

  factory EducationItem.fromJson(Map<String, dynamic> json) => EducationItem(
        id: json['id'] as String,
        school: json['school'] as String,
        degree: json['degree'] as String,
        year: json['year'] as String,
      );
}

class ExperienceItem {
  final String id;
  final String company;
  final String title;
  final String duration;
  final String description;

  ExperienceItem({
    required this.id,
    required this.company,
    required this.title,
    required this.duration,
    this.description = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'title': title,
        'duration': duration,
        'description': description,
      };

  factory ExperienceItem.fromJson(Map<String, dynamic> json) => ExperienceItem(
        id: json['id'] as String,
        company: json['company'] as String,
        title: json['title'] as String,
        duration: json['duration'] as String,
        description: json['description'] as String? ?? '',
      );
}

class ResumeLogItem {
  final String id;
  final String fileName;
  final int score;
  final DateTime date;

  ResumeLogItem({
    required this.id,
    required this.fileName,
    required this.score,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'score': score,
        'date': date.toIso8601String(),
      };

  factory ResumeLogItem.fromJson(Map<String, dynamic> json) => ResumeLogItem(
        id: json['id'] as String,
        fileName: json['fileName'] as String,
        score: json['score'] as int,
        date: DateTime.parse(json['date'] as String),
      );
}

class InterviewLogItem {
  final String id;
  final String role;
  final String category;
  final String difficulty;
  final int score;
  final DateTime date;

  InterviewLogItem({
    required this.id,
    required this.role,
    required this.category,
    required this.difficulty,
    required this.score,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'category': category,
        'difficulty': difficulty,
        'score': score,
        'date': date.toIso8601String(),
      };

  factory InterviewLogItem.fromJson(Map<String, dynamic> json) => InterviewLogItem(
        id: json['id'] as String,
        role: json['role'] as String,
        category: json['category'] as String,
        difficulty: json['difficulty'] as String,
        score: json['score'] as int,
        date: DateTime.parse(json['date'] as String),
      );
}

class ProfileState {
  final String name;
  final String email;
  final String targetRole;
  final List<String> skills;
  final List<EducationItem> education;
  final List<ExperienceItem> experience;
  final List<ResumeLogItem> resumeLogs;
  final List<InterviewLogItem> interviewLogs;

  ProfileState({
    this.name = 'Career Explorer',
    this.email = 'explorer@careerai.com',
    this.targetRole = 'Junior Flutter Developer',
    this.skills = const ['Dart', 'Flutter', 'Git'],
    this.education = const [],
    this.experience = const [],
    this.resumeLogs = const [],
    this.interviewLogs = const [],
  });

  ProfileState copyWith({
    String? name,
    String? email,
    String? targetRole,
    List<String>? skills,
    List<EducationItem>? education,
    List<ExperienceItem>? experience,
    List<ResumeLogItem>? resumeLogs,
    List<InterviewLogItem>? interviewLogs,
  }) {
    return ProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      targetRole: targetRole ?? this.targetRole,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      resumeLogs: resumeLogs ?? this.resumeLogs,
      interviewLogs: interviewLogs ?? this.interviewLogs,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'targetRole': targetRole,
        'skills': skills,
        'education': education.map((e) => e.toJson()).toList(),
        'experience': experience.map((e) => e.toJson()).toList(),
        'resumeLogs': resumeLogs.map((e) => e.toJson()).toList(),
        'interviewLogs': interviewLogs.map((e) => e.toJson()).toList(),
      };

  factory ProfileState.fromJson(Map<String, dynamic> json) {
    return ProfileState(
      name: json['name'] as String? ?? 'Career Explorer',
      email: json['email'] as String? ?? 'explorer@careerai.com',
      targetRole: json['targetRole'] as String? ?? 'Junior Flutter Developer',
      skills: (json['skills'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const ['Dart', 'Flutter', 'Git'],
      education: (json['education'] as List<dynamic>?)
              ?.map((e) => EducationItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      experience: (json['experience'] as List<dynamic>?)
              ?.map((e) => ExperienceItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      resumeLogs: (json['resumeLogs'] as List<dynamic>?)
              ?.map((e) => ResumeLogItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      interviewLogs: (json['interviewLogs'] as List<dynamic>?)
              ?.map((e) => InterviewLogItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  ProfileNotifier() : super(ProfileState()) {
    _loadProfile();
  }

  static const String _prefsKey = 'user_profile_json';
  SharedPreferences? _prefs;

  Future<void> _loadProfile() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final jsonStr = _prefs?.getString(_prefsKey);
      
      if (jsonStr != null) {
        final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
        state = ProfileState.fromJson(decoded);
      } else {
        // Build initial mock data for credentials
        state = ProfileState(
          education: [
            EducationItem(id: 'edu_1', school: 'Tech State University', degree: 'Bachelor of Computer Applications', year: '2022 - 2025'),
          ],
          experience: [
            ExperienceItem(
              id: 'exp_1',
              company: 'DevStudio Agency',
              title: 'Flutter Intern',
              duration: '6 Months (2025)',
              description: 'Responsible for developing flutter application.',
            ),
          ],
          resumeLogs: [
            ResumeLogItem(id: 'res_mock_1', fileName: 'sample_flutter_developer.pdf', score: 78, date: DateTime.now().subtract(const Duration(days: 2))),
          ],
          interviewLogs: [
            InterviewLogItem(id: 'int_mock_1', role: 'Flutter Developer', category: 'Technical', difficulty: 'Intermediate', score: 82, date: DateTime.now().subtract(const Duration(days: 1))),
          ],
        );
      }
    } catch (_) {}
  }

  Future<void> updateBio(String name, String targetRole) async {
    state = state.copyWith(name: name, targetRole: targetRole);
    await _saveProfile();
  }

  Future<void> addSkill(String skill) async {
    final cleanSkill = skill.trim();
    if (cleanSkill.isEmpty || state.skills.contains(cleanSkill)) return;
    
    state = state.copyWith(skills: [...state.skills, cleanSkill]);
    await _saveProfile();
  }

  Future<void> removeSkill(String skill) async {
    state = state.copyWith(skills: state.skills.where((s) => s != skill).toList());
    await _saveProfile();
  }

  Future<void> addEducation(String school, String degree, String year) async {
    final newItem = EducationItem(
      id: 'edu_${DateTime.now().millisecondsSinceEpoch}',
      school: school.trim(),
      degree: degree.trim(),
      year: year.trim(),
    );
    state = state.copyWith(education: [...state.education, newItem]);
    await _saveProfile();
  }

  Future<void> addExperience(String company, String title, String duration, String description) async {
    final newItem = ExperienceItem(
      id: 'exp_${DateTime.now().millisecondsSinceEpoch}',
      company: company.trim(),
      title: title.trim(),
      duration: duration.trim(),
      description: description.trim(),
    );
    state = state.copyWith(experience: [...state.experience, newItem]);
    await _saveProfile();
  }

  Future<void> addResumeLog(String fileName, int score) async {
    final newItem = ResumeLogItem(
      id: 'res_${DateTime.now().millisecondsSinceEpoch}',
      fileName: fileName,
      score: score,
      date: DateTime.now(),
    );
    state = state.copyWith(resumeLogs: [newItem, ...state.resumeLogs]);
    await _saveProfile();
  }

  Future<void> addInterviewLog({
    required String role,
    required String category,
    required String difficulty,
    required int score,
  }) async {
    final newItem = InterviewLogItem(
      id: 'int_${DateTime.now().millisecondsSinceEpoch}',
      role: role,
      category: category,
      difficulty: difficulty,
      score: score,
      date: DateTime.now(),
    );
    state = state.copyWith(interviewLogs: [newItem, ...state.interviewLogs]);
    await _saveProfile();
  }
  Future<void> updateExperienceDescription(String id, String description) async {
    state = state.copyWith(
      experience: state.experience.map((exp) {
        if (exp.id == id) {
          return ExperienceItem(
            id: exp.id,
            company: exp.company,
            title: exp.title,
            duration: exp.duration,
            description: description,
          );
        }
        return exp;
      }).toList(),
    );
    await _saveProfile();
  }
  Future<void> importExtractedProfile({
    required String name,
    required String targetRole,
    required List<String> skills,
    required List<EducationItem> education,
    required List<ExperienceItem> experience,
  }) async {
    final updatedSkills = {...state.skills, ...skills}.toList();
    
    final List<EducationItem> updatedEducation = [...state.education];
    for (final edu in education) {
      final exists = updatedEducation.any(
        (e) => e.school.toLowerCase() == edu.school.toLowerCase() && e.degree.toLowerCase() == edu.degree.toLowerCase()
      );
      if (!exists) {
        updatedEducation.add(edu);
      }
    }

    final List<ExperienceItem> updatedExperience = [...state.experience];
    for (final exp in experience) {
      final exists = updatedExperience.any(
        (e) => e.company.toLowerCase() == exp.company.toLowerCase() && e.title.toLowerCase() == exp.title.toLowerCase()
      );
      if (!exists) {
        updatedExperience.add(exp);
      }
    }

    state = state.copyWith(
      name: name.isNotEmpty ? name : state.name,
      targetRole: targetRole.isNotEmpty ? targetRole : state.targetRole,
      skills: updatedSkills,
      education: updatedEducation,
      experience: updatedExperience,
    );
    await _saveProfile();
  }

  Future<void> _saveProfile() async {
    if (_prefs != null) {
      final jsonStr = jsonEncode(state.toJson());
      await _prefs!.setString(_prefsKey, jsonStr);
    }
  }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier();
});
