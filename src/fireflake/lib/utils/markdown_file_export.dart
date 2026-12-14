import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

import '../models/author_settings.dart';
import '../models/project.dart';
import 'markdown_export.dart';

enum MarkdownExportResult { cancelled, exported }

typedef MarkdownSavePathPicker = Future<String?> Function(String suggestedName);

Future<MarkdownExportResult> exportProjectAsMarkdown(
  Project project,
  AuthorSettings author, {
  MarkdownSavePathPicker? pickSavePath,
}) async {
  final markdown = formatProjectAsMarkdown(project, author);
  final path =
      await (pickSavePath ?? _pickSavePath)(_suggestedFileName(project));
  if (path == null) return MarkdownExportResult.cancelled;

  final markdownPath = path.toLowerCase().endsWith('.md') ? path : '$path.md';
  final file = XFile.fromData(
    Uint8List.fromList(utf8.encode(markdown)),
    mimeType: 'text/markdown',
    name: markdownPath.split(RegExp(r'[/\\]')).last,
  );
  await file.saveTo(markdownPath);
  return MarkdownExportResult.exported;
}

Future<String?> _pickSavePath(String suggestedName) async {
  final location = await getSaveLocation(
    suggestedName: suggestedName,
    acceptedTypeGroups: const [
      XTypeGroup(label: 'Markdown', extensions: ['md']),
    ],
  );
  return location?.path;
}

String _suggestedFileName(Project project) {
  final sanitized = project.title
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
      .trim()
      .replaceAll(RegExp(r'[. ]+$'), '');
  return '${sanitized.isEmpty ? 'project' : sanitized}.md';
}
