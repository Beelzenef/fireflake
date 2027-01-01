import 'dart:ui' show SemanticsAction, Tristate;

import 'package:fireflake/app_theme.dart';
import 'package:fireflake/models/project.dart';
import 'package:fireflake/projectwrapper.dart';
import 'package:fireflake/state/app_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sidebar switches steps without losing a draft', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = AppCubit()..selectProject(project);
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(theme: AppTheme.classic, home: const ProjectWrapper()),
    ));

    expect(find.text('9. Scene details'), findsOneWidget);
    await tester.tap(find.text('1. One-sentence summary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'A draft');
    await tester.tap(find.text('2. Expanded summary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1. One-sentence summary'));
    await tester.pumpAndSettle();

    expect(find.text('A draft'), findsOneWidget);
    expect(cubit.state.dirtySections, contains('step1'));
  });

  testWidgets('compact menu exposes steps and supports keyboard activation',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = AppCubit()..selectProject(project);
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(theme: AppTheme.classic, home: const ProjectWrapper()),
    ));
    await tester.tap(find.byTooltip('Open steps menu'));
    await tester.pumpAndSettle();

    final firstStep = find.text('1. One-sentence summary');
    Focus.of(tester.element(firstStep)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Step 1: One-sentence summary'), findsOneWidget);
    expect(find.byTooltip('Open steps menu'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'Open steps menu');
  });

  testWidgets('scene editor draft survives switching steps', (tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final project = Project(
      title: 'Novel',
      expectedWordCount: 50000,
      pendingScenes: ['Opening'],
    );
    final cubit = AppCubit()..selectProject(project);
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(theme: AppTheme.classic, home: const ProjectWrapper()),
    ));

    await tester.tap(find.text('9. Scene details'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Edit scene'));
    await tester.tap(find.byTooltip('Edit scene'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'A scene draft');
    await tester.tap(find.text('8. Scene list'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9. Scene details'));
    await tester.pumpAndSettle();

    expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).last)
            .controller!
            .text,
        'A scene draft');
    expect(cubit.state.dirtySections, contains('step9'));
    expect(cubit.state.scenes.single.summary, 'A scene draft');
  });

  testWidgets('sidebar supports larger text and high DPI in a short window',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = AppCubit()
      ..selectProject(Project(title: 'Novel', expectedWordCount: 50000));
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(
        theme: AppTheme.classic,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: const ProjectWrapper(),
      ),
    ));

    await tester.scrollUntilVisible(
      find.text('9. Scene details'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('9. Scene details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9. Scene details'));
    await tester.pumpAndSettle();
    expect(find.text('Scene List'), findsOneWidget);
  });

  testWidgets('sidebar supports semantic activation and visible keyboard focus',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = AppCubit()
      ..selectProject(Project(title: 'Novel', expectedWordCount: 50000));
    addTearDown(cubit.close);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(theme: AppTheme.classic, home: const ProjectWrapper()),
    ));

    final step = find.text('1. One-sentence summary');
    final node = tester.getSemantics(step);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(find.text('Step 1: One-sentence summary'), findsOneWidget);
    expect(tester.getSemantics(step).label, 'Step 1: One-sentence summary');
    expect(
      tester.getSemantics(step).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.getSemantics(step).flagsCollection.isButton, isTrue);
    expect(
        tester
            .getSemantics(find.text('Snowflake steps'))
            .flagsCollection
            .isHeader,
        isTrue);
    expect(find.bySemanticsLabel('Project status: Saved'), findsOneWidget);

    Focus.of(tester.element(step)).requestFocus();
    await tester.pump();
    expect(Focus.of(tester.element(step)).hasPrimaryFocus, isTrue);
    final button = tester.widget<TextButton>(
      find.ancestor(of: step, matching: find.byType(TextButton)).first,
    );
    expect(
      button.style!.side!.resolve({WidgetState.focused})!.width,
      greaterThan(0),
    );
    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.byTooltip('Export Markdown'), findsOneWidget);
    expect(Focus.of(tester.element(step)).hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(
        Focus.of(tester.element(find.text('2. Expanded summary')))
            .hasPrimaryFocus,
        isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Expand the summary'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.text('Step 1: One-sentence summary'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('all nine steps open with the classic theme', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = AppCubit()
      ..selectProject(Project(
        title: 'Novel',
        expectedWordCount: 50000,
        pendingScenes: ['Opening'],
      ));
    addTearDown(cubit.close);
    await tester.pumpWidget(BlocProvider<AppCubit>.value(
      value: cubit,
      child: MaterialApp(theme: AppTheme.classic, home: const ProjectWrapper()),
    ));

    for (final title in [
      '1. One-sentence summary',
      '2. Expanded summary',
      '3. Protagonist',
      '4. Expanded paragraphs',
      '5. Main characters',
      '6. Extended argument',
      '7. Character tables',
      '8. Scene list',
      '9. Scene details',
    ]) {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: title);
    }
    expect(find.text('Opening'), findsOneWidget);
  });
}
