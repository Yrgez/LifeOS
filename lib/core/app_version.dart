/// Версия сборки. Передаётся при сборке (`--dart-define`, см. `.github/workflows/ci.yml`):
/// версия — из `pubspec.yaml`, номер сборки — число коммитов (только растёт), коммит — откуда собрано.
/// У локального запуска без них — «сборка для разработки».
library;

import '../l10n/l10n.dart';

const String kAppVersion = String.fromEnvironment('CATENNA_VERSION');
const String kAppBuild = String.fromEnvironment('CATENNA_BUILD');
const String kAppCommit = String.fromEnvironment('CATENNA_COMMIT');

/// «1.1.0 (сборка 412) · 4b9e89e»; без данных сборки — «сборка для разработки».
String appVersionLabel({String version = kAppVersion, String build = kAppBuild, String commit = kAppCommit}) {
  if (version.isEmpty) return tr.buildDev;
  final c = commit.length > 7 ? commit.substring(0, 7) : commit;
  return [
    build.isEmpty ? version : tr.versionBuild(version, build),
    if (c.isNotEmpty) c,
  ].join(' · ');
}
