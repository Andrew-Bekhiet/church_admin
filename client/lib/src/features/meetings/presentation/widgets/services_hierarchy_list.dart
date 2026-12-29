import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/meetings/domain/models/class.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_card.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_tile.dart';
import 'package:material_ui/material_ui.dart';

class ServicesHierarchyList extends StatefulWidget {
  final bool showClasses;
  final bool showGroups;

  final ServiceTrailingBuilder? serviceTrailingBuilder;

  final StudyYearBuilder? studyYearBuilder;

  final GroupBuilder? groupBuilder;

  final ClassBuilder? classBuilder;

  final ViewableObjectListController<Service> listController;
  final ViewableObjectListType? type;

  const ServicesHierarchyList({
    required this.listController,
    this.showClasses = true,
    this.showGroups = true,
    this.serviceTrailingBuilder,
    this.studyYearBuilder,
    this.classBuilder,
    this.groupBuilder,
    this.type,
    super.key,
  }) : assert(showClasses || showGroups);

  @override
  State<ServicesHierarchyList> createState() => _ServicesHierarchyListState();
}

class _ServicesHierarchyListState extends State<ServicesHierarchyList>
    with TickerProviderStateMixin {
  final _animationControllers = <Object, AnimationController>{};

  @override
  Widget build(BuildContext context) {
    final listType = widget.type ?? ViewableObjectListType.list;

    return ViewableObjectList<Service>(
      type: listType,
      addSeparator: false,
      itemsExpandable: true,
      objectsController: widget.listController,
      itemBuilder:
          listType == ViewableObjectListType.grid ||
              listType == ViewableObjectListType.grid3
          ? (
              _,
              service,
              config,
            ) => ServiceHierarchyCard(service: service, config: config)
          : (
              _,
              service,
              config,
            ) => ServiceHierarchyTile(
              service: service,
              config: config,
              controllers: _animationControllers,
              vsync: this,
              showClasses: widget.showClasses,
              showGroups: widget.showGroups,
              serviceTrailingBuilder: widget.serviceTrailingBuilder,
              classBuilder: widget.classBuilder,
              studyYearBuilder: widget.studyYearBuilder,
              groupBuilder: widget.groupBuilder,
            ),
    );
  }

  @override
  void dispose() {
    for (final c in _animationControllers.values) {
      c.dispose();
    }

    super.dispose();
  }
}

typedef ServiceTrailingBuilder = Widget Function(
  BuildContext,
  Service, {
  void Function(Service)? onLongPress,
  void Function(Service)? onTap,
  Widget? trailing,
});

typedef StudyYearBuilder = Widget Function(
  BuildContext, {
  required Service service,
  required StudyYear studyYear,
});

typedef GroupBuilder = Widget Function(
  BuildContext, {
  required Service service,
  required Group group,
});

typedef ClassBuilder = Widget Function(
  BuildContext, {
  required Service service,
  required Class $class,
  required StudyYear? studyYear,
});
