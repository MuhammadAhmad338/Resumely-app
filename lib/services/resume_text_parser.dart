import '../models/cv_data.dart';

/// Rule-based resume reader: turns plain resume text into [CvData] without
/// any network or AI. Used when the AI reader is unavailable, and to fill
/// in contact details the AI missed.
///
/// Contact details are reliable. Sections are found by common headings
/// ("Experience", "Education", "Skills"...). Experience and education
/// entries are split using dates and bullet points, so unusual layouts may
/// need tidying by the user.
class ResumeTextParser {
  static CvData parse(String raw) {
    final lines = _lines(raw);
    final header = <String>[];
    final sections = <String, List<String>>{};
    String? current;

    for (final line in lines) {
      final key = line.isEmpty ? null : _headingKey(line);
      if (key != null) {
        current = key;
        sections.putIfAbsent(key, () => []);
        continue;
      }
      if (current == null || current == 'contact') {
        header.add(line);
      } else {
        sections[current]!.add(line);
      }
    }

    final data = CvData();
    _fillContact(data, header, raw);

    final summary = sections['summary'];
    if (summary != null) data.summary = _paragraph(summary);
    if (data.summary.isEmpty) {
      // A long sentence in the header is usually an unlabeled summary.
      final intro = header.where((l) => l.length > 90).join(' ');
      if (intro.isNotEmpty) data.summary = _clean(intro);
    }

    data.experience = _blocks(sections['experience']).map((b) {
      final e = _entry(b);
      final (role, company) = _splitTitle(e.title, e.org);
      return Experience(
        role: role,
        company: company,
        start: e.start,
        end: e.end,
        description: e.description,
      );
    }).toList();

    data.education = _blocks(sections['education']).map((b) {
      final e = _entry(b);
      var (degree, school) = _splitTitle(e.title, e.org);
      if (_schoolWord.hasMatch(degree) && !_schoolWord.hasMatch(school)) {
        (degree, school) = (school, degree);
      }
      return Education(
        degree: degree,
        school: school,
        start: e.start,
        end: e.end,
        details: e.description,
      );
    }).toList();

    data.projects = _blocks(sections['projects']).map((b) {
      final e = _entry(b);
      final all = [...b.header, ...b.body].join(' ');
      final link = _website.firstMatch(_withoutEmails(all))?.group(0) ?? '';
      final name = _trimSeparators(e.title.replaceAll(link, ''));
      return Project(name: name, link: link, description: e.description);
    }).toList();

    data.skills = _items(sections['skills']);
    data.languages = _items(sections['languages']);
    data.certifications = _items(sections['certifications'], commas: false);
    return data;
  }

  /// Contact details found anywhere in [text] (email, phone, website).
  static CvData contactOnly(String text) {
    final data = CvData();
    _fillContact(data, _lines(text).take(12).toList(), text);
    return CvData(email: data.email, phone: data.phone, website: data.website);
  }

  // ---------------------------------------------------------------- lines

  static final _bullet = RegExp(
    r'^\s*(?:[•●▪◦‣∙·■□➢➤►✓✔\-\*–—]|\d{1,2}[.)])\s+',
  );

  static List<String> _lines(String raw) => raw
      .replaceAll('\r', '')
      .replaceAll('\t', '   ')
      .replaceAll(' ', ' ')
      .split('\n')
      .map((l) => l.replaceAll(RegExp(r' {4,}'), '   ').trim())
      .toList();

  static bool _isBullet(String line) =>
      _bullet.hasMatch(line) ||
      // A bullet glyph glued to the text, e.g. "•Built apps".
      RegExp(r'^[•●▪◦‣■➢➤►✓✔]').hasMatch(line);

  static String _stripBullet(String line) => line
      .replaceFirst(_bullet, '')
      .replaceFirst(RegExp(r'^[•●▪◦‣■➢➤►✓✔]\s*'), '')
      .trim();

  static String _clean(String s) => s.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

  static String _trimSeparators(String s) =>
      _clean(s.replaceAll(RegExp(r'^[\s|,;:•·\-–—()]+|[\s|,;:•·\-–—(]+$'), ''));

  // ------------------------------------------------------------- headings

