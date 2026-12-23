import 'program_logo_assets.g.dart';

const _runtimeLogos = {
  'python': ProgramLogoAssets.pythonSvg,
  'pypy': ProgramLogoAssets.pythonSvg,
  'pip': ProgramLogoAssets.pythonSvg,
  'uvicorn': ProgramLogoAssets.pythonSvg,
  'gunicorn': ProgramLogoAssets.pythonSvg,
  'node': ProgramLogoAssets.nodejsSvg,
  'nodejs': ProgramLogoAssets.nodejsSvg,
  'npm': ProgramLogoAssets.npmSvg,
  'npm-cli.js': ProgramLogoAssets.npmSvg,
  'npx': ProgramLogoAssets.npmSvg,
  'yarn': ProgramLogoAssets.yarnSvg,
  'yarn.js': ProgramLogoAssets.yarnSvg,
  'pnpm': ProgramLogoAssets.pnpmSvg,
  'pnpm.cjs': ProgramLogoAssets.pnpmSvg,
  'deno': ProgramLogoAssets.denojsSvg,
  'bun': ProgramLogoAssets.bunSvg,
  'dart': ProgramLogoAssets.dartSvg,
  'dartvm': ProgramLogoAssets.dartSvg,
  'dartaotruntime': ProgramLogoAssets.dartSvg,
  'dartdev': ProgramLogoAssets.dartSvg,
  'flutter': ProgramLogoAssets.flutterSvg,
  'flutter_tester': ProgramLogoAssets.flutterSvg,
  'flutter_tools.snapshot': ProgramLogoAssets.flutterSvg,
  'java': ProgramLogoAssets.javaSvg,
  'javac': ProgramLogoAssets.javaSvg,
  'mvn': ProgramLogoAssets.javaSvg,
  'gradle': ProgramLogoAssets.gradleSvg,
  'kotlin': ProgramLogoAssets.kotlinSvg,
  'kotlinc': ProgramLogoAssets.kotlinSvg,
  'ruby': ProgramLogoAssets.rubySvg,
  'irb': ProgramLogoAssets.rubySvg,
  'puma': ProgramLogoAssets.rubySvg,
  'perl': ProgramLogoAssets.perlSvg,
  'php': ProgramLogoAssets.phpSvg,
  'php-fpm': ProgramLogoAssets.phpSvg,
  'lua': ProgramLogoAssets.luaSvg,
  'luajit': ProgramLogoAssets.luaSvg,
  'dotnet': ProgramLogoAssets.dotnetcoreSvg,
  'go': ProgramLogoAssets.goSvg,
  'gopls': ProgramLogoAssets.goSvg,
  'cargo': ProgramLogoAssets.rustSvg,
  'rustc': ProgramLogoAssets.rustSvg,
  'rust-analyzer': ProgramLogoAssets.rustSvg,
  'elixir': ProgramLogoAssets.elixirSvg,
  'erl': ProgramLogoAssets.erlangSvg,
  'beam.smp': ProgramLogoAssets.erlangSvg,
};

