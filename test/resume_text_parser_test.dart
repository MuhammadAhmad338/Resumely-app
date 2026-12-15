import 'package:cv_builder_mobile/services/resume_text_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('classic resume with bullets and date ranges', () {
    final cv = ResumeTextParser.parse('''
JANE DOE
Senior Mobile Engineer
jane.doe@example.com | +44 7700 900123 | London, UK | linkedin.com/in/janedoe

PROFESSIONAL SUMMARY
Mobile engineer with 8 years of experience building Flutter and native apps
used by millions of people.

WORK EXPERIENCE
Senior Mobile Engineer
Acme Ltd   Jan 2021 – Present
• Led the Flutter rewrite of the customer app
• Cut crash rate by 60%
Mobile Developer at Beta Corp
03/2017 - 12/2020
- Built the iOS checkout flow

EDUCATION
BSc Computer Science
University of Leeds, 2013 – 2016

SKILLS
Languages: Dart, Kotlin, Swift
Tools: Firebase, Git

LANGUAGES
English (Native), French (Fluent)

CERTIFICATIONS
Google Associate Android Developer
''');

    expect(cv.fullName, 'Jane Doe');
    expect(cv.headline, 'Senior Mobile Engineer');
    expect(cv.email, 'jane.doe@example.com');
    expect(cv.phone, '+44 7700 900123');
    expect(cv.location, 'London, UK');
    expect(cv.website, 'linkedin.com/in/janedoe');
    expect(cv.summary, startsWith('Mobile engineer with 8 years'));

    expect(cv.experience, hasLength(2));
    final first = cv.experience[0];
    expect(first.role, 'Senior Mobile Engineer');
    expect(first.company, 'Acme Ltd');
    expect(first.start, 'Jan 2021');
    expect(first.end, 'Present');
    expect(first.description, contains('• Led the Flutter rewrite'));
    expect(first.description, contains('• Cut crash rate by 60%'));
    final second = cv.experience[1];
    expect(second.role, 'Mobile Developer');
    expect(second.company, 'Beta Corp');
    expect(second.start, '03/2017');
    expect(second.end, '12/2020');

    expect(cv.education, hasLength(1));
    expect(cv.education.single.degree, 'BSc Computer Science');
    expect(cv.education.single.school, 'University of Leeds');
    expect(cv.education.single.end, '2016');

    expect(cv.skills, ['Dart', 'Kotlin', 'Swift', 'Firebase', 'Git']);
    expect(cv.languages, ['English (Native)', 'French (Fluent)']);
    expect(cv.certifications, ['Google Associate Android Developer']);
  });

  test('labelled contact lines and colon headings', () {
    final cv = ResumeTextParser.parse('''
Ahmed Khan
Data Analyst
Email: ahmed.khan@mail.com
Phone: (0300) 1234567
Lahore, Pakistan

Profile:
Analyst who turns messy data into clear decisions.

Experience:
Data Analyst — Northwind
2022 - Present
Built weekly sales dashboards in Power BI.

Education:
University of the Punjab
BS Statistics
2021

Skills:
SQL, Python, Power BI, Excel
''');

    expect(cv.fullName, 'Ahmed Khan');
    expect(cv.headline, 'Data Analyst');
    expect(cv.email, 'ahmed.khan@mail.com');
    expect(cv.phone, '(0300) 1234567');
    expect(cv.location, 'Lahore, Pakistan');
    expect(cv.summary, 'Analyst who turns messy data into clear decisions.');
    expect(cv.experience.single.role, 'Data Analyst');
    expect(cv.experience.single.company, 'Northwind');
    expect(cv.experience.single.end, 'Present');
    expect(cv.education.single.degree, 'BS Statistics');
    expect(cv.education.single.school, 'University of the Punjab');
    expect(cv.education.single.end, '2021');
    expect(cv.skills, ['SQL', 'Python', 'Power BI', 'Excel']);
  });

  test('letter-spaced headings and year ranges are not phone numbers', () {
    final cv = ResumeTextParser.parse('''
Maria Lopez
maria@lopez.dev
E X P E R I E N C E
Designer, Studio X  2019 - 2021
''');
    expect(cv.phone, isEmpty);
    expect(cv.email, 'maria@lopez.dev');
    expect(cv.experience, hasLength(1));
    expect(cv.experience.single.start, '2019');
    expect(cv.experience.single.end, '2021');
  });

  test('contactOnly picks up email, phone and website', () {
    final contact = ResumeTextParser.contactOnly(
      'Sam Lee\nsam@lee.io · +1 (415) 555-0199 · github.com/samlee',
    );
    expect(contact.email, 'sam@lee.io');
    expect(contact.phone, '+1 (415) 555-0199');
    expect(contact.website, 'github.com/samlee');
    expect(contact.fullName, isEmpty);
  });

  test('joins lines that a PDF wrapped mid-sentence', () {
    final cv = ResumeTextParser.parse('''
Alex Morgan
CONTACT
alex@example.com
EXPERIENCE
Senior Designer 2022 — Present
Northstar Labs
Led end-to-end design for the core platform and established a shared design system used
across three product teams.
• Ran weekly research sessions with customers and
turned findings into the roadmap
Designer at Studio X
2019 - 2021
''');
    expect(cv.email, 'alex@example.com');
    expect(cv.experience, hasLength(2));
    expect(
      cv.experience.first.description,
      'Led end-to-end design for the core platform and established a shared '
      'design system used across three product teams.\n'
      '• Ran weekly research sessions with customers and turned findings '
      'into the roadmap',
    );
    expect(cv.experience.last.role, 'Designer');
    expect(cv.experience.last.company, 'Studio X');
  });
}
