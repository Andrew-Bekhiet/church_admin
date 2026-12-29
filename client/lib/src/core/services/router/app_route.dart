import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/services/router/exit_aware_route.dart';
import 'package:church_admin/src/core/services/router/route_guard_inputs.dart';
import 'package:church_admin/src/core/services/router/route_not_found_exception.dart';
import 'package:church_admin/src/core/utils/date_time_extensions.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/advanced_query.dart';
import 'package:church_admin/src/features/advanced_search/presentation/screens/advanced_search_screen.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/record_attendance_screen.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/domain/models/auth_user.dart';
import 'package:church_admin/src/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:church_admin/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:church_admin/src/features/auth/presentation/screens/unapproved_user_screen.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/presentation/screens/meetings_analysis_screen.dart';
import 'package:church_admin/src/features/data_analysis/presentation/screens/person_analysis_screen.dart';
import 'package:church_admin/src/features/data_analysis/presentation/screens/user_analysis_screen.dart';
import 'package:church_admin/src/features/data_export/presentation/screens/export_entities_selection_screen.dart';
import 'package:church_admin/src/features/download_app/presentation/views/download_app_screen.dart';
import 'package:church_admin/src/features/families/domain/family_edit/family_edit_intent.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/families/presentation/screens/edit_family/edit_family_screen.dart';
import 'package:church_admin/src/features/families/presentation/screens/view_object_details/view_family.dart';
import 'package:church_admin/src/features/home/presentation/screens/home_screen.dart';
import 'package:church_admin/src/features/local_auth/presentation/screens/biometrics_auth_screen.dart';
import 'package:church_admin/src/features/maps/presentation/screens/visits_map_screen.dart';
import 'package:church_admin/src/features/meetings/domain/class_edit/class_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/group_edit/group_edit_intent.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/service_edit/service_edit_intent.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/edit_class/edit_class_screen.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/edit_group/edit_group_screen.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/edit_service/edit_service_screen.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_meeting_screen.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_class.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_group.dart';
import 'package:church_admin/src/features/meetings/presentation/screens/view_object_details/view_service.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_screen.dart';
import 'package:church_admin/src/features/people/presentation/screens/view_object_details/view_person.dart';
import 'package:church_admin/src/features/places/domain/area_edit/area_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/places/domain/models/store.dart';
import 'package:church_admin/src/features/places/domain/models/street.dart';
import 'package:church_admin/src/features/places/domain/store_edit/store_edit_intent.dart';
import 'package:church_admin/src/features/places/domain/street_edit/street_edit_intent.dart';
import 'package:church_admin/src/features/places/presentation/screens/edit_area/edit_area_screen.dart';
import 'package:church_admin/src/features/places/presentation/screens/edit_store/edit_store_screen.dart';
import 'package:church_admin/src/features/places/presentation/screens/edit_street/edit_street_screen.dart';
import 'package:church_admin/src/features/places/presentation/screens/view_object_details/view_area.dart';
import 'package:church_admin/src/features/places/presentation/screens/view_object_details/view_store.dart';
import 'package:church_admin/src/features/places/presentation/screens/view_object_details/view_street.dart';
import 'package:church_admin/src/features/settings/presentation/screens/settings_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_leaderboard_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_rules_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/core_session_gate.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_items_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/person_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_account_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_class_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_leaderboard_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_library_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_lookup_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/under_maintenance/presentation/screens/under_maintenance_screen.dart';
import 'package:church_admin/src/features/update_user_data/presentation/screens/update_user_spirit_data_screen.dart';
import 'package:church_admin/src/features/updates/presentation/screens/force_update_screen.dart';
import 'package:church_admin/src/features/updates/presentation/screens/outdated_feature_screen.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/screens/edit_user_screen.dart';
import 'package:church_admin/src/features/user_management/presentation/screens/manage_users_screen.dart';
import 'package:church_admin/src/features/user_management/presentation/screens/view_user.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

