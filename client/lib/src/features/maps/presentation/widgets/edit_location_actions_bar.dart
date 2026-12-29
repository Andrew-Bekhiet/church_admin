import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditLocationActionsBar extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback onPickFromMapsLink;
  final Stream<Position?>? userLocation;
  final ValueChanged<Position> onUseCurrentLocation;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  const EditLocationActionsBar({
    required this.onPickFromMapsLink,
    required this.onUseCurrentLocation,
    this.userLocation,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).maps;
    final tonalButtonStyle = Theme.of(
      context,
    ).filledTonalButtonStyleWorkaround;

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 16, bottom: 8),
      child: Row(
        spacing: 8,
        children: [
          if (userLocation case final userLocation?)
            Expanded(
              child: StreamBuilder<Position?>(
                stream: userLocation,
                builder: (_, snapshot) {
                  final position = snapshot.data;

                  return FilledButton.tonalIcon(
                    key: EditLocationActionsBarKeys.fromCurrentLocation,
                    style: tonalButtonStyle,
                    onPressed: position == null
                        ? null
                        : () => onUseCurrentLocation(position),
                    icon: const Icon(Symbols.my_location),
                    label: Text(texts.locationActionsBar.fromCurrentLocation),
                  );
                },
              ),
            ),
          Expanded(
            child: FilledButton.tonalIcon(
              key: EditLocationActionsBarKeys.fromMapsLink,
              style: tonalButtonStyle,
              onPressed: onPickFromMapsLink,
              icon: const Icon(Symbols.link),
              label: Text(texts.locationActionsBar.fromMapsLink),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class EditLocationActionsBarKeys extends WidgetKeys {
  static const fromMapsLink = ValueKey((
    EditLocationActionsBarKeys,
    #fromMapsLink,
  ));
  static const fromCurrentLocation = ValueKey((
    EditLocationActionsBarKeys,
    #fromCurrentLocation,
  ));
}
