// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'models/match_target_item.model.dart';

class _ResolvedMatch {
  final int start;
  final int end;
  final String text;
  final MatchTargetItem item;
  final int targetIndex;

  const _ResolvedMatch({
    required this.start,
    required this.end,
    required this.text,
    required this.item,
    required this.targetIndex,
  });
}

/// A custom [TextEditingController] that supports rich text styling based on regex patterns
/// and word matching. It allows you to highlight specific text patterns and apply custom styles
/// to matched text. Additionally, it supports dynamic updates, IME composition, and tap callbacks
/// for matched text.
class RichTextController extends TextEditingController {
  List<MatchTargetItem> _targetMatches;
  final Function(List<String> match)? onMatch;
  final Function(List<Map<String, List<int>>>)? onMatchIndex;

  /// The active list of [MatchTargetItem] definitions.
  ///
  /// Returns an unmodifiable view; use [updateTargetMatches] to replace them.
  List<MatchTargetItem> get targetMatches => List.unmodifiable(_targetMatches);

  String _lastValue = '';
  _ResolvedMatch? _matchUnderCursor;
  final List<TapGestureRecognizer> _recognizers = [];

  /// Controls the dotAll property merged into each compiled [RegExp] in the controller.
  bool regExpDotAll;

  /// Controls the multiLine property merged into each compiled [RegExp] in the controller.
  bool regExpMultiLine;

  /// Controls the unicode property merged into each compiled [RegExp] in the controller.
  bool regExpUnicode;

  List<RegExp>? _compiledRegexes;
  List<MatchTargetItem>? _cachedTargetMatches;

  static final RegExp _asciiWordChar = RegExp(r'[a-zA-Z0-9_]');

  /// Creates a new [RichTextController].
  ///
  /// - [text]: The initial text for the controller.
  /// - [targetMatches]: A list of [MatchTargetItem] objects defining the text or regex patterns
  ///   to match and their associated styles.
  /// - [onMatch]: An optional callback triggered when matches are found.
  /// - [onMatchIndex]: An optional callback triggered with the indices of matches.
  /// - [regExpDotAll]: Merged into each compiled [RegExp]'s `dotAll` property.
  /// - [regExpMultiLine]: Merged into each compiled [RegExp]'s `multiLine` property.
  /// - [regExpUnicode]: Merged into each compiled [RegExp]'s `unicode` property.
  RichTextController({
    super.text,
    required List<MatchTargetItem> targetMatches,
    this.onMatch,
    this.onMatchIndex,
    this.regExpDotAll = false,
    this.regExpMultiLine = false,
    this.regExpUnicode = false,
  }) : _targetMatches = List<MatchTargetItem>.from(targetMatches);

  /// Updates the target matches dynamically without mutating the caller's list.
  void updateTargetMatches(List<MatchTargetItem> newTargetMatches) {
    _targetMatches = List<MatchTargetItem>.from(newTargetMatches);
    _invalidateCache();
    notifyListeners();
  }

  /// Updates the RegExp properties dynamically.
  void updateRegExpProperties({
    bool? dotAll,
    bool? multiLine,
    bool? unicode,
  }) {
    bool changed = false;

    if (dotAll != null && dotAll != regExpDotAll) {
      regExpDotAll = dotAll;
      changed = true;
    }

    if (multiLine != null && multiLine != regExpMultiLine) {
      regExpMultiLine = multiLine;
      changed = true;
    }

    if (unicode != null && unicode != regExpUnicode) {
      regExpUnicode = unicode;
      changed = true;
    }

    if (changed) {
      _invalidateCache();
      notifyListeners();
    }
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    _disposeRecognizers();

    if (text.isEmpty || _targetMatches.isEmpty) {
      _matchUnderCursor = null;
      _lastValue = text;
      return TextSpan(style: style, text: text);
    }

    final matches = <String>{};
    final matchIndex = <Map<String, List<int>>>[];
    final resolvedMatches = _findAllResolvedMatches(text);

    // Handle IME composing region
    if (withComposing &&
        value.composing.isValid &&
        !value.composing.isCollapsed &&
        value.composing.start >= 0 &&
        value.composing.end <= text.length) {
      final span = _handleComposingText(
        style,
        resolvedMatches,
        matches,
        matchIndex,
      );
      _lastValue = text;
      return span;
    }

    final previousMatchUnderCursor = _matchUnderCursor;
    _matchUnderCursor = null;

    final children = _processText(
      text,
      style,
      resolvedMatches,
      matches,
      matchIndex,
      0,
    );

    if (isBack(text, _lastValue) &&
        previousMatchUnderCursor != null &&
        previousMatchUnderCursor.item.deleteOnBack) {
      _handleBackspaceDelete(previousMatchUnderCursor);
    }

    _triggerCallbacks(matches, matchIndex);

    _lastValue = text;
    return TextSpan(style: style, children: children);
  }