  static const _headingWords = {
    'summary': [
      'summary',
      'professional summary',
      'career summary',
      'profile',
      'professional profile',
      'personal profile',
      'about',
      'about me',
      'objective',
      'career objective',
      'personal statement',
      'overview',
    ],
    'experience': [
      'experience',
      'work experience',
      'professional experience',
      'relevant experience',
      'employment',
      'employment history',
      'work history',
      'career history',
      'experience summary',
      'professional background',
      'internships',
      'internship experience',
    ],
    'education': [
      'education',
      'academic background',
      'educational background',
      'education and training',
      'education & training',
      'qualifications',
      'academic qualifications',
      'academics',
    ],
    'skills': [
      'skills',
      'technical skills',
      'key skills',
      'core skills',
      'professional skills',
      'soft skills',
      'hard skills',
      'competencies',
      'core competencies',
      'key competencies',
      'expertise',
      'areas of expertise',
      'skills & tools',
      'skills and tools',
      'tools',
      'technologies',
      'tech stack',
      'skills & expertise',
      'skills and expertise',
      'skill set',
      'skillset',
    ],
    'projects': [
      'projects',
      'personal projects',
      'key projects',
      'selected projects',
      'academic projects',
      'project experience',
      'portfolio',
    ],
    'certifications': [
      'certifications',
      'certification',
      'certificates',
      'licenses',
      'licenses & certifications',
      'licenses and certifications',
      'certifications & licenses',
      'courses',
      'training',
      'awards',
      'honors',
      'honours',
      'achievements',
      'awards & achievements',
      'awards and achievements',
      'honors & awards',
      'honors and awards',
      'accomplishments',
      'volunteering',
      'volunteer experience',
    ],
    'languages': ['languages', 'language skills', 'language'],
    // Contact lines are read like the header at the top.
    'contact': [
      'contact',
      'contacts',
      'contact me',
      'contact info',
      'contact information',
      'contact details',
      'personal details',
      'personal information',
      'personal info',
      'details',
      'info',
    ],
  };

  static final Map<String, String> _headingLookup = {
    for (final entry in _headingWords.entries)
      for (final word in entry.value) word: entry.key,
  };

