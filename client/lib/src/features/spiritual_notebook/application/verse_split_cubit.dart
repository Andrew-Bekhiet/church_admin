import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_choice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class VerseSplitCubit extends Cubit<VerseSplitState> {
  static const Duration _typingPause = Duration(milliseconds: 500);

  final CoreGroupRulesApi _api;
  Timer? _pause;

  VerseSplitCubit({CoreGroupRulesApi? api})
    : _api = api ?? globalProviderContainer.read(coreGroupRulesApiProvider),
      super(const VerseSplitNotAsked());

  void ask(SplitChoice? choice) {
    if (isClosed || choice == state.choice) return;
    _pause?.cancel();
    if (choice == null) return emit(const VerseSplitNotAsked());
    emit(VerseSplitAsking(choice));
    _pause = Timer(_typingPause, () => unawaited(_count(choice)));
  }

  void retry() {
    if (state case VerseSplitFailed(:final choice)) {
      emit(VerseSplitAsking(choice));
      unawaited(_count(choice));
    }
  }

  Future<void> _count(SplitChoice choice) async {
    final asking = state;
    VerseSplitState answered;
    try {
      answered = VerseSplitCounted(
        choice,
        await _api.getVerseSplit(
          book: choice.book,
          chapter: choice.chapter,
          perDay: choice.perDay,
          startDate: choice.startDate,
          weekdays: choice.weekdays,
        ),
      );
    } on CoreApiException catch (error) {
      answered = VerseSplitFailed(choice, error);
    }
    if (!isClosed && identical(state, asking)) emit(answered);
  }

  @override
  Future<void> close() {
    _pause?.cancel();

    return super.close();
  }
}
