import 'dart:async';

import 'package:church_admin/src/core/application/bloc/multi_bloc_observer.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/notifications_providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide MultiBlocObserver;
import 'package:riverpod/riverpod.dart';

class BlocObserverInit implements Initializer {
  const BlocObserverInit();

  @override
  Future<void> initialize(Ref ref) async {
    final multiBlocObserver = MultiBlocObserver();

    // Must be set before initializing any bloc
    Bloc.observer = multiBlocObserver;

    multiBlocObserver
      ..addObserver(ref.read(loggingBlocObserverProvider))
      ..addObserver(ref.read(analyticsBlocObserverProvider))
      ..addObserver(ref.read(userPreferencesServiceProvider))
      ..addObserver(ref.read(notificationsServiceProvider));
  }
}
