import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/services_hierarchy_list.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class ServiceHierarchyClasses extends StatelessWidget {
  final Service service;
  final double animationValue;
  final StudyYearBuilder? studyYearBuilder;
  final ClassBuilder? classBuilder;

  const ServiceHierarchyClasses({
    required this.animationValue,
    required this.service,
    this.studyYearBuilder,
    this.classBuilder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final MapEntry(key: (studyYear, studyYearTo), value: classes)
            in service.classes
                    ?.groupListsBy((c) => (c.studyYear, c.studyYearToOrder))
                    .entries ??
                <(StudyYear?, int?), List<Class>>{}.entries)
          if (studyYear != null && classes.length > 1)
            Padding(
              padding: EdgeInsets.only(right: animationValue * 20),
              child:
                  studyYearBuilder?.call(
                    context,
                    service: service,
                    studyYear: studyYear,
                  ) ??
                  Card.outlined(
                    color: ColorScheme.of(context).secondaryContainer,
                    child: ExpansionTile(
                      key: PageStorageKey((studyYear, studyYearTo)),
                      title: SessionReplayUnmask(
                        child: Text(
                          classes.first.studyYearRangeName ?? studyYear.name,
                          key: ServiceHierarchyClassesKeys.studyYearTitleFor(
                            studyYear,
                            studyYearTo,
                          ),
                        ),
                      ),
                      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                      maintainState: true,
                      children: [
                        for (final c in classes)
                          Padding(
                            padding: EdgeInsets.only(
                              right: animationValue * 20,
                            ),
                            child:
                                classBuilder?.call(
                                  context,
                                  studyYear: studyYear,
                                  service: service,
                                  $class: c,
                                ) ??
                                ViewableObjectWidget(
                                  c,
                                  photo: ImageObjectWidget(
                                    c,
                                    circleCrop: false,
                                  ),
                                  forceShowSecondLine: false,
                                  wrapInCard: false,
                                  isDense: true,
                                ),
                          ),
                      ],
                    ),
                  ),
            )
          else
            for (final class$ in classes)
              Padding(
                padding: EdgeInsets.only(right: animationValue * 20),
                child:
                    classBuilder?.call(
                      context,
                      service: service,
                      studyYear: studyYear,
                      $class: class$,
                    ) ??
                    ViewableObjectWidget(
                      class$,
                      photo: ImageObjectWidget(class$, circleCrop: false),
                      forceShowSecondLine: false,
                      wrapInCard: false,
                    ),
              ),
      ],
    );
  }
}

abstract final class ServiceHierarchyClassesKeys extends WidgetKeys {
  static Key studyYearTitleFor(StudyYear studyYear, int? studyYearTo) =>
      ValueKey((
        ServiceHierarchyClassesKeys,
        #studyYearTitleFor,
        studyYear.order,
        studyYearTo,
      ));
}
