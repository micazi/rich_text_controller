## 4.0.0
- **BREAKING CHANGE**: Migrated away from deprecated `package:flutter/material.dart`. `RichWrapper` now imports `package:flutter/widgets.dart` (zero runtime Material dependency), and tests/examples use standalone `package:material_ui/material_ui.dart` (`material_ui: ^1.0.0`).
- **BREAKING CHANGE**: Bumped minimum Flutter SDK constraint to `>=3.47.0`.
- **BREAKING CHANGE**: `RichTextController.targetMatches` now returns an unmodifiable view; use `updateTargetMatches(...)` to update targets without mutating caller-owned or `const` lists.
- **FIX**: Short-circuit `buildTextSpan` when `text` or `targetMatches` is empty (`#52`, `#58`).
- **FIX**: Style unmatched IME composing text with the base text style and underline instead of falling back to `targetMatches.first` (`#54`).
- **FIX**: Compile and cache one `RegExp` per `MatchTargetItem`, preserving per-regex flags (`caseSensitive`, `multiLine`, `dotAll`, `unicode`), resolving matches directly without re-running `.hasMatch`, and supporting non-ASCII/Japanese text and symbol-prefixed regexes (`#55`, `#56`).
- **FEAT**: Make `onMatch` optional in `RichTextController` (`#53`).
- **FIX**: Dispose `TapGestureRecognizer` instances created in `buildTextSpan` on rebuild and `dispose()` to prevent memory leaks.
- **FIX**: Defer `onMatch`/`onMatchIndex` callbacks when called during an active frame build/layout phase to avoid `setState() called during build`.
- **FIX**: Guard `_handleBackspaceDelete` against stale match state and tighten `isBack` to `current.length < last.length`.
- **FIX**: In `RichWrapper`, compare `targetMatches` by value instead of reference, stop forwarding a dummy `onMatchIndex` closure, and mark unused `deleteOnBack` as `@Deprecated`.
- **FIX**: Include `RegExp` flags in `MatchTargetItem` equality and `hashCode`.
- **FIX**: Move `flutter_test` from `dependencies` to `dev_dependencies` and move tests from `lib/test/` to root `test/`.
- **DOC**: Add 4.0.0 breaking-change notice and fix the `README.md` example to match the current API (`#51`).

## 3.0.1
- **DOC**: Resizing of the demo gif and updated the source URL.
## 3.0.0
- **BREAKING CHANGE**: Removed `regExpCaseSensitive` property from `RichTextController`. Users must now set case sensitivity directly in the `RegExp` objects provided in `targetMatches`.
- **BREAKING CHANGE**: Updated the `MatchTargetItem` to include the `deleteOnBack` method to be able to set it exclusively for a certain match target.
- **FEAT**: Added IME composition support for languages like Japanese and Chinese. The `buildTextSpan` method now properly handles the `withComposing` parameter.
- **FEAT**: Added `updateTargetMatches` method to `RichTextController` for dynamic updates to `targetMatches` without recreating the controller.
- **FEAT**: Added `onTap` method for the `MatchTargetItem` to be able to get a tap callback on a match.
- **FEAT**: Enhanced `RichWrapper` to dynamically update the `RichTextController` when `targetMatches` or other properties change.
- **FEAT**: Added `copyWith` method to `MatchTargetItem` for easier modification of match target configurations.
- **FIX**: Fixed IME composition underline not appearing during pre-edit text.
- **FIX**: Fixed exception during Chinese input with Apple keyboard by validating `composingRange`.
- **FIX**: Fixed unintuitive behavior of `regExpCaseSensitive` overriding individual `RegExp` settings.
- **FIX**: Cached combined regex in `RichTextController` to improve performance.
- **FIX**: Improved error handling for invalid `targetMatches` and `composingRange`.
- **TEST**: Added testing for all of the controller's features, as well as the  rich_wrapper widget and the targetMatch model.
- **DOC**: Updated documentation for all public APIs, including `RichWrapper`, `RichTextController`, and `MatchTargetItem`.
- **DOC**: Added example usage and detailed explanations for all features in the README and API reference.
- **DEPS**: Updated SDK and package dependencies to the latest stable versions.
- **CHORE**: Improved error handling and validation in `MatchTargetItem` to ensure proper configuration of `text` and `regex`.
- **CHORE**: Refactored code for better readability and maintainability.
---

## 2.0.1
- **DOC**: Doc updates.

## 2.0.0
- **FIX**: Resolved Issues.
- **FEAT**: Added RichWrapper Widget.

---

## 1.4.2
- **FIX**: Resolved Issues.

## 1.4.0
- **FIX**: Resolved Issues.
- **FEAT**: Added deleteOnBack functionality.

## 1.3.0
- **FIX**: Resolved Issues.
- **FEAT**: Added Null safety.

## 1.2.0
- **FIX**: Resolved Issues.
- **FEAT**: Added String-Matching.

## 1.1.0
- **FEAT**: Added onMatch Callback.

## 1.0.1
- **DOC**: Added Example.

## 1.0.0
- **INIT**: First Release.

