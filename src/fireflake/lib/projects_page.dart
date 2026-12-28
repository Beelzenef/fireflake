import 'package:fireflake/author_info_page.dart';
import 'package:fireflake/models/project.dart';
import 'package:fireflake/projectwrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_theme.dart';
import 'state/app_cubit.dart';
import 'utils/responsive_helper.dart';
import 'utils/project_save.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  String? _selectedProjectId;
  String? _focusedProjectId;
  bool _loading = true;
  bool _opening = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _refreshProjects();
  }

  Future<void> _refreshProjects() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final cubit = context.read<AppCubit>();
      await cubit.loadProjectsFromDisk();
      if (mounted &&
          !cubit.state.projects
              .any((project) => project.id == _selectedProjectId)) {
        setState(() => _selectedProjectId = null);
      }
    } catch (error, stackTrace) {
      debugPrint('Error loading projects: $error\n$stackTrace');
      if (mounted) setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: ResponsiveHelper.getContentPadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                padding: EdgeInsets.all(
                    ResponsiveHelper.isMobile(context) ? 16 : 20),
                width: ResponsiveHelper.isMobile(context) ? 200 : 220,
                height: ResponsiveHelper.isMobile(context) ? 320 : 360,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppTheme.border),
                ),
                child: BlocBuilder<AppCubit, AppState>(
                  builder: (context, state) {
                    final projects = state.projects;
                    return Column(
                      children: [
                        if (state.projectLoadIssues.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '${state.projectLoadIssues.length} project file(s) could not be loaded. '
                              'The original files were left untouched.\n'
                              '${state.projectLoadIssues.first.filename}: '
                              '${state.projectLoadIssues.first.message}',
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xff7a3800),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        Expanded(
                          child: _loading
                              ? const Center(child: CircularProgressIndicator())
                              : _loadError != null
                                  ? Center(
                                      child: Text(
                                        'Could not load projects: $_loadError\nUse Refresh to retry.',
                                        style: const TextStyle(
                                            color: Color(0xffa00000)),
                                      ),
                                    )
                                  : projects.isEmpty
                                      ? const Center(
                                          child: Text(
                                            'No projects yet.\nTap "New" to create one.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                                color: Colors.black87),
                                          ),
                                        )
                                      : buildProjectList(projects),
                        ),
                      ],
                    );
                  },
                )),
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton(
                        style: mainButtonStyle(),
                        onPressed: _loading ? null : _refreshProjects,
                        child: const Text('Refresh')),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton(
                        style: mainButtonStyle(),
                        onPressed: () {
                          _createNewProject(context);
                        },
                        child: const Text('New')),
                  ),
                  BlocBuilder<AppCubit, AppState>(
                    builder: (context, state) {
                      final hasSelection = state.projects
                          .any((project) => project.id == _selectedProjectId);
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextButton(
                          style: mainButtonStyle(),
                          onPressed: hasSelection &&
                                  !_loading &&
                                  !_opening &&
                                  _loadError == null
                              ? () =>
                                  _openSelectedProject(context, state.projects)
                              : null,
                          child: Text(_opening ? 'Opening...' : 'Open'),
                        ),
                      );
                    },
                  ),
                  BlocBuilder<AppCubit, AppState>(
                    builder: (context, state) {
                      final hasSelection = state.projects
                          .any((project) => project.id == _selectedProjectId);
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextButton(
                          style: mainButtonStyle(),
                          onPressed: hasSelection &&
                                  !_loading &&
                                  !_opening &&
                                  _loadError == null
                              ? () => _deleteSelectedProject(
                                  context, state.projects)
                              : null,
                          child: const Text('Delete'),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton(
                      style: mainButtonStyle(),
                      onPressed: () async {
                        await saveProjectWithFeedback(
                          context,
                          successMessage: 'Project saved to disk',
                        );
                      },
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextButton(
                  style: mainButtonStyle(),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AuthorInfoPage(),
                      ),
                    );
                  },
                  child: const Text('Author info')),
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle mainButtonStyle() {
    return TextButton.styleFrom(
      minimumSize: const Size(100, 50),
      backgroundColor: AppTheme.surface,
      foregroundColor: Colors.black,
      disabledForegroundColor: Colors.black54,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppTheme.border),
      ),
    ).copyWith(
      side: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.focused)
              ? const BorderSide(color: AppTheme.selection, width: 2)
              : const BorderSide(color: AppTheme.border)),
    );
  }

  ListView buildProjectList(List<Project> projects) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        final isSelected = _selectedProjectId == project.id;
        final isFocused = _focusedProjectId == project.id;
        return MergeSemantics(
          child: Semantics(
            selected: isSelected,
            button: true,
            child: InkWell(
              onFocusChange: (focused) {
                if (!mounted) return;
                setState(() {
                  if (focused) {
                    _focusedProjectId = project.id;
                  } else if (_focusedProjectId == project.id) {
                    _focusedProjectId = null;
                  }
                });
              },
              onTap: () {
                setState(() {
                  _selectedProjectId = project.id;
                });
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.selection : Colors.transparent,
                  border: Border.all(
                    color: isFocused
                        ? (isSelected ? Colors.white : AppTheme.selection)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Text(
                  project.title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSelectedProject(
      BuildContext context, List<Project> projects) async {
    final project =
        projects.where((item) => item.id == _selectedProjectId).firstOrNull;
    if (project == null) return;
    final cubit = context.read<AppCubit>();
    final navigator = Navigator.of(context);

    setState(() => _opening = true);
    try {
      await cubit.loadAndSelectProject(project.id);
    } catch (error, stackTrace) {
      debugPrint('Error opening project: $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open project: $error')),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _opening = false);
    }
    if (!mounted) return;
    navigator.push(
      MaterialPageRoute(
        builder: (context) => ProjectWrapper(),
      ),
    );
  }

  Future<void> _deleteSelectedProject(
      BuildContext context, List<Project> projects) async {
    final project =
        projects.where((item) => item.id == _selectedProjectId).firstOrNull;
    if (project == null) return;
    final projectTitle = project.title;
    final cubit = context.read<AppCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete project'),
          content: Text(
              'Are you sure you want to delete "$projectTitle"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (result != true) return;
    if (!mounted) return;

    try {
      await cubit.deleteProject(project.id);
    } catch (error, stackTrace) {
      debugPrint('Error deleting project: $error\n$stackTrace');
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Could not delete project: $error')),
        );
      }
      return;
    }
    if (!mounted) return;

    setState(() {
      if (_selectedProjectId == project.id) _selectedProjectId = null;
    });
    messenger.showSnackBar(
      SnackBar(content: Text('Project "$projectTitle" deleted')),
    );
  }

  Future<void> _createNewProject(BuildContext context) async {
    final titleController = TextEditingController(text: 'New project');
    final wordsController = TextEditingController(text: '50000');
    final cubit = context.read<AppCubit>();
    final navigator = Navigator.of(context);
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create project'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                      cubit.projectTitleValidationError(value ?? ''),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: wordsController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Expected word count'),
                  validator: (value) {
                    final count = int.tryParse(value?.trim() ?? '');
                    if (count == null || count <= 0) {
                      return 'Enter a positive whole number.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(context).pop(true);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (result != true) return;
    if (!context.mounted) return;
    final title = titleController.text.trim();
    final expected = int.parse(wordsController.text.trim());
    try {
      cubit.saveProject(title: title, expectedWordCount: expected);
    } on StateError catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
      return;
    }
    final created = cubit.state.selectedProject!;
    cubit.selectProject(created);
    final saved = await saveProjectWithFeedback(
      context,
      successMessage: 'Project created',
    );

    if (!saved || !mounted) return;
    navigator.push(
      MaterialPageRoute(
        builder: (context) => ProjectWrapper(),
      ),
    );
  }
}
