// Enforces one-way dependencies between workspace packages:
//
//   app  →  features  →  core
//
// Checks both pubspec.yaml dependencies and `package:` imports in lib/ and
// test/. Exits non-zero on any violation.
//
// Run from the repo root:  dart run tool/check_deps.dart
import 'dart:io';

import 'package:yaml/yaml.dart';

/// package name → (directory, local packages it may depend on).
const layers = <String, (String, Set<String>)>{
  'core': ('packages/core', {}),
  'features': ('packages/features', {'core'}),
  'nagabma': ('app', {'features', 'core'}),
};

void main() {
  final violations = <String>[];
  final local = layers.keys.toSet();

  for (final MapEntry(key: name, value: (dir, allowed)) in layers.entries) {
    final pubspec = loadYaml(File('$dir/pubspec.yaml').readAsStringSync()) as YamlMap;
    for (final section in ['dependencies', 'dev_dependencies']) {
      final deps = (pubspec[section] as YamlMap?)?.keys.cast<String>() ?? const [];
      for (final dep in deps.where(local.contains)) {
        if (!allowed.contains(dep)) {
          violations.add('$dir/pubspec.yaml: $name must not depend on $dep ($section)');
        }
      }
    }

    final importRe = RegExp(r'''^\s*(?:import|export)\s+['"]package:(\w+)/''', multiLine: true);
    for (final sub in ['lib', 'test']) {
      final d = Directory('$dir/$sub');
      if (!d.existsSync()) continue;
      for (final f in d.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
        for (final m in importRe.allMatches(f.readAsStringSync())) {
          final target = m.group(1)!;
          if (local.contains(target) && target != name && !allowed.contains(target)) {
            violations.add('${f.path}: $name must not import package:$target');
          }
        }
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('Dependency direction OK: app → features → core');
    return;
  }
  stderr.writeln('Dependency direction violations:');
  violations.forEach((v) => stderr.writeln('  $v'));
  exitCode = 1;
}