  /// Handles IME composing text by splitting the text into non-composing and composing parts.
  TextSpan _handleComposingText(
    TextStyle? style,
    List<_ResolvedMatch> resolvedMatches,
    Set<String> matches,
    List<Map<String, List<int>>> matchIndex,
  ) {
    final children = <TextSpan>[];
    final composingStart = value.composing.start;
    final composingEnd = value.composing.end;

    if (composingStart > 0) {
      final nonComposingText = text.substring(0, composingStart);
      children.addAll(_processText(
        nonComposingText,
        style,
        resolvedMatches,
        matches,
        matchIndex,
        0,
      ));
    }

    final composingText = text.substring(composingStart, composingEnd);
    final matchedItem = _findMatchedItemForText(composingText);
    final baseComposingStyle = matchedItem?.style ?? style ?? const TextStyle();

    children.add(TextSpan(
      text: composingText,
      style: baseComposingStyle.copyWith(decoration: TextDecoration.underline),
    ));

    if (composingEnd < text.length) {
      final remainingText = text.substring(composingEnd);
      children.addAll(_processText(
        remainingText,
        style,
        resolvedMatches,
        matches,
        matchIndex,
        composingEnd,
      ));
    }

    return TextSpan(style: style, children: children);
  }

  /// Processes a text segment and generates [TextSpan]s for matched and non-matched text.
  List<TextSpan> _processText(
    String segment,
    TextStyle? style,
    List<_ResolvedMatch> resolvedMatches,
    Set<String> matches,
    List<Map<String, List<int>>> matchIndex,
    int startOffset,
  ) {
    final children = <TextSpan>[];
    int lastMatchEnd = startOffset;

    for (final match in resolvedMatches) {
      final matchStart = match.start - startOffset;
      final matchEnd = match.end - startOffset;

      if (matchStart < 0 || matchEnd > segment.length) continue;

      if (matchStart > lastMatchEnd - startOffset) {
        final nonMatchText =
            segment.substring(lastMatchEnd - startOffset, matchStart);
        children.add(TextSpan(text: nonMatchText, style: style));
      }

      matches.add(match.text);
      children.add(_createTextSpanForMatch(match.text, match.item));
      _cacheMatchUnderCursor(match);
      lastMatchEnd = match.end;
      _addMatchIndex(match, matchIndex);
    }

    if (lastMatchEnd - startOffset < segment.length) {
      final remainingText = segment.substring(lastMatchEnd - startOffset);
      children.add(TextSpan(text: remainingText, style: style));
    }

    return children;
  }

  /// Finds the first matching [MatchTargetItem] for [candidate], or `null` if none matches.
  MatchTargetItem? _findMatchedItemForText(String candidate) {
    final regexes = _getCompiledRegexes();
    for (int i = 0; i < regexes.length; i++) {
      if (regexes[i].hasMatch(candidate)) {
        return _targetMatches[i];
      }
    }
    return null;
  }

  /// Creates a [TextSpan] for matched text and tracks any [TapGestureRecognizer] for disposal.
  TextSpan _createTextSpanForMatch(String matchText, MatchTargetItem item) {
    TapGestureRecognizer? recognizer;
    if (item.onTap != null) {
      recognizer = TapGestureRecognizer()..onTap = () => item.onTap!(matchText);
      _recognizers.add(recognizer);
    }
    return TextSpan(
      text: matchText,
      style: item.style,
      recognizer: recognizer,
    );
  }

  void _cacheMatchUnderCursor(_ResolvedMatch match) {
    if (selection.baseOffset >= match.start &&
        selection.baseOffset <= match.end) {
      _matchUnderCursor = match;
    }
  }

  void _addMatchIndex(
    _ResolvedMatch match,
    List<Map<String, List<int>>> matchIndex,
  ) {
    if (onMatchIndex != null) {
      matchIndex.add({
        match.text: [match.start, match.end]
      });
    }
  }

