/// Deterministic Flutter Dart code generator for Flawless IR v1 documents.
library;

import '../tokens/layout_tokens.dart';
import 'ir_document.dart';
import 'ir_node.dart';
import 'ir_validator.dart';

/// Configuration options for [FlawlessIrDartGenerator].
class FlawlessDartCodegenOptions {
  /// Optional generated Dart `StatelessWidget` class name.
  ///
  /// Defaults to a PascalCase derivative of [FlawlessIrDocument.id].
  final String? className;

  /// Optional fixed form factor to resolve before emitting code.
  ///
  /// When `null` and [FlawlessIrDocument.deviceOverrides] is non-empty, emits
  /// a responsive `LayoutBuilder` dispatching across breakpoints.
  final FlawlessDeviceFormFactor? targetFormFactor;

  /// Whether to emit Dartdoc and `// X-Ray:` comments in generated code.
  final bool includeComments;

  /// Creates code-generation options.
  const FlawlessDartCodegenOptions({
    this.className,
    this.targetFormFactor,
    this.includeComments = true,
  });
}

/// Output produced by [FlawlessIrDartGenerator.generate].
class FlawlessDartCodegenResult {
  /// Generated Dart source code.
  final String source;

  /// Resolved generated widget class name.
  final String className;

  /// Validation result computed prior to emission.
  final FlawlessIrValidationResult validation;

  /// Sorted package imports included in [source].
  final List<String> imports;

  /// Creates a code-generation result.
  const FlawlessDartCodegenResult({
    required this.source,
    required this.className,
    required this.validation,
    required this.imports,
  });
}

/// Generates clean, deterministic, token-driven Flutter widget code from a
/// canonical [FlawlessIrDocument].
class FlawlessIrDartGenerator {
  final FlawlessIrValidator _validator;

  /// Creates a stateless Dart code generator.
  const FlawlessIrDartGenerator({
    FlawlessIrValidator validator = const FlawlessIrValidator(),
  }) : _validator = validator;

  /// Validates [document] and deterministically emits Flutter Dart code.
  FlawlessDartCodegenResult generate(
    FlawlessIrDocument document, {
    FlawlessDartCodegenOptions options = const FlawlessDartCodegenOptions(),
  }) {
    final validation = _validator.validate(document);
    final className = options.className ?? _toPascalCase(document.id);
    final imports = <String>{'package:flutter/material.dart'};

    final hasResponsiveOverrides =
        options.targetFormFactor == null && document.deviceOverrides.isNotEmpty;

    final String bodyCode;
    final helperMethods = StringBuffer();

    if (options.targetFormFactor != null) {
      final resolved = document.resolveForFormFactor(options.targetFormFactor!);
      bodyCode = _emitNode(
        resolved.root,
        indent: 4,
        imports: imports,
        includeComments: options.includeComments,
      );
    } else if (hasResponsiveOverrides) {
      imports.add('package:flawless_core/flawless_core.dart');
      final order = FlawlessDeviceFormFactor.values;
      for (final factor in order) {
        final methodName = '_build${_capitalize(factor.name)}';
        final resolved = document.resolveForFormFactor(factor);
        final nodeExpr = _emitNode(
          resolved.root,
          indent: 4,
          imports: imports,
          includeComments: options.includeComments,
        );
        helperMethods
          ..writeln()
          ..writeln('  Widget $methodName(BuildContext context) {')
          ..writeln('    return $nodeExpr;')
          ..writeln('  }');
      }

      bodyCode = '''LayoutBuilder(
      builder: (context, constraints) {
        final formFactor =
            FlawlessBreakpointScale.standard.resolveFormFactor(
          constraints.maxWidth,
        );
        return switch (formFactor) {
          FlawlessDeviceFormFactor.watch => _buildWatch(context),
          FlawlessDeviceFormFactor.phone => _buildPhone(context),
          FlawlessDeviceFormFactor.foldableCompact => _buildFoldableCompact(context),
          FlawlessDeviceFormFactor.foldableExpanded => _buildFoldableExpanded(context),
          FlawlessDeviceFormFactor.tablet => _buildTablet(context),
          FlawlessDeviceFormFactor.desktop => _buildDesktop(context),
        };
      },
    )''';
    } else {
      bodyCode = _emitNode(
        document.root,
        indent: 4,
        imports: imports,
        includeComments: options.includeComments,
      );
    }

    final sortedImports = imports.toList()..sort();
    final buffer = StringBuffer();

    if (options.includeComments) {
      buffer
        ..writeln('// Generated from Flawless IR v${document.schemaVersion}')
        ..writeln(
          '// Screen: ${document.name} (${document.category.name}) · Design System: ${document.designSystemId}',
        )
        ..writeln();
    }

    for (final importUri in sortedImports) {
      buffer.writeln("import '$importUri';");
    }
    buffer.writeln();

    if (options.includeComments) {
      buffer.writeln('/// ${document.name}.');
      if (document.description != null && document.description!.isNotEmpty) {
        buffer.writeln('///');
        buffer.writeln('/// ${document.description}');
      }
    }

    buffer
      ..writeln('class $className extends StatelessWidget {')
      ..writeln('  /// Creates [$className].')
      ..writeln('  const $className({super.key});')
      ..writeln()
      ..writeln('  @override')
      ..writeln('  Widget build(BuildContext context) {')
      ..writeln('    return $bodyCode;')
      ..writeln('  }')
      ..write(helperMethods.toString())
      ..writeln('}');

    return FlawlessDartCodegenResult(
      source: buffer.toString(),
      className: className,
      validation: validation,
      imports: List<String>.unmodifiable(sortedImports),
    );
  }

