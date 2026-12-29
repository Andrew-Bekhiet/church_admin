import 'dart:math' as math;

import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/image_object_widget.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_classes.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/service_hierarchy_groups.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/services_hierarchy_list.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ServiceHierarchyTile extends StatelessWidget {
  final Service service;
  final ViewableObjectWidgetConfig<Service>? config;
  final Map<Object, AnimationController> controllers;
  final TickerProvider vsync;
  final bool showClasses;
  final bool showGroups;
  final ServiceTrailingBuilder? serviceTrailingBuilder;
  final ClassBuilder? classBuilder;
  final StudyYearBuilder? studyYearBuilder;
  final GroupBuilder? groupBuilder;

  const ServiceHierarchyTile({
    required this.service,
    required this.config,
    required this.controllers,
    required this.vsync,
    required this.showClasses,
    required this.showGroups,
    this.serviceTrailingBuilder,
    this.classBuilder,
    this.studyYearBuilder,
    this.groupBuilder,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final topController = controllers[service] ??= AnimationController(
      duration: const Duration(milliseconds: 225),
      vsync: vsync,
    );

    return AnimatedBuilder(
      animation: topController.drive(
        Tween(begin: 0, end: 1).chain(
          CurveTween(curve: Curves.easeIn),
        ),
      ),
      builder: (context, _) => Card.filled(
        elevation: topController.value * 3,
        child: ExpansionTile(
          key: PageStorageKey(service),
          leading: ImageObjectWidget(
            service,
            circleCrop: false,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: topController.value * math.pi,
                child: const Icon(Symbols.expand_more),
              ),
              if (serviceTrailingBuilder case final serviceTrailingBuilder?)
                serviceTrailingBuilder(
                  context,
                  service,
                  onLongPress: config?.onLongPress,
                  onTap: config?.onTap,
                  trailing: config?.trailing,
                ),
            ],
          ),
          onExpansionChanged: (expanded) async {
            if (expanded) {
              await topController.forward();
            } else {
              await topController.animateBack(0);
            }
          },
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          maintainState: true,
          title: GestureDetector(
            onLongPress: switch (config?.onLongPress) {
              final onLongPress? => () => onLongPress(service),
              null => null,
            },
            child: SessionReplayUnmask(
              child: Text(
                service.name,
                key: ServiceHierarchyTileKeys.titleFor(service.id),
              ),
            ),
          ),
          children: [
            if (showClasses)
              ServiceHierarchyClasses(
                service: service,
                animationValue: topController.value,
                classBuilder: classBuilder,
                studyYearBuilder: studyYearBuilder,
              ),
            if (service case Service(:final studyYearFrom?, :final studyYearTo?)
                when showClasses &&
                    showGroups &&
                    studyYearTo.order - studyYearFrom.order >= 1 &&
                    (service.groups?.isNotEmpty ?? false))
              const Divider(),
            if (showGroups)
              ServiceHierarchyGroups(
                service: service,
                animationValue: topController.value,
                groupBuilder: groupBuilder,
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServiceHierarchyTileKeys extends WidgetKeys {
  static Key titleFor(String serviceId) =>
      ValueKey((ServiceHierarchyTileKeys, #titleFor, serviceId));
}