const _toolLogos = {
  'sh': ProgramLogoAssets.bashSvg,
  'bash': ProgramLogoAssets.bashSvg,
  'dash': ProgramLogoAssets.systemTerminalSvg,
  'zsh': ProgramLogoAssets.systemTerminalSvg,
  'fish': ProgramLogoAssets.systemTerminalSvg,
  'tmux': ProgramLogoAssets.systemTerminalSvg,
  'screen': ProgramLogoAssets.systemTerminalSvg,
  'git': ProgramLogoAssets.gitSvg,
  'docker': ProgramLogoAssets.dockerSvg,
  'dockerd': ProgramLogoAssets.dockerSvg,
  'docker-proxy': ProgramLogoAssets.dockerSvg,
  'containerd': ProgramLogoAssets.dockerSvg,
  'containerd-shim': ProgramLogoAssets.dockerSvg,
  'containerd-shim-runc-v': ProgramLogoAssets.dockerSvg,
  'podman': ProgramLogoAssets.podmanSvg,
  'conmon': ProgramLogoAssets.podmanSvg,
  'kubelet': ProgramLogoAssets.kubernetesSvg,
  'kubectl': ProgramLogoAssets.kubernetesSvg,
  'nginx': ProgramLogoAssets.nginxSvg,
  'apache': ProgramLogoAssets.apacheSvg,
  'httpd': ProgramLogoAssets.apacheSvg,
  'postgres': ProgramLogoAssets.postgresqlSvg,
  'postgresql': ProgramLogoAssets.postgresqlSvg,
  'psql': ProgramLogoAssets.postgresqlSvg,
  'mysql': ProgramLogoAssets.mysqlSvg,
  'mysqld': ProgramLogoAssets.mysqlSvg,
  'mariadb': ProgramLogoAssets.mariadbSvg,
  'mariadbd': ProgramLogoAssets.mariadbSvg,
  'redis': ProgramLogoAssets.redisSvg,
  'redis-server': ProgramLogoAssets.redisSvg,
  'redis-cli': ProgramLogoAssets.redisSvg,
  'mongod': ProgramLogoAssets.mongodbSvg,
  'mongos': ProgramLogoAssets.mongodbSvg,
  'rabbitmq-server': ProgramLogoAssets.rabbitmqSvg,
  'grafana': ProgramLogoAssets.grafanaSvg,
  'grafana-server': ProgramLogoAssets.grafanaSvg,
  'prometheus': ProgramLogoAssets.prometheusSvg,
  'vim': ProgramLogoAssets.vimSvg,
  'vi': ProgramLogoAssets.vimSvg,
  'nvim': ProgramLogoAssets.neovimSvg,
  'emacs': ProgramLogoAssets.emacsSvg,
  'gcc': ProgramLogoAssets.gccSvg,
  'g++': ProgramLogoAssets.gccSvg,
  'cc1': ProgramLogoAssets.gccSvg,
  'cc1plus': ProgramLogoAssets.gccSvg,
  'cmake': ProgramLogoAssets.cmakeSvg,
  'adb': ProgramLogoAssets.androidSvg,
  'emulator': ProgramLogoAssets.androidSvg,
  'caddy': ProgramLogoAssets.systemNetworkSvg,
  'agetty': ProgramLogoAssets.systemTerminalSvg,
  'amazon-ssm-agen': ProgramLogoAssets.systemSettingsSvg,
  'ssm-agent-worke': ProgramLogoAssets.systemSettingsSvg,
  'sshd-session': ProgramLogoAssets.systemKeySvg,
  'ssh': ProgramLogoAssets.systemKeySvg,
  'sshd': ProgramLogoAssets.systemKeySvg,
  'ssh-agent': ProgramLogoAssets.systemKeySvg,
};