  String _emitNode(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required bool includeComments,
  }) {
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final commentPrefix = includeComments && node.xRayNote != null
        ? '/* X-Ray: ${_sanitizeComment(node.xRayNote!)} */ '
        : '';

    String wrapChildren(List<FlawlessIrNode> children) {
      if (children.isEmpty) return 'const <Widget>[]';
      final lines = children
          .map(
            (child) =>
                '$innerPad${_emitNode(child, indent: indent + 2, imports: imports, includeComments: includeComments)},',
          )
          .join('\n');
      return '[\n$lines\n$pad]';
    }

    String emitFirstChildOrBox() {
      if (node.children.isEmpty) return 'const SizedBox.shrink()';
      return _emitNode(
        node.children.first,
        indent: indent + 2,
        imports: imports,
        includeComments: includeComments,
      );
    }

    final expr = switch (node.type) {
      FlawlessIrNodeType.screen => '''Scaffold(
${innerPad}body: SafeArea(
$innerPad  child: ${emitFirstChildOrBox()},
$innerPad),
$pad)''',
      FlawlessIrNodeType.column => '''Column(
${innerPad}crossAxisAlignment: ${_crossAxisAlignment(node.props['crossAxisAlignment'])},
${innerPad}children: ${wrapChildren(node.children)},
$pad)''',
      FlawlessIrNodeType.row => '''Row(
${innerPad}mainAxisAlignment: ${_mainAxisAlignment(node.props['mainAxisAlignment'])},
${innerPad}children: ${wrapChildren(node.children)},
$pad)''',
      FlawlessIrNodeType.stack => '''Stack(
${innerPad}children: ${wrapChildren(node.children)},
$pad)''',
      FlawlessIrNodeType.grid => '''GridView.count(
${innerPad}shrinkWrap: true,
${innerPad}physics: const NeverScrollableScrollPhysics(),
${innerPad}crossAxisCount: ${(node.props['columns'] as num?)?.toInt() ?? 2},
${innerPad}mainAxisSpacing: ${(node.props['spacing'] as num?)?.toDouble() ?? 12.0},
${innerPad}crossAxisSpacing: ${(node.props['spacing'] as num?)?.toDouble() ?? 12.0},
${innerPad}children: ${wrapChildren(node.children)},
$pad)''',
      FlawlessIrNodeType.padding => '''Padding(
${innerPad}padding: EdgeInsets.all(${(node.props['all'] as num?)?.toDouble() ?? 16.0}),
${innerPad}child: ${emitFirstChildOrBox()},
$pad)''',
      FlawlessIrNodeType.center => '''Center(
${innerPad}child: ${emitFirstChildOrBox()},
$pad)''',
      FlawlessIrNodeType.spacer =>
        'const SizedBox(width: ${(node.props['width'] as num?)?.toDouble() ?? 0.0}, height: ${(node.props['height'] as num?)?.toDouble() ?? 12.0})',
      FlawlessIrNodeType.expanded => '''Expanded(
${innerPad}flex: ${(node.props['flex'] as num?)?.toInt() ?? 1},
${innerPad}child: ${emitFirstChildOrBox()},
$pad)''',
      FlawlessIrNodeType.scrollView => '''SingleChildScrollView(
${innerPad}child: ${emitFirstChildOrBox()},
$pad)''',
      FlawlessIrNodeType.card => _emitCard(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
      FlawlessIrNodeType.button => _emitButton(
          node,
          indent: indent,
          imports: imports,
        ),
      FlawlessIrNodeType.bottomNavBar => _emitBottomNavBar(
          node,
          indent: indent,
          imports: imports,
        ),
      FlawlessIrNodeType.textField => _emitTextField(node, imports: imports),
      FlawlessIrNodeType.toggleSwitch => _emitSwitch(node, imports: imports),
      FlawlessIrNodeType.checkbox => _emitCheckbox(node, imports: imports),
      FlawlessIrNodeType.chip => _emitChip(node, imports: imports),
      FlawlessIrNodeType.badge => _emitBadge(node, imports: imports),
      FlawlessIrNodeType.avatar => _emitAvatar(node, imports: imports),
      FlawlessIrNodeType.listTile => _emitListTile(
          node,
          indent: indent,
          imports: imports,
        ),
      FlawlessIrNodeType.tabs =>
        _emitTabs(node, indent: indent, imports: imports),
      FlawlessIrNodeType.searchBar => _emitSearchBar(node, imports: imports),
      FlawlessIrNodeType.progress => _emitProgress(node, imports: imports),
      FlawlessIrNodeType.dialog => _emitDialog(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
      FlawlessIrNodeType.toast => _emitToast(node, imports: imports),
      FlawlessIrNodeType.text => _emitText(node),
      FlawlessIrNodeType.icon => _emitIcon(node),
      FlawlessIrNodeType.animatedNumber => _emitAnimatedNumber(
          node,
          indent: indent,
          imports: imports,
        ),
      FlawlessIrNodeType.divider => 'const Divider()',
      FlawlessIrNodeType.image =>
        'const AspectRatio(aspectRatio: 16 / 9, child: DecoratedBox(decoration: BoxDecoration()))',
      FlawlessIrNodeType.morphContainer => _emitMorphContainer(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
      FlawlessIrNodeType.tactilePress => _emitTactilePress(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
      FlawlessIrNodeType.entrance => _emitEntrance(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
      FlawlessIrNodeType.staggeredColumn => _emitStaggeredColumn(
          node,
          indent: indent,
          imports: imports,
          childrenExpr: wrapChildren(node.children),
        ),
      FlawlessIrNodeType.themeScope => _emitThemeScope(
          node,
          indent: indent,
          imports: imports,
          childExpr: emitFirstChildOrBox(),
        ),
    };

    return '$commentPrefix$expr';
  }

  String _emitCard(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final variant = node.props['variant'] as String? ?? 'elevated';
    final padding = node.props['padding'] as String? ?? 'md';
    return '''FlawlessCard(
${innerPad}variant: FlawlessCardVariant.$variant,
${innerPad}padding: FlawlessCardPadding.$padding,
${innerPad}child: $childExpr,
$pad)''';
  }

  String _emitButton(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final label = node.props['label'] as String? ?? '';
    final variant = node.props['variant'] as String? ?? 'primary';
    final size = node.props['size'] as String? ?? 'md';
    final radius = node.props['radius'] as String? ?? 'pill';
    return '''FlawlessButton(
${innerPad}label: ${_dartString(label)},
${innerPad}variant: FlawlessButtonVariant.$variant,
${innerPad}size: FlawlessButtonSize.$size,
${innerPad}radius: FlawlessButtonRadius.$radius,
${innerPad}onPressed: () {},
$pad)''';
  }

  String _emitBottomNavBar(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final rawItems = node.props['items'];
    final items = rawItems is List ? rawItems : const [];
    final itemLines = items.isEmpty
        ? const [
            'FlawlessBottomNavItem(iconCodePoint: 0xe318, label: \'Home\')',
          ]
        : items.map((item) {
            if (item is Map) {
              final label = item['label']?.toString() ?? 'Tab';
              final codePoint =
                  (item['iconCodePoint'] as num?)?.toInt() ?? 0xe318;
              return 'FlawlessBottomNavItem(iconCodePoint: $codePoint, label: ${_dartString(label)})';
            }
            return 'FlawlessBottomNavItem(iconCodePoint: 0xe318, label: ${_dartString(item.toString())})';
          }).toList();

    final renderedItems =
        itemLines.map((line) => '$innerPad  $line,').join('\n');
    return '''FlawlessBottomNavBar(
${innerPad}items: const [
$renderedItems
$innerPad],
${innerPad}currentIndex: ${(node.props['currentIndex'] as num?)?.toInt() ?? 0},
${innerPad}onChanged: (_) {},
$pad)''';
  }

  String _emitAnimatedNumber(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
  }) {
    imports.add('package:flawless_motion/flawless_motion.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final value = (node.props['value'] as num?)?.toDouble() ?? 0.0;
    final prefix = node.props['prefix'] as String? ?? '';
    final suffix = node.props['suffix'] as String? ?? '';
    final springExpr = _emitSpringExpr(node.motion, imports);
    return '''FlawlessAnimatedNumber(
${innerPad}value: $value,
${innerPad}prefix: ${_dartString(prefix)},
${innerPad}suffix: ${_dartString(suffix)},
${innerPad}spring: $springExpr,
$pad)''';
  }

  String _emitMorphContainer(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    imports.add('package:flawless_motion/flawless_motion.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final width = (node.props['width'] as num?)?.toDouble();
    final height = (node.props['height'] as num?)?.toDouble();
    final radius = (node.props['borderRadius'] as num?)?.toDouble() ?? 18.0;
    final springExpr = _emitSpringExpr(node.motion, imports);
    return '''FlawlessMorphContainer(
${width != null ? '${innerPad}width: $width,\n' : ''}${height != null ? '${innerPad}height: $height,\n' : ''}${innerPad}borderRadius: BorderRadius.circular($radius),
${innerPad}spring: $springExpr,
${innerPad}child: $childExpr,
$pad)''';
  }

  String _emitTactilePress(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    imports.add('package:flawless_motion/flawless_motion.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final springExpr = _emitSpringExpr(node.motion, imports);
    return '''FlawlessTactilePress(
${innerPad}spring: $springExpr,
${innerPad}onTap: () {},
${innerPad}child: $childExpr,
$pad)''';
  }

  String _emitEntrance(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    imports.add('package:flawless_motion/flawless_motion.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final delayMs = node.motion?.delayMs ?? 0;
    final springExpr = _emitSpringExpr(node.motion, imports);
    return '''FlawlessEntrance(
${innerPad}delay: const Duration(milliseconds: $delayMs),
${innerPad}spring: $springExpr,
${innerPad}child: $childExpr,
$pad)''';
  }

  String _emitStaggeredColumn(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childrenExpr,
  }) {
    imports.add('package:flawless_motion/flawless_motion.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final spacing = (node.props['spacing'] as num?)?.toDouble() ?? 12.0;
    final springExpr = _emitSpringExpr(node.motion, imports);
    return '''FlawlessStaggeredColumn(
${innerPad}spacing: $spacing,
${innerPad}spring: $springExpr,
${innerPad}children: $childrenExpr,
$pad)''';
  }

  String _emitText(FlawlessIrNode node) {
    final text = _dartString(node.props['text'] as String? ?? node.label ?? '');
    final rawStyle = node.props['style'];
    if (rawStyle is String && _allowedTextStyles.contains(rawStyle)) {
      return 'Text($text, style: Theme.of(context).textTheme.$rawStyle)';
    }
    return 'Text($text)';
  }

  String _emitIcon(FlawlessIrNode node) {
    final rawIcon = node.props['icon'];
    final iconExpr = rawIcon is String
        ? (_semanticIconMap[rawIcon] ?? 'Icons.circle_outlined')
        : 'Icons.circle_outlined';
    final size = (node.props['size'] as num?)?.toDouble() ?? 20.0;
    return 'Icon($iconExpr, size: $size)';
  }

  String _emitTextField(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final label = _dartString(node.props['label'] as String? ?? 'Input');
    return 'FlawlessTextField(label: $label)';
  }

  String _emitSwitch(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final val = node.props['value'] == true ? 'true' : 'false';
    final label = node.props['label'];
    if (label is String && label.isNotEmpty) {
      return 'FlawlessSwitch(value: $val, label: ${_dartString(label)}, onChanged: (_) {})';
    }
    return 'FlawlessSwitch(value: $val, onChanged: (_) {})';
  }

  String _emitCheckbox(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final val = node.props['value'] == true ? 'true' : 'false';
    final label = node.props['label'];
    if (label is String && label.isNotEmpty) {
      return 'FlawlessCheckbox(value: $val, label: ${_dartString(label)}, onChanged: (_) {})';
    }
    return 'FlawlessCheckbox(value: $val, onChanged: (_) {})';
  }

  String _emitChip(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final label = _dartString(node.props['label'] as String? ?? 'Chip');
    final selected = node.props['selected'] == true ? 'true' : 'false';
    return 'FlawlessChip(label: $label, selected: $selected, onPressed: () {})';
  }

  String _emitSearchBar(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final hint = _dartString(node.props['hint'] as String? ?? 'Search');
    return 'FlawlessSearchBar(hintText: $hint)';
  }

  String _emitProgress(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final variant = node.props['variant'] as String?;
    final value = node.props['value'];
    final parts = <String>[];
    if (variant == 'circular' || variant == 'skeleton') {
      parts.add('variant: FlawlessProgressVariant.$variant');
    }
    if (value is num) {
      parts.add('value: ${value.toDouble()}');
    }
    return parts.isEmpty
        ? 'const FlawlessProgress()'
        : 'const FlawlessProgress(${parts.join(', ')})';
  }

  String _emitTabs(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final rawTabs = node.props['tabs'];
    final tabLabels = rawTabs is List && rawTabs.isNotEmpty
        ? rawTabs.map((item) => item.toString()).toList()
        : const ['Overview', 'Activity'];
    final listLiteral = tabLabels.map(_dartString).join(', ');
    final selected = (node.props['selectedIndex'] as num?)?.toInt() ?? 0;
    return 'FlawlessTabs(tabs: const [$listLiteral], selectedIndex: $selected, onChanged: (_) {})';
  }

  String _emitBadge(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final parts = <String>[];
    final label = node.props['label'];
    final count = node.props['count'];
    final dot = node.props['dot'] == true;
    if (dot) {
      parts.add('dot: true');
    } else if (count is num) {
      parts.add('count: ${count.toInt()}');
    } else {
      parts.add('label: ${_dartString(label as String? ?? '1')}');
    }
    final variant = node.props['variant'];
    if (variant is String &&
        const {'soft', 'solid', 'outline'}.contains(variant)) {
      imports.add('package:flawless_core/flawless_core.dart');
      parts.add('variant: FlawlessBadgeVariant.$variant');
    }
    final size = node.props['size'];
    if (size is String && const {'sm', 'md', 'lg'}.contains(size)) {
      imports.add('package:flawless_core/flawless_core.dart');
      parts.add('size: FlawlessBadgeSize.$size');
    }
    return 'FlawlessBadge(${parts.join(', ')})';
  }

  String _emitAvatar(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final parts = <String>[];
    final initials = node.props['initials'] as String? ?? 'FL';
    parts.add('initials: ${_dartString(initials)}');
    final size = node.props['size'];
    if (size is String && const {'xs', 'sm', 'md', 'lg', 'xl'}.contains(size)) {
      imports.add('package:flawless_core/flawless_core.dart');
      parts.add('size: FlawlessAvatarPresetSize.$size');
    }
    final variant = node.props['variant'];
    if (variant is String &&
        const {'solid', 'soft', 'outline'}.contains(variant)) {
      imports.add('package:flawless_core/flawless_core.dart');
      parts.add('variant: FlawlessAvatarVariant.$variant');
    }
    if (node.props['showOnlineDot'] == true) {
      parts.add('showOnlineDot: true');
    }
    return 'FlawlessAvatar(${parts.join(', ')})';
  }

  String _emitListTile(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final title =
        _dartString(node.props['title'] as String? ?? node.label ?? 'Item');
    final subtitle = node.props['subtitle'];
    final selected = node.props['selected'] == true ? 'true' : 'false';
    return '''FlawlessListTile(
${innerPad}title: $title,
${subtitle is String ? '${innerPad}subtitle: ${_dartString(subtitle)},\n' : ''}${innerPad}selected: $selected,
${innerPad}onTap: () {},
$pad)''';
  }

  String _emitDialog(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final title =
        _dartString(node.props['title'] as String? ?? node.label ?? 'Dialog');
    final description = node.props['description'];
    final variant = node.props['variant'];
    final hasVariant = variant is String &&
        const {'dialog', 'bottomSheet', 'fullScreen'}.contains(variant);
    if (hasVariant) {
      imports.add('package:flawless_core/flawless_core.dart');
    }
    return '''FlawlessDialog(
${innerPad}title: $title,
${description is String ? '${innerPad}description: ${_dartString(description)},\n' : ''}${hasVariant ? '${innerPad}variant: FlawlessModalVariant.$variant,\n' : ''}${innerPad}content: $childExpr,
$pad)''';
  }

  String _emitToast(FlawlessIrNode node, {required Set<String> imports}) {
    imports.add('package:flawless_ui/flawless_ui.dart');
    final message = _dartString(
      node.props['message'] as String? ?? node.label ?? 'Notification',
    );
    final title = node.props['title'];
    final variant = node.props['variant'];
    final parts = <String>['message: $message'];
    if (title is String && title.isNotEmpty) {
      parts.add('title: ${_dartString(title)}');
    }
    if (variant is String &&
        const {'success', 'error', 'info', 'warning'}.contains(variant)) {
      imports.add('package:flawless_core/flawless_core.dart');
      parts.add('variant: FlawlessAlertVariant.$variant');
    }
    return 'FlawlessToast(${parts.join(', ')})';
  }

  String _emitThemeScope(
    FlawlessIrNode node, {
    required int indent,
    required Set<String> imports,
    required String childExpr,
  }) {
    final pad = ' ' * indent;
    final innerPad = ' ' * (indent + 2);
    final rawId = (node.props['designSystemId'] as String? ?? '').trim();

    if (rawId == 'glass') {
      imports
        ..add('package:flawless_theme/flawless_theme.dart')
        ..add('package:flawless_glass_theme/flawless_glass_theme.dart');
      return '''FlawlessAnimatedTheme(
${innerPad}designSystem: GlassDesignSystem(),
${innerPad}child: $childExpr,
$pad)''';
    }

    if (rawId == 'material3') {
      imports
        ..add('package:flawless_theme/flawless_theme.dart')
        ..add('package:flawless_material3_theme/flawless_material3_theme.dart');
      return '''FlawlessAnimatedTheme(
${innerPad}designSystem: Material3DesignSystem(),
${innerPad}child: $childExpr,
$pad)''';
    }

    final safeId = rawId.isEmpty
        ? 'custom'
        : rawId.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
    return '''/* Custom designSystemId: ${_sanitizeComment(rawId.isEmpty ? 'custom' : rawId)} */ KeyedSubtree(
${innerPad}key: const ValueKey<String>('theme_scope_$safeId'),
${innerPad}child: $childExpr,
$pad)''';
  }

  static const Set<String> _allowedTextStyles = {
    'displayLarge',
    'displayMedium',
    'displaySmall',
    'headlineLarge',
    'headlineMedium',
    'headlineSmall',
    'titleLarge',
    'titleMedium',
    'titleSmall',
    'bodyLarge',
    'bodyMedium',
    'bodySmall',
    'labelLarge',
    'labelMedium',
    'labelSmall',
  };

  static const Map<String, String> _semanticIconMap = {
    'notifications': 'Icons.notifications_rounded',
    'send': 'Icons.send_rounded',
    'visibility': 'Icons.visibility_rounded',
    'visibility_off': 'Icons.visibility_off_rounded',
    'chevron_right': 'Icons.chevron_right_rounded',
    'home': 'Icons.home_rounded',
    'search': 'Icons.search_rounded',
    'settings': 'Icons.settings_rounded',
    'person': 'Icons.person_rounded',
    'arrow_back': 'Icons.arrow_back_rounded',
    'more_horiz': 'Icons.more_horiz_rounded',
    'add': 'Icons.add_rounded',
    'check': 'Icons.check_rounded',
    'close': 'Icons.close_rounded',
    'favorite': 'Icons.favorite_rounded',
    'shopping_cart': 'Icons.shopping_cart_rounded',
    'flight': 'Icons.flight_rounded',
    'bolt': 'Icons.bolt_rounded',
    'lock': 'Icons.lock_rounded',
    'star': 'Icons.star_rounded',
    'credit_card': 'Icons.credit_card_rounded',
    'qr_code': 'Icons.qr_code_rounded',
  };

  String _emitSpringExpr(
    FlawlessIrMotionBinding? motion,
    Set<String> imports,
  ) {
    imports.add('package:flawless_core/flawless_core.dart');
    final preset = motion?.springPreset ?? 'snappy';
    if (preset == 'custom' && motion?.customSpring != null) {
      final s = motion!.customSpring!;
      return 'const FlawlessSpringSpec(mass: ${s.mass}, stiffness: ${s.stiffness}, damping: ${s.damping})';
    }
    final safePreset =
        flawlessIrSpringPresets.contains(preset) && preset != 'custom'
            ? preset
            : 'snappy';
    return 'FlawlessSpringSpec.$safePreset';
  }

  String _crossAxisAlignment(Object? raw) {
    return switch (raw) {
      'start' => 'CrossAxisAlignment.start',
      'end' => 'CrossAxisAlignment.end',
      'stretch' => 'CrossAxisAlignment.stretch',
      _ => 'CrossAxisAlignment.center',
    };
  }

  String _mainAxisAlignment(Object? raw) {
    return switch (raw) {
      'spaceBetween' => 'MainAxisAlignment.spaceBetween',
      'spaceAround' => 'MainAxisAlignment.spaceAround',
      'spaceEvenly' => 'MainAxisAlignment.spaceEvenly',
      'center' => 'MainAxisAlignment.center',
      'end' => 'MainAxisAlignment.end',
      _ => 'MainAxisAlignment.start',
    };
  }

  String _dartString(String value) {
    final escaped = value
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return "'$escaped'";
  }

  String _sanitizeComment(String value) {
    return value.replaceAll('*/', '* /').replaceAll('\n', ' ').trim();
  }

  String _toPascalCase(String input) {
    final segments = input
        .split(RegExp(r'[^a-zA-Z0-9]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (segments.isEmpty) return 'FlawlessScreen';
    final raw = segments.map(_capitalize).join();
    if (RegExp(r'^[0-9]').hasMatch(raw)) {
      return 'Flawless$raw';
    }
    return raw;
  }

  String _capitalize(String word) {
    if (word.isEmpty) return word;
    return word[0].toUpperCase() + word.substring(1);
  }
}