  /// Handles backspace deletion of the matched token that was under the cursor.
  void _handleBackspaceDelete(_ResolvedMatch match) {
    if (selection.baseOffset != match.end - 1) return;

    final expectedText = text;
    final start = match.start;
    final end = match.end - 1;
    if (start < 0 || end < start || end > expectedText.length) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (text != expectedText) return;
      if (start < 0 || end > text.length) return;

      final newText = text.replaceRange(start, end, '');
      value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: start),
      );
      _matchUnderCursor = null;
    });
  }

  /// Triggers [onMatch] and [onMatchIndex] callbacks when matches are found.
  ///
  /// Defers execution to a post-frame callback when called during Flutter's
  /// build/layout/paint phase to avoid `setState() called during build`.
  void _triggerCallbacks(
    Set<String> matches,
    List<Map<String, List<int>>> matchIndex,
  ) {
    if (matches.isEmpty) return;
    if (onMatch == null && onMatchIndex == null) return;

    final immutableMatches = List<String>.unmodifiable(matches);
    final immutableIndices =
        onMatchIndex != null ? List<Map<String, List<int>>>.unmodifiable(matchIndex) : null;

    void dispatch() {
      onMatch?.call(immutableMatches);
      if (immutableIndices != null) {
        onMatchIndex?.call(immutableIndices);
      }
    }

    if (WidgetsBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      dispatch();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => dispatch());
    }
  }

  /// Compiles and caches one [RegExp] per [MatchTargetItem], preserving per-regex flags.
  List<RegExp> _getCompiledRegexes() {
    if (_compiledRegexes != null &&
        _cachedTargetMatches != null &&
        _listEquals(_cachedTargetMatches!, _targetMatches)) {
      return _compiledRegexes!;
    }

    final compiled = <RegExp>[];
    for (final target in _targetMatches) {
      if (target.regex != null) {
        final r = target.regex!;
        final multiLine = r.isMultiLine || regExpMultiLine;
        final dotAll = r.isDotAll || regExpDotAll;
        final unicode = r.isUnicode || regExpUnicode;

        if (multiLine == r.isMultiLine &&
            dotAll == r.isDotAll &&
            unicode == r.isUnicode) {
          compiled.add(r);
        } else {
          compiled.add(RegExp(
            r.pattern,
            caseSensitive: r.isCaseSensitive,
            multiLine: multiLine,
            dotAll: dotAll,
            unicode: unicode,
          ));
        }
      } else if (target.text != null) {
        final raw = target.text!;
        final escaped = RegExp.escape(raw);
        final pattern = target.allowInlineMatching
            ? escaped
            : _wrapLiteralWithBoundaries(raw, escaped);
        compiled.add(RegExp(
          pattern,
          multiLine: regExpMultiLine,
          dotAll: regExpDotAll,
          unicode: regExpUnicode,
        ));
      }
    }

    _cachedTargetMatches = List<MatchTargetItem>.from(_targetMatches);
    _compiledRegexes = compiled;
    return compiled;
  }

  /// Wraps a literal match with `\b` only on ASCII-word edges so symbols (`#`, `@`, `!`)
  /// and non-ASCII scripts (e.g., Japanese, Chinese, Arabic) still match properly.
  String _wrapLiteralWithBoundaries(String raw, String escaped) {
    final startsWithWord = _asciiWordChar.hasMatch(raw[0]);
    final endsWithWord = _asciiWordChar.hasMatch(raw[raw.length - 1]);
    final prefix = startsWithWord ? r'\b' : '';
    final suffix = endsWithWord ? r'\b' : '';
    return '$prefix$escaped$suffix';
  }

  /// Runs all compiled regexes and returns sorted, non-overlapping [_ResolvedMatch] items.
  List<_ResolvedMatch> _findAllResolvedMatches(String input) {
    final regexes = _getCompiledRegexes();
    final candidates = <_ResolvedMatch>[];

    for (int i = 0; i < regexes.length; i++) {
      final item = _targetMatches[i];
      for (final match in regexes[i].allMatches(input)) {
        if (match.start == match.end) continue;
        candidates.add(_ResolvedMatch(
          start: match.start,
          end: match.end,
          text: match.group(0)!,
          item: item,
          targetIndex: i,
        ));
      }
    }

    candidates.sort((a, b) {
      final startCmp = a.start.compareTo(b.start);
      if (startCmp != 0) return startCmp;
      final indexCmp = a.targetIndex.compareTo(b.targetIndex);
      if (indexCmp != 0) return indexCmp;
      return b.end.compareTo(a.end);
    });

    final resolved = <_ResolvedMatch>[];
    final seenByTarget = <int, Set<String>>{};
    int lastEnd = 0;
    for (final candidate in candidates) {
      if (candidate.start < lastEnd) continue;

      if (candidate.item.highlightOnce) {
        final seen = seenByTarget.putIfAbsent(
          candidate.targetIndex,
          () => <String>{},
        );
        final isCaseSensitive = candidate.item.regex?.isCaseSensitive ?? true;
        final key =
            isCaseSensitive ? candidate.text : candidate.text.toLowerCase();
        if (!seen.add(key)) continue;
      }

      resolved.add(candidate);
      lastEnd = candidate.end;
    }
    return resolved;
  }

  bool _listEquals<T>(List<T> list1, List<T> list2) {
    if (identical(list1, list2)) return true;
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }

  /// Returns `true` when [current] is strictly shorter than [last].
  bool isBack(String current, String last) {
    return current.length < last.length;
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _invalidateCache() {
    _compiledRegexes = null;
    _cachedTargetMatches = null;
  }

  @override
  void dispose() {
    _disposeRecognizers();
    _invalidateCache();
    super.dispose();
  }

  @override
  String toString() {
    return 'RichTextController(targetMatches: $_targetMatches, onMatch: $onMatch, onMatchIndex: $onMatchIndex, regExpDotAll: $regExpDotAll, regExpMultiLine: $regExpMultiLine, regExpUnicode: $regExpUnicode, _compiledRegexes: $_compiledRegexes)';
  }
}
