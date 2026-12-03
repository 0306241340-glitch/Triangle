import 'package:do_vui_ai_thuong/models/topic_model.dart';
import 'package:do_vui_ai_thuong/models/question_model.dart';
import 'package:do_vui_ai_thuong/models/quiz_set_model.dart';
import 'package:do_vui_ai_thuong/screens/admin/admin_edit_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('topic attachment dialog shows existing quiz sets', (
    tester,
  ) async {
    String? attachedSetId;
    const quizSet = QuizSet(
      id: 'set_geo',
      topicId: 'topic_other',
      title: 'Bộ đề địa lý',
      level: 'easy',
      questionCount: 10,
      durationSec: 300,
      attemptCount: 0,
      avgScore: 0,
      description: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                attachedSetId = await showAttachQuizSetDialog(
                  context,
                  topicName: 'Địa lý',
                  quizSets: const [quizSet],
                );
              },
              child: const Text('Open attach dialog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open attach dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Gắn bộ đề'), findsOneWidget);
    expect(find.text('Bộ đề địa lý'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Gắn'));
    await tester.pumpAndSettle();

    expect(attachedSetId, 'set_geo');
  });

  testWidgets('question editor normalizes empty topic filter', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const topic = Topic(
      id: 'topic_geo',
      name: 'Địa lý',
      description: '',
      icon: '🌍',
      questionCount: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showQuestionEditor(
                context,
                topics: const [topic],
                initialTopicId: '',
              ),
              child: const Text('Open question editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open question editor'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('topic form includes generated ID and read-only question count', (
    tester,
  ) async {
    Map<String, dynamic>? savedTopic;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                savedTopic = await showTopicEditor(context);
              },
              child: const Text('Open topic editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open topic editor'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Tên chủ đề'), 'Chủ đề địa lý');
    await tester.pump();

    expect(
      tester.widget<TextField>(_field('ID')).controller!.text,
      'topic_chu_de_dia_ly',
    );
    expect(tester.widget<TextField>(_field('Số câu hỏi')).readOnly, isTrue);
    await tester.enterText(_field('ID'), 'topic_geo');
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();

    expect(savedTopic?['id'], 'topic_geo');
    expect(savedTopic?['name'], 'Chủ đề địa lý');
  });

  testWidgets('quiz set form includes database fields and computed stats', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const topic = Topic(
      id: 'topic_geo',
      name: 'Đố dân gian & Câu đố mẹo — Bộ 1',
      description: '',
      icon: '🌍',
      questionCount: 8,
    );
    Map<String, dynamic>? savedSet;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                savedSet = await showQuizSetEditor(
                  context,
                  topics: const [topic],
                  loadQuestions: (_) async => [],
                );
              },
              child: const Text('Open set editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open set editor'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(_field('Tên bộ đề'), 'Đề địa lý');
    await tester.pump();

    expect(
      tester.widget<TextField>(_field('ID')).controller!.text,
      'set_de_dia_ly',
    );
    expect(tester.widget<TextField>(_field('Số lượt thi')).readOnly, isTrue);
    expect(
      tester.widget<TextField>(_field('Điểm trung bình')).readOnly,
      isTrue,
    );

    await tester.enterText(_field('ID'), 'set_geo_quiz');
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();

    expect(savedSet?['id'], 'set_geo_quiz');
    expect(savedSet?['topicId'], 'topic_geo');
    expect(savedSet?['title'], 'Đề địa lý');
    expect(savedSet?['questionCount'], 10);
  });

  testWidgets('quiz set form preselects topic opened from topic card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const geo = Topic(
      id: 'topic_geo',
      name: 'Địa lý',
      description: '',
      icon: '🌍',
      questionCount: 8,
    );
    const history = Topic(
      id: 'topic_history',
      name: 'Lịch sử',
      description: '',
      icon: '📜',
      questionCount: 8,
    );
    Map<String, dynamic>? savedSet;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                savedSet = await showQuizSetEditor(
                  context,
                  topics: const [geo, history],
                  loadQuestions: (_) async => [],
                  initialTopicId: 'topic_history',
                );
              },
              child: const Text('Open set editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open set editor'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Tên bộ đề'), 'Đề lịch sử');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();

    expect(savedSet?['topicId'], 'topic_history');
  });

  testWidgets('manual quiz set can create and select a new question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const topic = Topic(
      id: 'topic_geo',
      name: 'Địa lý',
      description: '',
      icon: '🌍',
      questionCount: 0,
    );
    Map<String, dynamic>? savedQuestion;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showQuizSetEditor(
                context,
                topics: const [topic],
                loadQuestions: (_) async => [],
                saveQuestion: (body) async {
                  savedQuestion = body;
                  return const Question(
                    id: 'question_new',
                    slotId: '',
                    topicId: 'topic_geo',
                    content: 'Thủ đô Việt Nam là gì?',
                    options: ['Hà Nội', 'Huế', 'Đà Nẵng', 'Cần Thơ'],
                    correctIndex: 0,
                    level: 'easy',
                    explanation: '',
                  );
                },
              ),
              child: const Text('Open set editor'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open set editor'));
    await tester.pumpAndSettle();

    final modeDropdown = find.byWidgetPredicate(
      (widget) =>
          widget is DropdownButtonFormField<String> &&
          widget.decoration.labelText == 'Cách chọn câu',
    );
    await tester.ensureVisible(modeDropdown);
    await tester.tap(modeDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn câu hỏi thủ công').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Thêm câu hỏi mới'));
    await tester.tap(find.text('Thêm câu hỏi mới'));
    await tester.pumpAndSettle();

    await tester.enterText(
      _field('Nội dung câu hỏi'),
      'Thủ đô Việt Nam là gì?',
    );
    await tester.enterText(_field('Phương án 1'), 'Hà Nội');
    await tester.enterText(_field('Phương án 2'), 'Huế');
    await tester.enterText(_field('Phương án 3'), 'Đà Nẵng');
    await tester.enterText(_field('Phương án 4'), 'Cần Thơ');
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu').last);
    await tester.pumpAndSettle();

    expect(savedQuestion?['topicId'], 'topic_geo');
    expect(savedQuestion?['content'], 'Thủ đô Việt Nam là gì?');
    expect(savedQuestion?['options'], ['Hà Nội', 'Huế', 'Đà Nẵng', 'Cần Thơ']);
    expect(find.text('1 câu đã chọn'), findsOneWidget);
  });
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);
