enum PlatformValue {
  android,
  ios,
  web,
  windows,
  macos,
  linux;

  bool get isAndroid => this == android;
  bool get isIOS => this == ios;
  bool get isWeb => this == web;
  bool get isWindows => this == windows;
  bool get isMacOS => this == macos;
  bool get isLinux => this == linux;

  bool get isDesktop => isLinux || isMacOS || isWindows;
  bool get isDesktopOrWeb => isDesktop || isWeb;
}
