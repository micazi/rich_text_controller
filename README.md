# rich_text_controller

![Pub Version](https://img.shields.io/pub/v/rich_text_controller) ![License](https://img.shields.io/github/license/micazi/rich_text_controller) ![Pub Points](https://img.shields.io/pub/points/rich_text_controller)

**`rich_text_controller`** is an extended text editing controller for Flutter that supports applying different inline styles based on custom regex patterns. This package simplifies text styling and interaction in Flutter applications, making it easy to create feature-rich text inputs.

---

## Table of Contents

1. [Demo](#demo)
2. [Features](#features)
3. [Installation](#installation)
4. [Migration Guide (3.x → 4.0.0)](#migration-guide-3x--400)
5. [Usage](#usage)
6. [Contributing](#contributing)
7. [License](#license)

---
## Demo

<img src="https://github.com/micazi/rich_text_controller/raw/master/example/demo.gif" alt="Demo GIF" width="300" />

---

## Features

- **Custom Regex Styling**: Apply styles dynamically to text patterns.
- **Interactive Callbacks**: Define actions for user interactions with matched text.
- **Dynamic Updates**: Modify regex patterns on the fly without recreating the controller.
- **IME Composition Support**: Smooth handling for languages like Japanese and Chinese.
- **Performance Optimizations**: Cached regex for better performance.
- **RichWrapper Widget**: A widget for seamless integration with the controller.
- **Fine-grained Configuration**: Control deletion behavior, styles, and tap actions for specific matches.

---

## Installation

1. Add the package to your `pubspec.yaml` file:

```yaml
dependencies:
  rich_text_controller: ^[latest_version]
```

2. Run the following command to install the package:

```bash
flutter pub get
```

3. Import the package into your Dart file:

```dart
import 'package:rich_text_controller/rich_text_controller.dart';
```

---

## Breaking Changes in 4.0.0

- **Migrated to standalone `package:material_ui`:** `lib/src/rich_wrapper.dart` now imports `package:flutter/widgets.dart` (no runtime Material dependency), and all tests and examples use `package:material_ui/material_ui.dart` instead of deprecated `package:flutter/material.dart`.
- **Minimum Flutter SDK bumped to `>=3.47.0`.**
- **`RichTextController.targetMatches` is now unmodifiable:** Call `updateTargetMatches(...)` to replace targets instead of mutating the list directly.
- **`RichWrapper.deleteOnBack` is deprecated:** Set `deleteOnBack` on individual `MatchTargetItem` instances.

## Migration Guide (3.x → 4.0.0)

### 1. Upgrade Flutter & dependencies

Ensure your project uses **Flutter `>=3.47.0`**, then bump `rich_text_controller`:

```yaml
dependencies:
  rich_text_controller: ^4.0.0
```

`rich_text_controller` has no runtime Material dependency (only `package:flutter/widgets.dart`). If your app uses Material widgets, migrate from `package:flutter/material.dart` to the standalone `material_ui` package:

```bash
flutter pub add material_ui
dart fix --apply --code=migrate_design_widgets
```

### 2. Stop mutating `controller.targetMatches` directly

`controller.targetMatches` now returns an unmodifiable list.

```dart
// Before (3.x)
controller.targetMatches.add(
  MatchTargetItem.text('new', style: const TextStyle(color: Colors.blue)),
);

// After (4.0.0)
controller.updateTargetMatches([
  ...controller.targetMatches,
  MatchTargetItem.text('new', style: const TextStyle(color: Colors.blue)),
]);
```

### 3. Move `deleteOnBack` from `RichWrapper` to `MatchTargetItem`

`RichWrapper.deleteOnBack` is deprecated and unused.

```dart
// Before (3.x)
RichWrapper(
  deleteOnBack: true,
  targetMatches: [
    MatchTargetItem.text('@user', style: const TextStyle(color: Colors.blue)),
  ],
  child: (controller) => TextField(controller: controller),
);

// After (4.0.0)
RichWrapper(
  targetMatches: [
    MatchTargetItem.text(
      '@user',
      style: const TextStyle(color: Colors.blue),
      deleteOnBack: true,
    ),
  ],
  child: (controller) => TextField(controller: controller),
);
```

### 4. `onMatch` is now optional

You can omit `onMatch` when you only need styling (no empty callback needed):

```dart
// Before (3.x)
RichTextController(
  targetMatches: targets,
  onMatch: (_) {},
);

// After (4.0.0)
RichTextController(
  targetMatches: targets,
);
```

### 5. Regex flags & boundaries

- Individual `RegExp` flags (such as `caseSensitive: false`) are now preserved per `MatchTargetItem` instead of being overridden when combined.
- Regex patterns are no longer automatically wrapped in `\b...\b`. If you previously relied on implicit word boundaries for a regex target, add `\b` explicitly to that pattern.

### 6. Example / `README` signature updates (from older 1.x/2.x snippets)

- Use `style:` instead of `textStyle:` on `MatchTargetItem`.
- Use 1-arg `onMatch: (matches) {}` instead of `(match, target) {}`.

## Usage

Here's a quick example of how to use `RichTextController` to style specific patterns in a `TextField`:

### Example

```dart
import 'package:material_ui/material_ui.dart';
import 'package:rich_text_controller/rich_text_controller.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final RichTextController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RichTextController(
      text: '',
      onMatch: (matches) {
        debugPrint('Matches found: $matches');
      },
      targetMatches: [
        MatchTargetItem(
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
          regex: RegExp(r'#[a-zA-Z0-9_]+'),
        ),
        MatchTargetItem(
          style: const TextStyle(color: Colors.green),
          regex: RegExp(r'@[a-zA-Z0-9_]+'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('RichTextController Example')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _controller,
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ),
        ),
      ),
    );
  }
}
```

---


## Contributing

Contributions are always welcome! Here’s how you can help:

1. Report bugs or request features via GitHub Issues.
2. Submit pull requests with well-documented code and examples.
3. Share your thoughts and ideas to improve the package.

---

## License

Licensed under the MIT License. You are free to use, modify, and distribute this package. See the [LICENSE](LICENSE) file for details.

