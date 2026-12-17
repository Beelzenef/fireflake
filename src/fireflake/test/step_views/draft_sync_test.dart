import 'package:fireflake/models/project.dart';
import 'package:fireflake/state/app_cubit.dart';
import 'package:fireflake/step_views/step8.dart';
import 'package:fireflake/step_views/step9.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Step 8 keeps typed scene names in the project draft',
      (tester) async {
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = AppCubit()
      ..loadInitial([project])
      ..selectProject(project);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: StepEightPage()),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, 'Opening scene');

    expect(cubit.state.selectedProject!.pendingScenes, ['Opening scene']);
    expect(cubit.state.scenes.single.id, 'Opening scene');
    expect(cubit.state.dirtySections, contains('step8'));
  });

  testWidgets('cancelling a new Step 9 scene discards its live draft',
      (tester) async {
    final project = Project(title: 'Novel', expectedWordCount: 50000);
    final cubit = AppCubit()
      ..loadInitial([project])
      ..selectProject(project);
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: const MaterialApp(home: StepNinePage()),
      ),
    );
    await tester.tap(find.text('Add New Scene'));
    await tester.pumpAndSettle();

    final summaryField = find.byType(TextFormField).last;
    await tester.enterText(summaryField, 'An unsaved narrative draft.');

    expect(cubit.state.scenes.single.summary, 'An unsaved narrative draft.');
    expect(cubit.state.dirtySections, contains('step9'));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(cubit.state.scenes, isEmpty);
    expect(cubit.state.dirtySections, isEmpty);
  });
}
