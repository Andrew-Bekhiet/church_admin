import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:material_ui/material_ui.dart';

class ServantComingSoonCard extends StatelessWidget {
  static const double _dimmedOpacity = 0.55;

  final String title;
  final Widget child;

  const ServantComingSoonCard({
    required this.title,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: ServantComingSoonCardKeys.self,
      container: true,
      enabled: false,
      excludeSemantics: true,
      label: Translations.of(context).notebook.tag
          .comingSoonSemantics(title: title),
      child: Stack(
        children: [
          AbsorbPointer(
            key: ServantComingSoonCardKeys.blocker,
            child: ExcludeFocus(
              child: Opacity(
                key: ServantComingSoonCardKeys.dimmedContent,
                opacity: _dimmedOpacity,
                child: child,
              ),
            ),
          ),
          // The same «قريبا» as the cards and tabs elsewhere.
          const PositionedDirectional(
            top: 12,
            end: 12,
            child: KeyedSubtree(
              key: ServantComingSoonCardKeys.pill,
              child: SpiritualNotebookTag.comingSoon(),
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class ServantComingSoonCardKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantComingSoonCardKeys, #self));
  static const Key blocker = ValueKey((ServantComingSoonCardKeys, #blocker));
  static const Key dimmedContent = ValueKey(
    (ServantComingSoonCardKeys, #dimmedContent),
  );
  static const Key pill = ValueKey((ServantComingSoonCardKeys, #pill));
}
