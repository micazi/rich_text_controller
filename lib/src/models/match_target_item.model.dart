import 'package:flutter/widgets.dart';

/// A model class representing a match target for the [RichTextController].
///
/// This class defines how specific text patterns or exact strings should be matched
/// and styled within a `RichText` widget. It also supports additional behaviors like
/// inline matching, deletion on backspace, single-occurrence highlighting, and tap callbacks.
class MatchTargetItem {
  /// The exact text to match. Either [text] or [regex] must be provided, but not both.
  final String? text;

  /// The regular expression to match. Either [text] or [regex] must be provided, but not both.
  final RegExp? regex;

  /// The text style to apply to the matched text.
  final TextStyle style;

  /// Whether the entire matched text should be deleted when the backspace key is pressed.
  final bool deleteOnBack;

  /// Whether the pattern can match within words (inline matching).
  final bool allowInlineMatching;

  /// Whether each distinct matched word/text for this target should only be highlighted once.
  final bool highlightOnce;

  /// A callback function that is triggered when the matched text is tapped.
  final Function(String match)? onTap;

  /// Creates a new [MatchTargetItem] instance.
  ///
  /// Either [text] or [regex] must be provided, but not both.
  ///
  /// Throws an [ArgumentError] if both [text] and [regex] are provided or if neither is provided.
  MatchTargetItem({
    this.text,
    this.regex,
    required this.style,
    this.allowInlineMatching = false,
    this.deleteOnBack = false,
    this.highlightOnce = false,
    this.onTap,
  }) {
    validate();
  }

  /// Creates a [MatchTargetItem] from a RegExp pattern string.
  factory MatchTargetItem.pattern(
    String pattern, {
    required TextStyle style,
    bool allowInlineMatching = false,
    bool deleteOnBack = false,
    bool highlightOnce = false,
    Function(String match)? onTap,
  }) {
    return MatchTargetItem(
      regex: RegExp(pattern),
      style: style,
      allowInlineMatching: allowInlineMatching,
      deleteOnBack: deleteOnBack,
      highlightOnce: highlightOnce,
      onTap: onTap,
    );
  }

  /// Creates a [MatchTargetItem] specifically for exact text matching.
  factory MatchTargetItem.text(
    String text, {
    required TextStyle style,
    bool allowInlineMatching = false,
    bool deleteOnBack = false,
    bool highlightOnce = false,
    Function(String match)? onTap,
  }) {
    return MatchTargetItem(
      text: text,
      style: style,
      allowInlineMatching: allowInlineMatching,
      deleteOnBack: deleteOnBack,
      highlightOnce: highlightOnce,
      onTap: onTap,
    );
  }

  /// Validates the configuration of this [MatchTargetItem].
  ///
  /// Throws an [ArgumentError] if:
  /// - Both [text] and [regex] are provided.
  /// - Neither [text] nor [regex] is provided.
  /// - [text] is provided but is empty.
  /// - [regex] is provided but its pattern is empty.
  void validate() {
    if (text == null && regex == null) {
      throw ArgumentError('Either text or regex must be provided');
    }
    if (text != null && regex != null) {
      throw ArgumentError('Only one of text or regex should be provided');
    }
    if (text != null && text!.isEmpty) {
      throw ArgumentError('Text cannot be empty');
    }
    if (regex != null && regex!.pattern.isEmpty) {
      throw ArgumentError('Regex pattern cannot be empty');
    }
  }

  /// Creates a copy of this [MatchTargetItem] with optional parameter overrides.
  MatchTargetItem copyWith({
    String? text,
    RegExp? regex,
    TextStyle? style,
    bool? allowInlineMatching,
    bool? deleteOnBack,
    bool? highlightOnce,
    Function(String match)? onTap,
  }) {
    return MatchTargetItem(
      text: text ?? this.text,
      regex: regex ?? this.regex,
      style: style ?? this.style,
      allowInlineMatching: allowInlineMatching ?? this.allowInlineMatching,
      deleteOnBack: deleteOnBack ?? this.deleteOnBack,
      highlightOnce: highlightOnce ?? this.highlightOnce,
      onTap: onTap ?? this.onTap,
    );
  }

  @override
  String toString() {
    return 'MatchTargetItem(text: $text, regex: $regex, style: $style, '
        'allowInlineMatching: $allowInlineMatching, deleteOnBack: $deleteOnBack, '
        'highlightOnce: $highlightOnce, onTap: $onTap)';
  }

  @override
  bool operator ==(covariant MatchTargetItem other) {
    if (identical(this, other)) return true;

    return other.text == text &&
        other.regex?.pattern == regex?.pattern &&
        other.regex?.isCaseSensitive == regex?.isCaseSensitive &&
        other.regex?.isMultiLine == regex?.isMultiLine &&
        other.regex?.isDotAll == regex?.isDotAll &&
        other.regex?.isUnicode == regex?.isUnicode &&
        other.style == style &&
        other.allowInlineMatching == allowInlineMatching &&
        other.deleteOnBack == deleteOnBack &&
        other.highlightOnce == highlightOnce &&
        other.onTap == onTap;
  }

  @override
  int get hashCode {
    return Object.hash(
      text,
      regex?.pattern,
      regex?.isCaseSensitive,
      regex?.isMultiLine,
      regex?.isDotAll,
      regex?.isUnicode,
      style,
      allowInlineMatching,
      deleteOnBack,
      highlightOnce,
      onTap,
    );
  }
}
