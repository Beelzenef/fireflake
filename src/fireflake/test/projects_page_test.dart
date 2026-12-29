import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:fireflake/app_theme.dart';
import 'package:fireflake/models/project.dart';
import 'package:fireflake/projects_page.dart';
import 'package:fireflake/state/app_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class TestProjectsCubit extends AppCubit {
  Completer<void>? loading;
  List<Project> nextProjects = [];
  Object? error;
  Object? openError;
  Object? deleteError;

  @override
  Future<void> loadProjectsFromDisk() async {
    await loading?.future;
    if (error != null) throw error!;
    loadInitial(nextProjects);
  }

  @override
  Future<void> loadAndSelectProject(String id) async {
    if (openError != null) throw openError!;
    await super.loadAndSelectProject(id);
  }

  @override
  Future<void> deleteProject(String id) async {
    if (deleteError != null) throw deleteError!;
    loadInitial(state.projects.where((project) => project.id != id).toList());
  }

  @override
  Future<void> saveCurrentProjectToDisk({
    String? dirtySection,
    bool clearAllDirtySections = false,
  }) async {}
}

void main() {
  testWidgets('shows loading and a retryable loading error', (tester) async {
    final cubit = TestProjectsCubit()..loading = Completer<void>();
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: const MaterialApp(home: Scaffold(body: ProjectsPage())),
    ));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    cubit.error = StateError('Disk unavailable');
    cubit.loading!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load projects'), findsOneWidget);

    cubit.error = null;
    cubit.loading = null;
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No projects yet'), findsOneWidget);
  });

  testWidgets('keeps selection by project ID when list order changes',
      (tester) async {
    final first = Project(title: 'First', expectedWordCount: 50000);
    final second = Project(title: 'Second', expectedWordCount: 50000);
    final cubit = TestProjectsCubit()..nextProjects = [first, second];
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: const MaterialApp(home: Scaffold(body: ProjectsPage())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('First'));
    cubit.nextProjects = [second, first];
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.textContaining('delete "First"'), findsOneWidget);
  });

  testWidgets('selects a project with the keyboard', (tester) async {
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = TestProjectsCubit()..nextProjects = [project];
    addTearDown(cubit.close);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(
        theme: AppTheme.classic,
        home: const Scaffold(body: ProjectsPage()),
      ),
    ));
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('Novel'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(tester.getSemantics(find.text('Novel')).flagsCollection.isSelected,
        Tristate.isTrue);
    final row = tester.widget<Container>(find
        .ancestor(of: find.text('Novel'), matching: find.byType(Container))
        .first);
    expect((row.decoration! as BoxDecoration).border!.top.color, Colors.white);
    expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Open'))
            .onPressed,
        isNotNull);
    semantics.dispose();
  });

  testWidgets('reports opening and deletion errors', (tester) async {
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = TestProjectsCubit()
      ..nextProjects = [project]
      ..openError = StateError('Open failed')
      ..deleteError = StateError('Delete failed');
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: const MaterialApp(home: Scaffold(body: ProjectsPage())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novel'));
    await tester.pump();
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Could not open project'), findsOneWidget);
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .clearSnackBars();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Could not delete project'), findsOneWidget);
    expect(find.text('Novel'), findsOneWidget);
  });

  testWidgets('project controls fit a small window', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = TestProjectsCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(
        theme: AppTheme.classic,
        home: const Scaffold(body: ProjectsPage()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Author info'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('creates a project and opens its information screen',
      (tester) async {
    final cubit = TestProjectsCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: const MaterialApp(home: Scaffold(body: ProjectsPage())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'A new novel');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(cubit.state.selectedProject?.title, 'A new novel');
    expect(find.text('Project Information'), findsOneWidget);
  });

  testWidgets('deletes the selected project after confirmation',
      (tester) async {
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = TestProjectsCubit()..nextProjects = [project];
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: const MaterialApp(home: Scaffold(body: ProjectsPage())),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novel'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(cubit.state.projects, isEmpty);
    expect(find.textContaining('No projects yet'), findsOneWidget);
  });
}
