import 'package:flutter/widgets.dart';
import 'controller.dart';
import 'models/match_target_item.model.dart';

/// A wrapper widget around text fields that provides real-time updates for the [RichTextController]'s matching parameters.
///
/// This widget is designed to work with [RichTextController] to apply styles and behaviors
/// to specific text patterns or exact strings within a text field. It supports features like
/// inline matching, deletion on backspace, and callbacks for matched text.
///
/// Example usage:
/// ```dart
/// RichWrapper(
///   targetMatches: [
///     MatchTargetItem.text(
///       'coco',
///       style: TextStyle(
///         color: Colors.blue,
///         backgroundColor: Colors.green,
///       ),
///       allowInlineMatching: true,
///     ),
///   ],
///   child: (controller) => TextField(controller: controller),
/// );
/// ```
class RichWrapper extends StatefulWidget {
  /// The initial text to be displayed in the text field.
  final String? initialText;

  /// A list of [MatchTargetItem] objects defining the text patterns or exact strings to match
  /// and their corresponding styles and behaviors.
  final List<MatchTargetItem> targetMatches;

  /// A callback function triggered when matches are found.
  /// The callback provides a list of matched strings.
  final Function(List<String> match)? onMatch;

  /// A callback function triggered with the indices of matches.
  /// The callback provides a list of maps, where each map contains the matched string
  /// and its corresponding indices in the text.
  final Function(List<Map<String, List<int>>>)? onMatchIndex;

  /// Deprecated: configure `deleteOnBack` directly on individual [MatchTargetItem] instances.
  @Deprecated(
    'Set deleteOnBack on individual MatchTargetItem instances instead.',
  )
  final bool? deleteOnBack;

  /// Controls the `dotAll` property merged into each compiled [RegExp].
  final bool regExpDotAll;

  /// Controls the `multiLine` property merged into each compiled [RegExp].
  final bool regExpMultiLine;

  /// Controls the `unicode` property merged into each compiled [RegExp].
  final bool regExpUnicode;

  /// A builder function that returns a widget (typically a [TextField] or [TextFormField])
  /// and accepts a [RichTextController] as its argument.
  final Widget Function(RichTextController controller) child;

  /// Creates a new [RichWrapper] instance.
  const RichWrapper({
    super.key,
    this.initialText,
    required this.targetMatches,
    this.onMatch,
    this.onMatchIndex,
    @Deprecated(
      'Set deleteOnBack on individual MatchTargetItem instances instead.',
    )
    this.deleteOnBack = false,
    this.regExpDotAll = false,
    this.regExpMultiLine = false,
    this.regExpUnicode = false,
    required this.child,
  });

  @override
  State<RichWrapper> createState() => _RichWrapperState();
}

class _RichWrapperState extends State<RichWrapper> {
  late RichTextController _controller;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    _controller = RichTextController(
      text: widget.initialText ?? '',
      targetMatches: widget.targetMatches,
      onMatch: widget.onMatch,
      onMatchIndex: widget.onMatchIndex,
      regExpDotAll: widget.regExpDotAll,
      regExpMultiLine: widget.regExpMultiLine,
      regExpUnicode: widget.regExpUnicode,
    );
  }

  @override
  void didUpdateWidget(covariant RichWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialText != widget.initialText) {
      _controller.text = widget.initialText ?? '';
    }

    final shouldUpdateMatches =
        !_listEquals(oldWidget.targetMatches, widget.targetMatches);
    final shouldUpdateRegExp = oldWidget.regExpDotAll != widget.regExpDotAll ||
        oldWidget.regExpMultiLine != widget.regExpMultiLine ||
        oldWidget.regExpUnicode != widget.regExpUnicode;

    if (shouldUpdateMatches) {
      _controller.updateTargetMatches(widget.targetMatches);
    }

    if (shouldUpdateRegExp) {
      _controller.updateRegExpProperties(
        dotAll: widget.regExpDotAll,
        multiLine: widget.regExpMultiLine,
        unicode: widget.regExpUnicode,
      );
    }
  }

  bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
