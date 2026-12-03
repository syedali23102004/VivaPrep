import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/data/question_bank.dart';
import 'package:flutter_application_1/screens/student/practice_tab.dart';
import 'package:flutter_application_1/theme/app_theme.dart';
import 'package:flutter_application_1/widgets/learning_widgets.dart';

void main() {
  testWidgets('practice hero grows to fit wrapped text and action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 372,
              child: GradientHeroCard(
                eyebrow: 'Today’s practice',
                title: 'Build confidence, one answer at a time',
                subtitle: '10 min · Quick practice session',
                action: const SizedBox(
                  width: 158,
                  height: 56,
                  child: ColoredBox(color: Colors.black),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ColoredBox), findsOneWidget);
  });

  testWidgets('content frame gives indexed scroll pages a finite body height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SizedBox.expand(
                child: IndexedStack(
                  index: 0,
                  children: [
                    ListView(children: const [Text('Home content is visible')]),
                    ListView(
                      children: const [Text('Practice content is visible')],
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: FloatingBottomNav(
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stackSize = tester.getSize(find.byType(IndexedStack));
    expect(stackSize.height, greaterThan(500));
    expect(find.text('Home content is visible'), findsOneWidget);
    final navRect = tester.getRect(find.byType(FloatingBottomNav));
    expect(navRect.bottom, greaterThan(850));
  });

  testWidgets('practice page lists question-backed subjects and difficulty', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: PracticeTab()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('OOP'), findsOneWidget);
    expect(find.textContaining('Easy'), findsWidgets);
    expect(
      questionsFor('oop').map((question) => question.difficulty.toLowerCase()),
      containsAll(<String>['easy', 'medium', 'hard']),
    );
  });
}
