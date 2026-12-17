import 'dart:convert';
import 'dart:io';

import 'package:fireflake/models/author_settings.dart';
import 'package:fireflake/models/character.dart';
import 'package:fireflake/models/project.dart';
import 'package:fireflake/models/protagonist.dart';
import 'package:fireflake/models/scene.dart';
import 'package:fireflake/utils/markdown_export.dart';
import 'package:fireflake/utils/markdown_file_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatProjectAsMarkdown', () {
    test('outputs sections in Snowflake order and omits blank sections', () {
      final project = Project(
        title: 'The Novel',
        subtitle: 'A story tagline.',
        expectedWordCount: 80000,
        summary: 'A one-sentence summary.',
        act1: 'The opening act.',
        expandedAct1: 'An expanded opening.',
        extendedArgument: 'The full argument.',
        protagonist: const Protagonist(goal: 'Find the answer.'),
        characters: [
          Character(name: 'Mara', storygoal: 'Protect the village.'),
        ],
        scenes: [
          Scene(
            id: 'Opening',
            chapter: 'Chapter 1',
            summary: 'The story begins.',
          ),
          Scene(
            id: 'Ending',
            chapter: 'Chapter 8',
            summary: '',
          ),
        ],
      );

      const author = AuthorSettings(
        name: 'Ada Lovelace',
        bio: 'A writer.',
        email: 'ada@example.com',
      );
      final markdown = formatProjectAsMarkdown(project, author);

      final sectionPositions = [
        markdown.indexOf('## Author'),
        markdown.indexOf('## Step 1:'),
        markdown.indexOf('## Step 2:'),
        markdown.indexOf('## Step 3:'),
        markdown.indexOf('## Step 4:'),
        markdown.indexOf('## Step 5:'),
        markdown.indexOf('## Step 6:'),
        markdown.indexOf('## Step 7:'),
        markdown.indexOf('## Steps 8-9:'),
      ];
      expect(sectionPositions.every((position) => position >= 0), isTrue);
      expect(
          sectionPositions, orderedEquals(sectionPositions.toList()..sort()));
      expect(markdown, contains('A story tagline.'));
      expect(markdown, contains('Ada Lovelace'));
      expect(markdown, contains('ada@example.com'));
      expect(markdown, contains('**Chapter:** Chapter 8'));
      expect(markdown.indexOf('### Opening'),
          lessThan(markdown.indexOf('### Ending')));
      expect(markdown, contains('**Chapter:** Chapter 1'));
      expect(markdown, contains('The story begins.'));
    });

    test('preserves Unicode and paragraph breaks while escaping Markdown', () {
      final project = Project(
        title: 'Café [story]',
        expectedWordCount: 50000,
        summary:
            'Opening *emphasis*.\n\n# A heading\n- A list item\n1. A numbered item',
      );

      final markdown = formatProjectAsMarkdown(project, const AuthorSettings());

      expect(markdown, contains('# Café \\[story\\]'));
      expect(
          markdown,
          contains(
              'Opening \\*emphasis\\*.\n\n\\# A heading\n\\- A list item\n1\\. A numbered item'));
    });

    test('omits empty optional values and sections', () {
      final markdown = formatProjectAsMarkdown(
        Project(title: 'Plain title', expectedWordCount: 50000),
        const AuthorSettings(),
      );

      expect(
        markdown,
        '# Plain title\n\n**Target word count:** 50000\n',
      );
    });

    test('rejects projects without exportable required metadata', () {
      expect(
        () => formatProjectAsMarkdown(
          Project(title: ' ', expectedWordCount: 50000),
          const AuthorSettings(),
        ),
        throwsFormatException,
      );
      expect(
        () => formatProjectAsMarkdown(
          Project(title: 'Novel', expectedWordCount: 0),
          const AuthorSettings(),
        ),
        throwsFormatException,
      );
    });
  });

  group('exportProjectAsMarkdown', () {
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('fireflake-export-');
    });

    tearDown(() async {
      await directory.delete(recursive: true);
    });

    test('writes UTF-8 Markdown and appends the Markdown extension', () async {
      final project = Project(
        title: 'Café Novel',
        expectedWordCount: 50000,
        summary: 'A Unicode story.',
      );
      final path = '${directory.path}${Platform.pathSeparator}novel';
      final result = await exportProjectAsMarkdown(
        project,
        const AuthorSettings(),
        pickSavePath: (suggestedName) async {
          expect(suggestedName, 'Café Novel.md');
          return path;
        },
      );

      expect(result, MarkdownExportResult.exported);
      final contents = await File('$path.md').readAsBytes();
      expect(utf8.decode(contents), contains('Café Novel'));
    });

    test('reports cancellation and propagates write failures', () async {
      final project = Project(title: 'Novel', expectedWordCount: 50000);
      final cancelled = await exportProjectAsMarkdown(
        project,
        const AuthorSettings(),
        pickSavePath: (_) async => null,
      );
      expect(cancelled, MarkdownExportResult.cancelled);

      await expectLater(
        exportProjectAsMarkdown(
          project,
          const AuthorSettings(),
          pickSavePath: (_) async =>
              '${directory.path}${Platform.pathSeparator}missing'
              '${Platform.pathSeparator}novel.md',
        ),
        throwsA(isA<FileSystemException>()),
      );
    });
  });
}
