import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  final AndroidDeviceInfo? androidDeviceInfo;
  final IosDeviceInfo? iosDeviceInfo;
  final WebBrowserInfo? webBrowserInfo;
  final LinuxDeviceInfo? linuxDeviceInfo;
  final MacOsDeviceInfo? macOSDeviceInfo;
  final WindowsDeviceInfo? windowsDeviceInfo;

  const DeviceInfoService({
    required this.androidDeviceInfo,
    required this.iosDeviceInfo,
    required this.webBrowserInfo,
    required this.linuxDeviceInfo,
    required this.macOSDeviceInfo,
    required this.windowsDeviceInfo,
  });
}
