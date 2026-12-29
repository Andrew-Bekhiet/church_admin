import 'dart:async';

import 'package:church_admin/src/core/application/bloc/multi_bloc_observer.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/initialization/data/repos/initializer.dart';
import 'package:church_admin/src/features/notifications/application/notifications_service.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide MultiBlocObserver;

class BlocObserverInit implements Initializer {
  const BlocObserverInit();

  @override
  Future<void> initialize() async {
    final multiBlocObserver = MultiBlocObserver();

    // Must be set before initializing any bloc
    Bloc.observer = multiBlocObserver;

    multiBlocObserver
      ..addObserver(globalProviderContainer.read(loggingBlocObserverProvider))
      ..addObserver(globalProviderContainer.read(analyticsBlocObserverProvider))
      ..addObserver(UserPreferencesService.I)
      ..addObserver(NotificationsService.I);
  }
}
