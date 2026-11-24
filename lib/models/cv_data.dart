class CvData {
  CvData({
    this.fullName = '',
    this.headline = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.website = '',
    this.summary = '',
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.projects = const [],
    this.certifications = const [],
    this.languages = const [],
  });

  String fullName;
  String headline;
  String email;
  String phone;
  String location;
  String website;
  String summary;
  List<Experience> experience;
  List<Education> education;
  List<String> skills;
  List<Project> projects;
  List<String> certifications;
  List<String> languages;

  factory CvData.sample() => CvData(
    fullName: 'Alex Morgan',
    headline: 'Product Designer',
    email: 'alex@example.com',
    phone: '+1 555 0142',
    location: 'San Francisco, CA',
    website: 'alexmorgan.design',
    summary:
        'Product designer focused on accessible, thoughtful experiences that turn complex problems into clear, useful products.',
    experience: [
      Experience(
        role: 'Senior Product Designer',
        company: 'Northstar Labs',
        start: '2022',
        end: 'Present',
        description:
            'Led end-to-end design for the core platform and established a shared design system used across three product teams.',
      ),
    ],
    education: [
      Education(
        degree: 'BFA, Interaction Design',
        school: 'California College of the Arts',
        start: '2016',
        end: '2020',
      ),
    ],
    skills: ['Product strategy', 'Figma', 'User research', 'Prototyping'],
    projects: [
      Project(
        name: 'Open Design Library',
        link: 'opendesign.example',
        description: 'Created an open-source accessibility pattern library.',
      ),
    ],
    certifications: ['NN/g UX Certification'],
    languages: ['English — Native', 'Spanish — Professional'],
  );

  factory CvData.fromJson(Map<String, dynamic> json) => CvData(
    fullName: json['fullName'] as String? ?? '',
    headline: json['headline'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    location: json['location'] as String? ?? '',
    website: json['website'] as String? ?? '',
    summary: json['summary'] as String? ?? '',
    experience: _maps(json['experience']).map(Experience.fromJson).toList(),
    education: _maps(json['education']).map(Education.fromJson).toList(),
    skills: _strings(json['skills']),
    projects: _maps(json['projects']).map(Project.fromJson).toList(),
    certifications: _strings(json['certifications']),
    languages: _strings(json['languages']),
  );

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'headline': headline,
    'email': email,
    'phone': phone,
    'location': location,
    'website': website,
    'summary': summary,
    'experience': experience.map((item) => item.toJson()).toList(),
    'education': education.map((item) => item.toJson()).toList(),
    'skills': skills,
    'projects': projects.map((item) => item.toJson()).toList(),
    'certifications': certifications,
    'languages': languages,
  };

  String toCoachContext() =>
      '''
PERSONAL DETAILS
Full name: $fullName
Target role / headline: $headline
Email: $email
Phone: $phone
Location: $location
Website: $website

PROFESSIONAL SUMMARY
$summary

EXPERIENCE
${experience.isEmpty ? 'None provided.' : experience.map((e) => '- ${e.role} at ${e.company} (${e.start} - ${e.end})\n  Description: ${e.description}').join('\n')}

EDUCATION
${education.isEmpty ? 'None provided.' : education.map((e) => '- ${e.degree} at ${e.school} (${e.start} - ${e.end})\n  Details: ${e.details}').join('\n')}

SKILLS
${skills.isEmpty ? 'None provided.' : skills.map((skill) => '- $skill').join('\n')}

PROJECTS
${projects.isEmpty ? 'None provided.' : projects.map((p) => '- ${p.name} (${p.link})\n  Description: ${p.description}').join('\n')}

CERTIFICATIONS
${certifications.isEmpty ? 'None provided.' : certifications.map((item) => '- $item').join('\n')}

LANGUAGES
${languages.isEmpty ? 'None provided.' : languages.map((item) => '- $item').join('\n')}
''';

  static List<Map<String, dynamic>> _maps(dynamic value) => value is List
      ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : [];

  static List<String> _strings(dynamic value) =>
      value is List ? value.map((e) => e.toString()).toList() : [];
}

class Experience {
  Experience({
    this.role = '',
    this.company = '',
    this.start = '',
    this.end = '',
    this.description = '',
  });
  String role;
  String company;
  String start;
  String end;
  String description;
  factory Experience.fromJson(Map<String, dynamic> json) => Experience(
    role: json['role'] as String? ?? '',
    company: json['company'] as String? ?? '',
    start: json['start'] as String? ?? '',
    end: json['end'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'role': role,
    'company': company,
    'start': start,
    'end': end,
    'description': description,
  };
}

class Education {
  Education({
    this.degree = '',
    this.school = '',
    this.start = '',
    this.end = '',
    this.details = '',
  });
  String degree;
  String school;
  String start;
  String end;
  String details;
  factory Education.fromJson(Map<String, dynamic> json) => Education(
    degree: json['degree'] as String? ?? '',
    school: json['school'] as String? ?? '',
    start: json['start'] as String? ?? '',
    end: json['end'] as String? ?? '',
    details: json['details'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'degree': degree,
    'school': school,
    'start': start,
    'end': end,
    'details': details,
  };
}

class Project {
  Project({this.name = '', this.link = '', this.description = ''});
  String name;
  String link;
  String description;
  factory Project.fromJson(Map<String, dynamic> json) => Project(
    name: json['name'] as String? ?? '',
    link: json['link'] as String? ?? '',
    description: json['description'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'name': name,
    'link': link,
    'description': description,
  };
}
