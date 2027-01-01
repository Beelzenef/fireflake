import 'package:chicago/chicago.dart' as chicago;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_theme.dart';
import 'info_views/projectinfo.dart';
import 'step_views/step1.dart';
import 'step_views/step2.dart';
import 'step_views/step3.dart';
import 'step_views/step4.dart';
import 'step_views/step5.dart';
import 'step_views/step6.dart';
import 'step_views/step7.dart';
import 'step_views/step8.dart';
import 'step_views/step9.dart';
import 'state/app_cubit.dart';
import 'state/author_cubit.dart';
import 'utils/markdown_file_export.dart';

class ProjectWrapper extends StatefulWidget {
  const ProjectWrapper({super.key});

  @override
  State<ProjectWrapper> createState() => _ProjectWrapperState();
}

class _ProjectWrapperState extends State<ProjectWrapper> {
  bool _allowPop = false;
  bool _confirmingLeave = false;
  int _selectedPage = 0;
  final Set<int> _visitedPages = {0};
  late final List<FocusNode> _stepFocusNodes;
  final FocusNode _stepsMenuFocusNode =
      FocusNode(debugLabel: 'Open steps menu');

  @override
  void initState() {
    super.initState();
    _stepFocusNodes = List.generate(
      _stepTitles.length,
      (index) => FocusNode(
        debugLabel: 'Snowflake step ${index + 1}',
        onKeyEvent: (_, event) => _handleStepKey(index, event),
      ),
    );
  }

