import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantAdminFeaturesScreen extends StatefulWidget {
  const ServantAdminFeaturesScreen({super.key});

  @override
  State<ServantAdminFeaturesScreen> createState() =>
      _ServantAdminFeaturesScreenState();
}

class _ServantAdminFeaturesScreenState
    extends State<ServantAdminFeaturesScreen> {
  late final ServantAdminFeaturesCubit _cubit = ServantAdminFeaturesCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('إدارة ميزات النوتة')),
        body:
            BlocConsumer<ServantAdminFeaturesCubit, ServantAdminFeaturesState>(
              listenWhen: (previous, current) =>
                  current.errorMessage != null &&
                  current.errorMessage != previous.errorMessage &&
                  current.table != null,
              listener: (context, state) {
                final error = state.errorMessage;
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                }
              },
              builder: (context, state) => AnimatedSwitcher(
                duration: switchDuration,
                switchInCurve: Easing.standard,
                switchOutCurve: Easing.standard,
                child: state.isForbidden
                    ? const CoreStatusView(
                        key: ServantAdminFeaturesScreenKeys.forbiddenState,
                        icon: Symbols.lock,
                        title: 'إدارة الميزات متاحة للأب الكاهن فقط',
                        subtitle: 'يمكن للأب الكاهن فقط فتح أو قفل ميزات النوتة للكنيسة والمراحل والفصول.',
                      )
                    : state.isLoading && state.table == null
                    ? const Center(
                        key: ValueKey('loading'),
                        child: CircularProgressIndicator(),
                      )
                    : state.errorMessage != null && state.table == null
                    ? CoreStatusView.retryableError(
                        key: ServantAdminFeaturesScreenKeys.errorState,
                        title: 'تعذر تحميل إعدادات الميزات',
                        message: state.errorMessage,
                        onRetry: () => unawaited(_cubit.load()),
                      )
                    : ServantAdminFeaturesContent(
                        key: const ValueKey('content'),
                        state: state,
                        onRefresh: _cubit.load,
                        onScopeSelected: _cubit.setScope,
                        onToggleFeature: (row, featureKey, enabled) =>
                            unawaited(
                              _cubit.toggleFeature(
                                row: row,
                                featureKey: featureKey,
                                enabled: enabled,
                              ),
                            ),
                        onUpdateMinStudyYear: (year) => unawaited(
                          _cubit.updateMinIndependentStudyYear(year),
                        ),
                      ),
              ),
            ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantAdminFeaturesScreenKeys extends WidgetKeys {
  static const Key forbiddenState = ValueKey(
    (ServantAdminFeaturesScreenKeys, #forbiddenState),
  );
  static const Key errorState = ValueKey(
    (ServantAdminFeaturesScreenKeys, #errorState),
  );
  static const Key toastBanner = ValueKey(
    (ServantAdminFeaturesScreenKeys, #toastBanner),
  );
  static const Key studyYearDropdown = ValueKey(
    (ServantAdminFeaturesScreenKeys, #studyYearDropdown),
  );

  static Key scopeChipFor(String scope) =>
      ValueKey((ServantAdminFeaturesScreenKeys, #scopeChipFor, scope));
  static Key rowCardFor(String scope, String ref) =>
      ValueKey((ServantAdminFeaturesScreenKeys, #rowCardFor, scope, ref));
  static Key featureToggleFor(String scope, String ref, String featureKey) =>
      ValueKey((
        ServantAdminFeaturesScreenKeys,
        #featureToggleFor,
        scope,
        ref,
        featureKey,
      ));
}