part 'package:church_admin/src/core/services/router/home_child_route.dart';
part 'package:church_admin/src/core/services/router/not_found_route.dart';
part 'package:church_admin/src/features/advanced_search/presentation/navigation/advanced_search_route.dart';
part 'package:church_admin/src/features/attendance/presentation/navigation/record_attendance_route.dart';
part 'package:church_admin/src/features/auth/presentation/navigation/email_verification_route.dart';
part 'package:church_admin/src/features/auth/presentation/navigation/forgot_password_route.dart';
part 'package:church_admin/src/features/auth/presentation/navigation/login_route.dart';
part 'package:church_admin/src/features/auth/presentation/navigation/unapproved_user_route.dart';
part 'package:church_admin/src/features/data_analysis/presentation/navigation/meetings_analysis_route.dart';
part 'package:church_admin/src/features/data_analysis/presentation/navigation/person_analysis_route.dart';
part 'package:church_admin/src/features/data_analysis/presentation/navigation/user_analysis_route.dart';
part 'package:church_admin/src/features/data_export/presentation/navigation/export_entities_selection_route.dart';
part 'package:church_admin/src/features/download_app/presentation/navigation/download_app_route.dart';
part 'package:church_admin/src/features/families/presentation/navigation/edit_family_route.dart';
part 'package:church_admin/src/features/families/presentation/navigation/view_family_route.dart';
part 'package:church_admin/src/features/home/presentation/navigation/home_screen_route.dart';
part 'package:church_admin/src/features/home/presentation/navigation/home_screen_web_route.dart';
part 'package:church_admin/src/features/home/presentation/navigation/my_account_route.dart';
part 'package:church_admin/src/features/local_auth/presentation/navigation/biometrics_auth_route.dart';
part 'package:church_admin/src/features/maps/presentation/navigation/visits_map_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/edit_class_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/edit_group_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/edit_service_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/view_class_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/view_group_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/view_meeting_route.dart';
part 'package:church_admin/src/features/meetings/presentation/navigation/view_service_route.dart';
part 'package:church_admin/src/features/people/presentation/navigation/edit_person_route.dart';
part 'package:church_admin/src/features/people/presentation/navigation/view_person_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/edit_area_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/edit_store_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/edit_street_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/view_area_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/view_store_route.dart';
part 'package:church_admin/src/features/places/presentation/navigation/view_street_route.dart';
part 'package:church_admin/src/features/settings/presentation/navigation/settings_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/answer_question_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/cohort_answers_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/cohort_rules_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/group_rule_editor_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/group_rule_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/own_answers_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/own_items_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/person_answers_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_account_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_class_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_leaderboard_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_library_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_member_lookup_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_member_medals_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_member_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_member_rule_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_notebook_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_own_medals_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_own_rule_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/servant_requests_route.dart';
part 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/standing_questions_route.dart';
part 'package:church_admin/src/features/under_maintenance/presentation/navigation/under_maintenance_route.dart';
part 'package:church_admin/src/features/update_user_data/presentation/navigation/update_user_spirit_data_route.dart';
part 'package:church_admin/src/features/updates/presentation/navigation/force_update_route.dart';
part 'package:church_admin/src/features/updates/presentation/navigation/outdated_feature_route.dart';
part 'package:church_admin/src/features/user_management/presentation/navigation/edit_user_route.dart';
part 'package:church_admin/src/features/user_management/presentation/navigation/manage_users_route.dart';
part 'package:church_admin/src/features/user_management/presentation/navigation/view_user_route.dart';

sealed class AppRoute extends KaiselRoute {
  static AppRoute get home =>
      kIsWeb ? const HomeScreenWebRoute() : const HomeScreenRoute();

  String get path;

  @override
  String get routeName => path;

  List<AppRoute> get breadcrumbs => [this];

  Json get analyticsProperties => const {};

  const AppRoute();

  Widget build(BuildContext context);

  AppRoute? redirect(RouteGuardInputs _) => null;

  Future<void> push(BuildContext context) =>
      context.router<AppRoute>().push(this);

  Future<T?> pushForResult<T>(BuildContext context) =>
      context.router<AppRoute>().pushForResult<T>(this);

  Future<void> pushReplacement(BuildContext context) =>
      context.router<AppRoute>().replaceTop(this);
}