  @override
  void dispose() {
    for (final node in _stepFocusNodes) {
      node.dispose();
    }
    _stepsMenuFocusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleStepKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown &&
        index < _stepFocusNodes.length - 1) {
      _stepFocusNodes[index + 1].requestFocus();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp && index > 0) {
      _stepFocusNodes[index - 1].requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  static const _pages = <Widget>[
    ProjectInfoPage(),
    StepOnePage(),
    StepTwoPage(),
    StepThreePage(),
    StepFourPage(),
    StepFivePage(),
    StepSixPage(),
    StepSevenPage(),
    StepEightPage(),
    StepNinePage(),
  ];

  static const _stepTitles = [
    'One-sentence summary',
    'Expanded summary',
    'Protagonist',
    'Expanded paragraphs',
    'Main characters',
    'Extended argument',
    'Character tables',
    'Scene list',
    'Scene details',
  ];

  void _selectPage(int index) {
    setState(() {
      _selectedPage = index;
      _visitedPages.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppState>(
      builder: (context, state) => PopScope(
        canPop: _allowPop || state.dirtySections.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && state.dirtySections.isNotEmpty) {
            _confirmLeaveProject(context);
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 700;
            return Scaffold(
              appBar: AppBar(
                leading: const BackButton(),
                title: Text(state.selectedProject?.title ?? 'Project'),
                actions: [
                  if (compact)
                    Builder(
                      builder: (context) => IconButton(
                        focusNode: _stepsMenuFocusNode,
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        tooltip: 'Open steps menu',
                        icon: const Icon(Icons.menu),
                      ),
                    ),
                  Center(
                    child: Tooltip(
                      message: 'Project information',
                      child: Semantics(
                        button: true,
                        label: 'Project information',
                        onTap: () => _selectPage(0),
                        child: ExcludeSemantics(
                          child: chicago.PushButton<Object>(
                            label: 'Info',
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            onPressed: () => _selectPage(0),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: state.selectedProject == null
                        ? null
                        : () => _exportProject(context),
                    tooltip: 'Export Markdown',
                    icon: const Icon(Icons.file_download_outlined),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(child: _saveStatus(state.saveStatus)),
                  ),
                ],
              ),
              drawer: compact
                  ? Drawer(child: SafeArea(child: _sidebar(closeDrawer: true)))
                  : null,
              body: Row(
                children: [
                  if (!compact) SizedBox(width: 248, child: _sidebar()),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (final index in _visitedPages)
                          Offstage(
                            key: ValueKey(index),
                            offstage: index != _selectedPage,
                            child: ExcludeFocus(
                              excluding: index != _selectedPage,
                              child: TickerMode(
                                enabled: index == _selectedPage,
                                child: _pages[index],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sidebar({bool closeDrawer = false}) {
    return chicago.BorderPane(
      backgroundColor: AppTheme.surface,
      borderColor: AppTheme.border,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Snowflake steps',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 8),
          FocusTraversalGroup(
            child: Column(
              children: [
                for (var index = 0; index < _stepTitles.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Semantics(
                      button: true,
                      selected: _selectedPage == index + 1,
                      label: 'Step ${index + 1}: ${_stepTitles[index]}',
                      onTap: () => _activateStep(index + 1, closeDrawer),
                      child: ExcludeSemantics(
                        child: TextButton(
                          focusNode: _stepFocusNodes[index],
                          style: TextButton.styleFrom(
                            foregroundColor: _selectedPage == index + 1
                                ? Colors.white
                                : Colors.black,
                            backgroundColor: _selectedPage == index + 1
                                ? AppTheme.selection
                                : AppTheme.surface,
                            shape: const RoundedRectangleBorder(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 12),
                          ).copyWith(
                            side: WidgetStateProperty.resolveWith(
                                (states) => states.contains(WidgetState.focused)
                                    ? BorderSide(
                                        color: _selectedPage == index + 1
                                            ? Colors.white
                                            : AppTheme.selection,
                                        width: 2,
                                      )
                                    : BorderSide.none),
                          ),
                          onPressed: () =>
                              _activateStep(index + 1, closeDrawer),
                          child: Row(
                            children: [
                              if (_selectedPage == index + 1)
                                const Icon(Icons.arrow_right, size: 18),
                              Expanded(
                                child: Text(
                                  '${index + 1}. ${_stepTitles[index]}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _activateStep(int index, bool closeDrawer) {
    _selectPage(index);
    if (closeDrawer) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _stepsMenuFocusNode.requestFocus();
      });
    }
  }

  Future<void> _exportProject(BuildContext context) async {
    final cubit = context.read<AppCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final author = context.read<AuthorCubit>().state;
    try {
      if (cubit.state.dirtySections.isNotEmpty) {
        await cubit.saveCurrentProjectToDisk(clearAllDirtySections: true);
        if (cubit.state.dirtySections.isNotEmpty) {
          throw StateError(
              'The project changed while saving. Export it again after saving.');
        }
      }

      final project = cubit.state.selectedProject;
      if (project == null) {
        throw StateError('Select a project before exporting.');
      }
      final result = await exportProjectAsMarkdown(
        project,
        author,
      );
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result == MarkdownExportResult.cancelled
                ? 'Markdown export cancelled.'
                : 'Markdown file exported.',
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Error exporting project: $error\n$stackTrace');
      if (context.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Could not export project: $error')),
        );
      }
    }
  }

  Widget _saveStatus(ProjectSaveStatus status) {
    final (label, icon, color) = switch (status) {
      ProjectSaveStatus.saved => (
          'Saved',
          Icons.cloud_done_outlined,
          const Color(0xff17602c)
        ),
      ProjectSaveStatus.unsaved => (
          'Unsaved changes',
          Icons.edit_outlined,
          const Color(0xff7a3800)
        ),
      ProjectSaveStatus.saving => ('Saving...', Icons.sync, AppTheme.selection),
      ProjectSaveStatus.error => (
          'Save failed',
          Icons.error_outline,
          const Color(0xffa00000)
        ),
    };
    return Semantics(
      label: 'Project status: $label',
      liveRegion: true,
      child: Tooltip(
        message: label,
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: color),
              if (MediaQuery.sizeOf(context).width >= 600) ...[
                const SizedBox(width: 6),
                Text(label, style: TextStyle(color: color, fontSize: 13)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmLeaveProject(BuildContext context) async {
    if (_confirmingLeave) return;
    _confirmingLeave = true;
    final navigator = Navigator.of(context);
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unsaved changes'),
        content: const Text(
          'Leave this project without saving? Your unsaved edits will be discarded.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard and leave'),
          ),
        ],
      ),
    );
    _confirmingLeave = false;
    if (shouldLeave != true || !mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) navigator.pop();
  }
}