  static String? _headingKey(String line) {
    if (line.length > 40 || _isBullet(line)) return null;
    var text = line.trim();
    // Letter-spaced headings: "E X P E R I E N C E".
    if (RegExp(r'^(?:[A-Za-z] ){3,}[A-Za-z]$').hasMatch(text)) {
      text = text.replaceAll(' ', '');
    }
    text = text
        .toLowerCase()
        .replaceAll(RegExp(r'[:：]+$'), '')
        .replaceAll(RegExp(r'[^a-z& ]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return _headingLookup[text];
  }

  // -------------------------------------------------------------- contact

  static final _email = RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+');
  static final _phone = RegExp(r'(?:\+|\(?\d)[\d\s().-]{6,}\d');
  static final _website = RegExp(
    r'(?:https?://|www\.)\S+|'
    r'(?:linkedin\.com|github\.com|behance\.net|dribbble\.com|gitlab\.com)/\S+|'
    r'\b[\w-]+(?:\.[\w-]+)*\.(?:com|dev|io|me|design|net|org|co|app|site|online|tech|ai|info)(?:/\S*)?\b',
    caseSensitive: false,
  );
  static final _location = RegExp(
    r"^[A-Za-zÀ-ÿ .'-]{2,30},\s*[A-Za-zÀ-ÿ .'-]{2,30}(?:,\s*[A-Za-zÀ-ÿ .'-]{2,30})?$",
  );
  static final _dateOnly = RegExp(r'^\d{4}\s*[-–—]\s*\d{4}$');

  static String _withoutEmails(String s) => s.replaceAll(_email, ' ');

  static String? _phoneIn(String text) {
    for (final m in _phone.allMatches(text)) {
      final value = m.group(0)!.trim();
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length < 7 || digits.length > 15) continue;
      if (_dateOnly.hasMatch(value)) continue;
      return value;
    }
    return null;
  }

  static void _fillContact(CvData data, List<String> header, String all) {
    final headerText = header.join('\n');
    data.email =
        _email.firstMatch(headerText)?.group(0) ??
        _email.firstMatch(all)?.group(0) ??
        '';
    data.phone =
        _phoneIn(headerText) ??
        _phoneIn(all.split('\n').take(25).join('\n')) ??
        '';
    final site =
        _website.firstMatch(_withoutEmails(headerText))?.group(0) ??
        _website.firstMatch(_withoutEmails(all))?.group(0);
    data.website = site == null ? '' : _trimSeparators(site);

    // Split header lines into pieces: "Jane Doe | jane@x.com | London, UK".
    final tokens = <String>[];
    for (final line in header) {
      if (line.isEmpty || line.length > 90) continue;
      tokens.addAll(
        line
            .split(RegExp(r'\s*[|•·●◆♦✉☎📞📧]\s*|\s{3,}'))
            .map(_trimSeparators)
            .where((t) => t.isNotEmpty),
      );
    }

    final rest = <String>[];
    for (final token in tokens) {
      final isContact =
          _email.hasMatch(token) ||
          (_phoneIn(token) != null &&
              token.replaceAll(RegExp(r'[\d\s()+.-]'), '').length < 4) ||
          (_website.hasMatch(token) && !token.contains(' '));
      if (isContact) continue;
      // Drop labels like "Phone:" / "Email:" left after splitting.
      final cleaned = _trimSeparators(
        token.replaceFirst(
          RegExp(
            r'^(?:phone|tel|mobile|email|e-mail|address|location|web|website|linkedin)\s*[:.]?\s*',
            caseSensitive: false,
          ),
          '',
        ),
      );
      if (cleaned.isEmpty) continue;
      if (data.location.isEmpty && _location.hasMatch(cleaned)) {
        data.location = cleaned;
        continue;
      }
      rest.add(cleaned);
    }

    for (final token in rest) {
      if (data.fullName.isEmpty && _looksLikeName(token)) {
        data.fullName = _nameCase(token);
      } else if (data.fullName.isNotEmpty &&
          data.headline.isEmpty &&
          token.length <= 70 &&
          !RegExp(r'\d{3,}').hasMatch(token)) {
        data.headline = token;
      }
    }
  }

  static bool _looksLikeName(String s) {
    final words = s.split(' ');
    return words.length >= 2 &&
        words.length <= 5 &&
        s.length <= 50 &&
        RegExp(r"^[A-Za-zÀ-ÿ.'\- ]+$").hasMatch(s);
  }

  static String _nameCase(String s) => s == s.toUpperCase()
      ? s
            .toLowerCase()
            .split(' ')
            .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
            .join(' ')
      : s;

  // ------------------------------------------------------------- sections

  static String _paragraph(List<String> lines) {
    final parts = <String>[];
    final buffer = <String>[];
    void flush() {
      if (buffer.isNotEmpty) parts.add(_clean(buffer.join(' ')));
      buffer.clear();
    }

    for (final line in lines) {
      if (line.isEmpty) {
        flush();
      } else if (_isBullet(line)) {
        flush();
        parts.add('• ${_stripBullet(line)}');
      } else {
        buffer.add(line);
      }
    }
    flush();
    return parts.join('\n').trim();
  }

  static List<String> _items(List<String>? lines, {bool commas = true}) {
    if (lines == null) return [];
    final seen = <String>{};
    final items = <String>[];
    for (var line in lines) {
      if (line.isEmpty) continue;
      line = _stripBullet(line);
      // "Frontend: React, Vue" -> "React, Vue"
      final colon = line.indexOf(':');
      if (commas && colon > 0 && colon < 30) line = line.substring(colon + 1);
      final pieces = line.split(
        commas ? RegExp(r'\s*[,;|•·●]\s*') : RegExp(r'\s*[|•·●]\s*'),
      );
      for (final piece in pieces) {
        final item = _trimSeparators(piece);
        if (item.isEmpty || item.length > 80) continue;
        if (seen.add(item.toLowerCase())) items.add(item);
      }
    }
    return items;
  }

  // --------------------------------------------------------------- entries

  static const _month =
      r'(?:jan|feb|mar|apr|may|jun|jul|aug|sep|sept|oct|nov|dec)[a-z]*\.?';
  static const _datePart = '(?:$_month\\s*\\d{4}|\\d{1,2}/\\d{4}|\\d{4})';
  static final _dateRange = RegExp(
    '($_datePart)\\s*(?:-|–|—|to|until)\\s*($_datePart|present|current|now|today|ongoing)',
    caseSensitive: false,
  );
  static final _singleDate = RegExp(
    '(?:$_month\\s*)?\\b(?:19|20)\\d{2}\\b',
    caseSensitive: false,
  );
  static final _schoolWord = RegExp(
    r'universit|college|school|institut|academy|polytechnic',
    caseSensitive: false,
  );

  static List<_Block> _blocks(List<String>? lines) {
    if (lines == null) return [];
    final blocks = <_Block>[];
    _Block? block;
    var gap = false;

    for (final line in lines) {
      if (line.isEmpty) {
        gap = true;
        continue;
      }
      if (_isBullet(line)) {
        if (block == null) blocks.add(block = _Block());
        block.body.add('• ${_stripBullet(line)}');
      } else if (block != null &&
          (line.length > 90 ||
              (block.hasDate && _isSentence(line)) ||
              (block.body.isNotEmpty && _startsLowercase(line)))) {
        // Long or sentence-like lines under an entry are its description;
        // a line continuing an unfinished one (PDF line wrap) is joined.
        if (block.body.isNotEmpty && !_endsSentence(block.body.last)) {
          block.body.last = '${block.body.last} $line';
        } else {
          block.body.add(line);
        }
      } else {
        final hasDate = _dateRange.hasMatch(line);
        final startNew =
            block == null ||
            block.body.isNotEmpty ||
            (gap && block.header.isNotEmpty) ||
            (hasDate && block.hasDate) ||
            block.header.length >= 3;
        if (startNew) blocks.add(block = _Block());
        block.header.add(line);
        if (hasDate) block.hasDate = true;
      }
      gap = false;
    }
    return blocks
        .where((b) => b.header.isNotEmpty || b.body.isNotEmpty)
        .toList();
  }

  static bool _startsLowercase(String line) =>
      RegExp(r'^[a-z(]').hasMatch(line);

  static bool _endsSentence(String line) => RegExp(r'[.!?;:]$').hasMatch(line);

  static bool _isSentence(String line) =>
      line.endsWith('.') || line.split(' ').length > 8;

  static _Entry _entry(_Block block) {
    var start = '', end = '';
    final headers = <String>[];
    for (final line in block.header) {
      var text = line;
      if (start.isEmpty && end.isEmpty) {
        final range = _dateRange.firstMatch(text);
        if (range != null) {
          start = _clean(range.group(1)!);
          end = _clean(range.group(2)!);
          if (RegExp(
                r'^(current|now|today|ongoing)$',
                caseSensitive: false,
              ).hasMatch(end) ||
              end.toLowerCase() == 'present') {
            end = 'Present';
          }
          text = text.replaceRange(range.start, range.end, ' ');
        }
      }
      text = _trimSeparators(text);
      if (text.isNotEmpty) headers.add(text);
    }
    if (start.isEmpty && end.isEmpty) {
      // Only one date, e.g. a graduation year.
      for (var i = 0; i < headers.length; i++) {
        final single = _singleDate.firstMatch(headers[i]);
        if (single != null) {
          end = _clean(single.group(0)!);
          headers[i] = _trimSeparators(
            headers[i].replaceRange(single.start, single.end, ' '),
          );
          break;
        }
      }
      headers.removeWhere((h) => h.isEmpty);
    }

    final description = [
      ...headers.skip(2).where((h) => h.length > 40),
      ...block.body,
    ].join('\n');

    return _Entry(
      title: headers.isNotEmpty ? headers[0] : '',
      org: headers.length > 1 ? headers[1] : '',
      start: start,
      end: end,
      description: description.trim(),
    );
  }

  /// "Engineer at Acme" / "Engineer | Acme" / "Engineer — Acme".
  static (String, String) _splitTitle(String title, String org) {
    if (org.isNotEmpty) return (title, org);
    final match = RegExp(
      r'^(.+?)\s+(?:at|@|\||—|–|-)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(title);
    if (match != null) return (match.group(1)!.trim(), match.group(2)!.trim());
    return (title, org);
  }
}

class _Block {
  final header = <String>[];
  final body = <String>[];
  bool hasDate = false;
}

class _Entry {
  const _Entry({
    required this.title,
    required this.org,
    required this.start,
    required this.end,
    required this.description,
  });
  final String title, org, start, end, description;
}
