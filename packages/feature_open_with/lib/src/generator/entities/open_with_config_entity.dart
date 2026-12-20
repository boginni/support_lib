import 'open_with_folders_entity.dart';
import 'open_with_type_entity.dart';

class OpenWithConfigEntity {
  const OpenWithConfigEntity({
    required this.appId,
    required this.appName,
    required this.executable,
    required this.assets,
    required this.types,
    required this.windowsProgId,
    this.assetsPackage,
    this.description = '',
    this.appIcon,
    this.linuxCategories = const [],
    this.linuxKeywords = const [],
    this.folders,
    this.macosInfoPlist = 'macos/Runner/Info.plist',
    this.macosIcons = 'macos/Runner/FileIcons',
    this.macosProject = 'macos/Runner.xcodeproj/project.pbxproj',
  });

  /// The Linux application id (its .desktop file, its icons' prefix) and the
  /// Windows single-instance mutex.
  final String appId;
  final String appName;

  /// The binary's name, without `.exe`.
  final String executable;
  final String description;

  /// The folder the bundled part is written to, inside [assetsPackage] or
  /// else the app, with a folder of its own per type with an icon. The
  /// generator lists them all under that pubspec's `flutter: assets:`.
  final String assets;

  /// A package the app depends on by path that holds the bundled part, as
  /// the app's assets package; none for the app itself.
  final String? assetsPackage;
  final List<OpenWithTypeEntity> types;

  /// The ProgIDs' first part, `<windows_prog_id>.<type's prog_id>`.
  final String windowsProgId;

  /// A PNG for the Linux menu entry, relative to the project.
  final String? appIcon;
  final List<String> linuxCategories;
  final List<String> linuxKeywords;
  final OpenWithFoldersEntity? folders;
  final String macosInfoPlist;
  final String macosIcons;
  final String macosProject;

  /// Where the bundled part is in the app's `flutter_assets`, the folder
  /// `ScriptOpenWithRegistration` is given.
  String get bundledAssets =>
      assetsPackage == null ? assets : 'packages/$assetsPackage/$assets';

  Iterable<OpenWithTypeEntity> get typesWithIcons =>
      types.where((type) => type.icon != null);
}
