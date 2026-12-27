import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/viewable_object_widget_config.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_card.dart';
import 'package:material_ui/material_ui.dart';

class ServiceHierarchyCard extends StatelessWidget {
  final Service service;
  final ViewableObjectWidgetConfig<Service>? config;

  const ServiceHierarchyCard({
    required this.service,
    required this.config,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ViewableObjectCard(
      service,
      title: Text(
        service.name,
        style: TextTheme.of(context).headlineMedium,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      config: config,
      size: null,
    );
  }
}
