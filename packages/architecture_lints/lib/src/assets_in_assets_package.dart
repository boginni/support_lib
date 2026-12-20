import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'source_location.dart';

/// The analyzer's plugins see only Dart files, so what pubspec.yaml lists is
/// reported on the package's entry file: `lib/main.dart`, or its barrel.
class AssetsInAssetsPackage extends ArchitectureRule {
  AssetsInAssetsPackage()
    : super(
        name: 'assets_in_assets_package',
        description:
            "Only an assets package (its name ending in '_assets', as "
            'app_assets) lists assets in its pubspec.yaml.',
        problem:
            "{0}'s pubspec.yaml lists assets under flutter: assets: "
            '({1}).',
        correction:
            'Move them into the assets package (packages/app_assets/assets/), '
            'list them in its pubspec.yaml, and use them by its paths '
            "('packages/app_assets/…').",
      );

  static const assetsPackageSuffix = '_assets';

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AssetsInAssetsPackage rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final root = context.package?.root;

    if (root == null || context.isInLibDir == false) {
      return;
    }

    final pubspec = root.getFile('pubspec.yaml');

    if (pubspec.exists == false) {
      return;
    }

    final lines = pubspec.readAsStringSync().split('\n');
    final name = _packageName(lines);
    final folder = root.path.replaceAll(r'\', '/');
    final isEntryFile =
        context.path == '$folder/lib/main.dart' ||
        context.path == '$folder/lib/$name.dart';

    if (isEntryFile == false ||
        name.endsWith(AssetsInAssetsPackage.assetsPackageSuffix)) {
      return;
    }

    final assets = _listedAssets(lines);

    if (assets.isNotEmpty) {
      rule.reportAtNode(
        node.directives.firstOrNull ?? node.declarations.firstOrNull,
        arguments: [name, assets.join(', ')],
      );
    }
  }

  String _packageName(List<String> lines) {
    final nameLine = lines.firstWhere(
      (line) => line.startsWith('name:'),
      orElse: () => 'name:',
    );

    return nameLine.substring('name:'.length).trim();
  }

  /// The entries under `flutter:`'s `assets:`, read line by line: the
  /// plugin has no YAML parser of its own.
  List<String> _listedAssets(List<String> lines) {
    final flutterLine = lines.indexWhere(
      (line) => line.trimRight() == 'flutter:',
    );

    if (flutterLine < 0) {
      return [];
    }

    final assets = <String>[];
    var inAssets = false;
    var assetsIndent = 0;

    for (final line in lines.skip(flutterLine + 1)) {
      final trimmed = line.trim();
      final indent = line.length - line.trimLeft().length;
      final isContent = trimmed.isNotEmpty && trimmed.startsWith('#') == false;

      if (isContent && indent == 0) {
        break;
      }

      if (RegExp(r'^\s+assets:\s*$').hasMatch(line)) {
        inAssets = true;
        assetsIndent = indent;
        continue;
      }

      if (inAssets && isContent && trimmed.startsWith('- ')) {
        assets.add(trimmed.substring(2).trim());
        continue;
      }

      if (isContent && indent <= assetsIndent) {
        inAssets = false;
      }
    }

    return assets;
  }
}
