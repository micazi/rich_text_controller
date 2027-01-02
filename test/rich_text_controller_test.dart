import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rich_text_controller/rich_text_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('RichTextController Tests', () {
    late BuildContext mockContext;

    setUp(() {
      mockContext = MaterialApp(home: Container()).createElement();
    });

    test('Basic text matching and styling', () {
      final matches = <String>[];
      final matchIndices = <Map<String, List<int>>>[];

      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            text: 'test',
            style: const TextStyle(color: Colors.red),
          ),
        ],
        onMatch: (m) => matches.addAll(m),
        onMatchIndex: (m) => matchIndices.addAll(m),
      );

      controller.text = 'This is a test message';

      final textSpan = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      expect(matches, contains('test'));
      expect(matchIndices.length, 1);
      expect(textSpan.children!.length, 3);
    });

    test('onMatch is optional (#53)', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem.text(
            'hello',
            style: const TextStyle(color: Colors.blue),
          ),
        ],
      );

      controller.text = 'hello world';
      final span = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      expect(span.children!.length, 2);
      final first = span.children!.first as TextSpan;
      expect(first.text, 'hello');
      expect(first.style?.color, Colors.blue);
    });

    test('Empty targetMatches or empty text does not throw (#52, #58)', () {
      final emptyTargets = RichTextController(targetMatches: []);
      emptyTargets.text = 'some text';

      final span1 = emptyTargets.buildTextSpan(
        context: mockContext,
        style: const TextStyle(color: Colors.black),
        withComposing: false,
      );
      expect(span1.text, 'some text');
      expect(span1.style?.color, Colors.black);

      final emptyText = RichTextController(
        targetMatches: [
          MatchTargetItem.text(
            'test',
            style: const TextStyle(color: Colors.red),
          ),
        ],
      );
      emptyText.text = '';
      final span2 = emptyText.buildTextSpan(
        context: mockContext,
        style: const TextStyle(color: Colors.black),
        withComposing: false,
      );
      expect(span2.text, '');
    });

    test('Multiple pattern matching', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            text: 'hello',
            style: const TextStyle(color: Colors.blue),
          ),
          MatchTargetItem(
            text: 'world',
            style: const TextStyle(color: Colors.red),
          ),
        ],
      );

      controller.text = 'hello world';

      final textSpan = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      expect(textSpan.children!.length, 3);
    });

    test('Regex pattern matching including symbols and alternations (#56)', () {
      final matches = <String>[];

      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            regex: RegExp(r'#[a-zA-Z0-9_]+'),
            style: const TextStyle(color: Colors.blue),
          ),
          MatchTargetItem(
            regex: RegExp(r'@[a-zA-Z0-9_]+'),
            style: const TextStyle(color: Colors.green),
          ),
          MatchTargetItem(
            regex: RegExp(r'foo|bar', caseSensitive: false),
            style: const TextStyle(color: Colors.orange),
          ),
        ],
        onMatch: (m) => matches.addAll(m),
      );

      controller.text = 'Check #flutter @micazi FOO and Bar';

      controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      expect(matches, containsAll(['#flutter', '@micazi', 'FOO', 'Bar']));
    });

    test('Japanese text matching (#55)', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem.text(
            'こんにちは',
            style: const TextStyle(color: Colors.purple),
          ),
        ],
      );

      controller.text = 'テストこんにちは世界';
      final span = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(color: Colors.black),
        withComposing: false,
      );

      final matched = span.children!
          .whereType<TextSpan>()
          .firstWhere((s) => s.text == 'こんにちは');
      expect(matched.style?.color, Colors.purple);
    });

    test('Unmatched IME composing text uses base style, not first target (#54)',
        () {
      const baseStyle = TextStyle(color: Colors.black);
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem.text(
            'special',
            style: const TextStyle(color: Colors.red),
          ),
        ],
      );

      controller.value = const TextEditingValue(
        text: 'あいう',
        composing: TextRange(start: 0, end: 3),
      );

      final textSpan = controller.buildTextSpan(
        context: mockContext,
        style: baseStyle,
        withComposing: true,
      );

      final composingSpan = textSpan.children!.whereType<TextSpan>().firstWhere(
            (span) => span.style?.decoration == TextDecoration.underline,
          );

      expect(composingSpan.text, 'あいう');
      expect(composingSpan.style?.color, Colors.black);
    });

    test('Tap callback functionality', () {
      String? tappedText;

      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            text: 'clickme',
            style: const TextStyle(color: Colors.blue),
            onTap: (text) => tappedText = text,
          ),
        ],
      );

      controller.text = 'Please clickme now';

      final textSpan = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      final clickableSpan = textSpan.children!
          .whereType<TextSpan>()
          .firstWhere((span) => span.recognizer != null);

      (clickableSpan.recognizer as TapGestureRecognizer).onTap!();

      expect(tappedText, equals('clickme'));
      controller.dispose();
    });

    test('Dynamic target matches update works with unmodifiable list', () {
      final initial = List<MatchTargetItem>.unmodifiable([
        MatchTargetItem(
          text: 'initial',
          style: const TextStyle(color: Colors.red),
        ),
      ]);
      final controller = RichTextController(targetMatches: initial);

      controller.updateTargetMatches([
        MatchTargetItem(
          text: 'updated',
          style: const TextStyle(color: Colors.blue),
        ),
      ]);

      controller.text = 'This is updated text';

      final textSpan = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      final matchedSpan = textSpan.children!
          .whereType<TextSpan>()
          .firstWhere((span) => span.style?.color == Colors.blue);

      expect(matchedSpan.text, equals('updated'));
    });

    test('RegExp properties update', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            regex: RegExp(r'test$'),
            style: const TextStyle(color: Colors.red),
          ),
        ],
        regExpMultiLine: false,
      );

      controller.text = 'test\ntest';
      final initialMatches = controller
          .buildTextSpan(
            context: mockContext,
            style: const TextStyle(),
            withComposing: false,
          )
          .children!
          .length;

      controller.updateRegExpProperties(multiLine: true);
      final updatedMatches = controller
          .buildTextSpan(
            context: mockContext,
            style: const TextStyle(),
            withComposing: false,
          )
          .children!
          .length;

      expect(initialMatches != updatedMatches, true);
    });

    testWidgets('Backspace deletion removes matched token', (tester) async {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            text: 'delete',
            style: const TextStyle(color: Colors.red),
            deleteOnBack: true,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(controller: controller),
          ),
        ),
      );

      controller.value = const TextEditingValue(
        text: 'Please delete me',
        selection: TextSelection.collapsed(offset: 13),
      );
      await tester.pump();

      controller.value = const TextEditingValue(
        text: 'Please delet me',
        selection: TextSelection.collapsed(offset: 12),
      );
      await tester.pump();

      expect(controller.text, equals('Please  me'));
      controller.dispose();
    });

    test('Cache invalidation', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem(
            text: 'test',
            style: const TextStyle(color: Colors.red),
          ),
        ],
      );

      controller.text = 'This is a test';
      controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      final initialState = controller.toString();

      controller.updateTargetMatches([
        MatchTargetItem(
          text: 'different',
          style: const TextStyle(color: Colors.blue),
        ),
      ]);

      controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(),
        withComposing: false,
      );

      expect(initialState != controller.toString(), true);
    });

    test('highlightOnce highlights only the first occurrence (#57)', () {
      final controller = RichTextController(
        targetMatches: [
          MatchTargetItem.text(
            'hospital',
            style: const TextStyle(color: Colors.red),
            highlightOnce: true,
          ),
          MatchTargetItem(
            regex: RegExp(r'care', caseSensitive: false),
            style: const TextStyle(color: Colors.green),
            highlightOnce: true,
          ),
        ],
      );

      controller.text = 'hospital and hospital, CARE and care';
      final span = controller.buildTextSpan(
        context: mockContext,
        style: const TextStyle(color: Colors.black),
        withComposing: false,
      );

      final redSpans = span.children!
          .whereType<TextSpan>()
          .where((s) => s.style?.color == Colors.red)
          .toList();
      final greenSpans = span.children!
          .whereType<TextSpan>()
          .where((s) => s.style?.color == Colors.green)
          .toList();

      expect(redSpans.length, 1);
      expect(redSpans.first.text, 'hospital');
      expect(greenSpans.length, 1);
      expect(greenSpans.first.text, 'CARE');
    });
  });
}
