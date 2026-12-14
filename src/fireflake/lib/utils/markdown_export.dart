import '../models/author_settings.dart';
import '../models/character.dart';
import '../models/project.dart';
import '../models/scene.dart';

String formatProjectAsMarkdown(Project project, AuthorSettings author) {
  if (project.title.trim().isEmpty) {
    throw const FormatException('Project title is required for export.');
  }
  if (project.expectedWordCount <= 0) {
    throw const FormatException(
        'Expected word count must be greater than zero.');
  }

  final lines = <String>[
    '# ${_escapeMarkdown(project.title)}',
    '',
    '**Target word count:** ${project.expectedWordCount}',
  ];
  _addField(lines, 'Subtitle', project.subtitle);

  final authorFields = _fields([
    ('Name', author.name),
    ('Bio', author.bio),
    ('Email', author.email),
  ]);
  _addSection(lines, 'Author', authorFields);

  _addSection(
      lines,
      'Step 1: One-sentence summary',
      _fields([
        ('Summary', project.summary),
      ]));

  _addSection(
      lines,
      'Step 2: Expanded summary',
      _fields([
        ('Overall summary', project.summary),
        ('Act I', project.act1),
        ('Act II', project.act2),
        ('Act III', project.act3),
        ('Finale', project.finale),
      ]));

  _addSection(
      lines,
      'Step 3: Protagonist',
      _fields([
        ('Backstory', _formatList(project.protagonist.storyElements)),
        ('Motivations', project.protagonist.motivations),
        ('Goal', project.protagonist.goal),
        ('Conflict', project.protagonist.conflict),
        ('Epiphany', project.protagonist.epiphany),
        (
          'Final backstory',
          _formatList(project.protagonist.finalStoryElements)
        ),
      ]));

  _addSection(
      lines,
      'Step 4: Expanded paragraphs',
      _fields([
        ('Act I', project.expandedAct1),
        ('Act II', project.expandedAct2),
        ('Act III', project.expandedAct3),
        ('Finale', project.expandedFinale),
      ]));

  _addSection(
      lines, 'Step 5: Main characters', _formatCharacters(project.characters));

  _addSection(
      lines,
      'Step 6: Extended argument',
      _fields([
        ('Argument', project.extendedArgument),
      ]));

  final protagonistFields = _protagonistFields(project);
  final characterFields = _formatCharacters(project.characters);
  _addSection(lines, 'Step 7: Character tables', [
    ...protagonistFields,
    if (protagonistFields.isNotEmpty && characterFields.isNotEmpty) '',
    ...characterFields,
  ]);

  final scenes = project.scenes.isNotEmpty
      ? project.scenes
      : project.pendingScenes
          .map((name) => Scene(id: name, chapter: '', summary: ''))
          .toList();
  _addSection(lines, 'Steps 8-9: Scenes', _formatScenes(scenes));

  return '${lines.join('\n').trimRight()}\n';
}

List<String> _protagonistFields(Project project) => _fields([
      ('Backstory', _formatList(project.protagonist.storyElements)),
      ('Motivations', project.protagonist.motivations),
      ('Goal', project.protagonist.goal),
      ('Conflict', project.protagonist.conflict),
      ('Epiphany', project.protagonist.epiphany),
      ('Final backstory', _formatList(project.protagonist.finalStoryElements)),
    ]);

List<String> _fields(List<(String, String)> fields) {
  final lines = <String>[];
  for (final (label, value) in fields) {
    _addField(lines, label, value);
  }
  return lines;
}

void _addField(List<String> lines, String label, String value) {
  final escaped = _escapeMarkdown(value);
  if (escaped.isEmpty) return;
  if (lines.isNotEmpty) lines.add('');
  lines
    ..add('### $label')
    ..add(escaped);
}

void _addSection(List<String> lines, String title, List<String> content) {
  if (content.isEmpty) return;
  lines
    ..add('')
    ..add('## $title')
    ..add('')
    ..addAll(content);
}

String _formatList(List<String> values) => values
    .map((value) => value.trim())
    .where((value) => value.isNotEmpty)
    .join('\n\n');

List<String> _formatCharacters(List<Character> characters) {
  final lines = <String>[];
  for (var index = 0; index < characters.length; index++) {
    final character = characters[index];
    final name = _escapeMarkdown(character.name);
    final description = _escapeMarkdown(character.storygoal);
    if (name.isEmpty && description.isEmpty) continue;
    if (lines.isNotEmpty) lines.add('');
    lines.add('### ${name.isEmpty ? 'Character ${index + 1}' : name}');
    if (description.isNotEmpty) {
      lines
        ..add('')
        ..add(description);
    }
  }
  return lines;
}

List<String> _formatScenes(List<Scene> scenes) {
  final lines = <String>[];
  for (var index = 0; index < scenes.length; index++) {
    final scene = scenes[index];
    final name = _escapeMarkdown(scene.id);
    final chapter = _escapeMarkdown(scene.chapter);
    final summary = _escapeMarkdown(scene.summary);
    if (name.isEmpty && chapter.isEmpty && summary.isEmpty) continue;
    if (lines.isNotEmpty) lines.add('');
    lines.add('### ${name.isEmpty ? 'Scene ${index + 1}' : name}');
    if (chapter.isNotEmpty) {
      lines
        ..add('')
        ..add('**Chapter:** $chapter');
    }
    if (summary.isNotEmpty) {
      lines
        ..add('')
        ..add(summary);
    }
  }
  return lines;
}

String _escapeMarkdown(String value) {
  final normalized =
      value.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
  if (normalized.isEmpty) return '';

  return normalized.split('\n').map((line) {
    var escaped = line.replaceAllMapped(
      RegExp(r'([\\`*_{}\[\]()#|>~])'),
      (match) => '\\${match[0]}',
    );
    escaped = escaped.replaceFirstMapped(
      RegExp(r'^(\s*)([-+])(?=\s)'),
      (match) => '${match[1]}\\${match[2]}',
    );
    escaped = escaped.replaceFirstMapped(
      RegExp(r'^(\s*)(\d+)([.)])(?=\s)'),
      (match) => '${match[1]}${match[2]}\\${match[3]}',
    );
    return escaped;
  }).join('\n');
}
