import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidDartIo extends ArchitectureRule {
  AvoidDartIo()
    : super(
        name: 'avoid_dart_io',
        description:
            'dart:io is imported by platform_io alone, so everything else '
            'builds and runs on every platform, the web included.',
        problem: "This imports 'dart:io'.",
        correction:
            "Use platform_io's FileSystemDatasource, ProcessDatasource, "
            'HostPlatformDatasource or BackgroundWorkDatasource, received '
            'through the constructor. What it lacks is added there.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidDartIo rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) => _reportDartIo(node);

  @override
  void visitExportDirective(ExportDirective node) => _reportDartIo(node);

  /// A conditional import's other choices count too: one is built.
  void _reportDartIo(NamespaceDirective node) {
    final library = context.libraryElement?.uri;
    final isPlatformIo =
        library != null &&
        library.isScheme('package') &&
        library.pathSegments.firstOrNull == 'platform_io';

    if (!context.isInLibDir || isPlatformIo) {
      return;
    }

    final uris = [
      node.uri,
      for (final configuration in node.configurations) configuration.uri,
    ];

    for (final uri in uris) {
      if (uri.stringValue == 'dart:io') {
        rule.reportAtNode(uri);
      }
    }
  }
}
