import 'package:church_admin/src/core/providers.dart';
import 'package:flutter_riverpod/misc.dart';

/// The app under test, which runs in the same isolate as the journey.
abstract final class RunningApp {
  static T read<T>(ProviderListenable<T> provider) =>
      globalProviderContainer.read(provider);
}