const _systemLogos = {
  'gnome-keyring': ProgramLogoAssets.systemKeySvg,
  'gcr-': ProgramLogoAssets.systemKeySvg,
  'gpg-agent': ProgramLogoAssets.systemKeySvg,
  'polkit': ProgramLogoAssets.systemSecuritySvg,
  'apparmor': ProgramLogoAssets.systemSecuritySvg,
  'firewalld': ProgramLogoAssets.systemSecuritySvg,
  'ufw': ProgramLogoAssets.systemSecuritySvg,
  'fail2ban': ProgramLogoAssets.systemSecuritySvg,
  'pipewire': ProgramLogoAssets.systemAudioSvg,
  'wireplumber': ProgramLogoAssets.systemAudioSvg,
  'pulseaudio': ProgramLogoAssets.systemAudioSvg,
  'pactl': ProgramLogoAssets.systemAudioSvg,
  'alsa': ProgramLogoAssets.systemAudioSvg,
  'aseqdump': ProgramLogoAssets.systemAudioSvg,
  'rtkit': ProgramLogoAssets.systemAudioSvg,
  'bluetooth': ProgramLogoAssets.systemBluetoothSvg,
  'obex': ProgramLogoAssets.systemBluetoothSvg,
  'mpris-proxy': ProgramLogoAssets.systemBluetoothSvg,
  'networkmanager': ProgramLogoAssets.systemNetworkSvg,
  'networkd': ProgramLogoAssets.systemNetworkSvg,
  'nm-': ProgramLogoAssets.systemNetworkSvg,
  'systemd-network': ProgramLogoAssets.systemNetworkSvg,
  'systemd-resolve': ProgramLogoAssets.systemNetworkSvg,
  'wpa_supplicant': ProgramLogoAssets.systemNetworkSvg,
  'avahi': ProgramLogoAssets.systemNetworkSvg,
  'dnsmasq': ProgramLogoAssets.systemNetworkSvg,
  'dhc': ProgramLogoAssets.systemNetworkSvg,
  'modemmanager': ProgramLogoAssets.systemNetworkSvg,
  'openvpn': ProgramLogoAssets.systemNetworkSvg,
  'cups': ProgramLogoAssets.systemPrinterSvg,
  'gvfs': ProgramLogoAssets.systemDiskSvg,
  'udisks': ProgramLogoAssets.systemDiskSvg,
  'fusermount': ProgramLogoAssets.systemDiskSvg,
  'smartd': ProgramLogoAssets.systemDiskSvg,
  'smartmontools': ProgramLogoAssets.systemDiskSvg,
  'multipathd': ProgramLogoAssets.systemDiskSvg,
  'lvm': ProgramLogoAssets.systemDiskSvg,
  'nvidia': ProgramLogoAssets.systemGpuSvg,
  'switcheroo': ProgramLogoAssets.systemGpuSvg,
  'gpu-manager': ProgramLogoAssets.systemGpuSvg,
  'upower': ProgramLogoAssets.systemPowerSvg,
  'power-profiles': ProgramLogoAssets.systemPowerSvg,
  'thermald': ProgramLogoAssets.systemPowerSvg,
  'acpid': ProgramLogoAssets.systemPowerSvg,
  'cron': ProgramLogoAssets.systemClockSvg,
  'anacron': ProgramLogoAssets.systemClockSvg,
  'atd': ProgramLogoAssets.systemClockSvg,
  'chrony': ProgramLogoAssets.systemClockSvg,
  'systemd-timesync': ProgramLogoAssets.systemClockSvg,
  'rsyslog': ProgramLogoAssets.systemLogSvg,
  'systemd-journal': ProgramLogoAssets.systemLogSvg,
  'ibus': ProgramLogoAssets.systemInputSvg,
  'fcitx': ProgramLogoAssets.systemInputSvg,
  'snapd': ProgramLogoAssets.ubuntuSvg,
  'ubuntu': ProgramLogoAssets.ubuntuSvg,
  'unattended-upgr': ProgramLogoAssets.systemUpdateSvg,
  'update-notifier': ProgramLogoAssets.systemUpdateSvg,
  'packagekit': ProgramLogoAssets.systemUpdateSvg,
  'fwupd': ProgramLogoAssets.systemUpdateSvg,
  'apt': ProgramLogoAssets.systemUpdateSvg,
  'gnome-': ProgramLogoAssets.systemDesktopSvg,
  'gdm': ProgramLogoAssets.systemDesktopSvg,
  'gsd-': ProgramLogoAssets.systemDesktopSvg,
  'goa-': ProgramLogoAssets.systemDesktopSvg,
  'gjs': ProgramLogoAssets.systemDesktopSvg,
  'mutter': ProgramLogoAssets.systemDesktopSvg,
  'xdg-': ProgramLogoAssets.systemDesktopSvg,
  'xorg': ProgramLogoAssets.systemDesktopSvg,
  'xwayland': ProgramLogoAssets.systemDesktopSvg,
  'plasma': ProgramLogoAssets.systemDesktopSvg,
  'kwin': ProgramLogoAssets.systemDesktopSvg,
  'sddm': ProgramLogoAssets.systemDesktopSvg,
  'lightdm': ProgramLogoAssets.systemDesktopSvg,
  'evolution-': ProgramLogoAssets.systemDesktopSvg,
  'localsearch': ProgramLogoAssets.systemDesktopSvg,
  'tracker-': ProgramLogoAssets.systemDesktopSvg,
  'at-spi': ProgramLogoAssets.systemDesktopSvg,
  'systemd': ProgramLogoAssets.systemSettingsSvg,
  'sd-pam': ProgramLogoAssets.systemSettingsSvg,
  'init': ProgramLogoAssets.systemSettingsSvg,
  'dbus': ProgramLogoAssets.systemSettingsSvg,
  'dconf': ProgramLogoAssets.systemSettingsSvg,
  'accounts-daemon': ProgramLogoAssets.systemSettingsSvg,
  'colord': ProgramLogoAssets.systemSettingsSvg,
  'irqbalance': ProgramLogoAssets.systemSettingsSvg,
  'uuidd': ProgramLogoAssets.systemSettingsSvg,
};

class ProgramLogoFormat {
  const ProgramLogoFormat();

  String? logoOf(String programName) {
    final program = programNameOf(programName);

    return _runtimeLogos[program] ??
        _toolLogos[program] ??
        _systemLogoOf(program);
  }

  bool isRuntime(String programName) {
    return _runtimeLogos.containsKey(programNameOf(programName));
  }

  String? runtimeLogoOf(Iterable<String> programNames) {
    for (final programName in programNames) {
      final logo = _runtimeLogos[programNameOf(programName)];

      if (logo != null) {
        return logo;
      }
    }

    return null;
  }

  String? systemLogoOf(Iterable<String> programNames) {
    for (final programName in programNames) {
      final program = programNameOf(programName);
      final logo = _toolLogos[program] ?? _systemLogoOf(program);

      if (logo != null) {
        return logo;
      }
    }

    return null;
  }

  String get kernelLogo => ProgramLogoAssets.linuxSvg;

  String programNameOf(String processName) {
    return processName
        .toLowerCase()
        .replaceFirst(RegExp('^[-(]+'), '')
        .replaceFirst(RegExp(r'[:)]+$'), '')
        .replaceFirst(RegExp(r'-?\d[\d.]*$'), '');
  }

  String? _systemLogoOf(String program) {
    for (final systemLogo in _systemLogos.entries) {
      if (program.startsWith(systemLogo.key)) {
        return systemLogo.value;
      }
    }

    return null;
  }
}
