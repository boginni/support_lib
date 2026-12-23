import 'package:feature_program_logos/feature_program_logos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const logos = ProgramLogoFormat();

  test(
    'given process names with versions and decorations '
    'when their logos are found '
    'then each gets its runtime, tool or part of the system',
    () {
      expect(logos.logoOf('python3.14'), ProgramLogoAssets.pythonSvg);
      expect(logos.logoOf('-bash'), ProgramLogoAssets.bashSvg);
      expect(logos.logoOf('caddy'), ProgramLogoAssets.systemNetworkSvg);
      expect(
        logos.logoOf('gnome-keyring-daemon'),
        ProgramLogoAssets.systemKeySvg,
      );
      expect(logos.logoOf('gnome-shell'), ProgramLogoAssets.systemDesktopSvg);
      expect(logos.logoOf('node'), ProgramLogoAssets.nodejsSvg);
      expect(logos.logoOf('postgres'), ProgramLogoAssets.postgresqlSvg);
      expect(logos.logoOf('sshd-session'), ProgramLogoAssets.systemKeySvg);
      expect(
        logos.logoOf('systemd-resolve'),
        ProgramLogoAssets.systemNetworkSvg,
      );
      expect(logos.logoOf('systemd-journal'), ProgramLogoAssets.systemLogSvg);
      expect(logos.logoOf('(sd-pam)'), ProgramLogoAssets.systemSettingsSvg);
      expect(logos.logoOf('snapd'), ProgramLogoAssets.ubuntuSvg);
      expect(logos.logoOf('my_own_server'), isNull);
      expect(logos.isRuntime('node'), isTrue);
    },
  );
}
