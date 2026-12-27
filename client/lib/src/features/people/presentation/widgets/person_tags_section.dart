import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/people/domain/models/hobby.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/tag.dart';
import 'package:derived_colors/derived_colors.dart';
import 'package:material_ui/material_ui.dart';

class PersonTagsSection extends StatelessWidget {
  final Person person;

  const PersonTagsSection({required this.person, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).people;
    final labelSmall = Theme.of(context).textTheme.labelSmall;

    return Column(
      children: [
        ListTile(
          title: Text(texts.fields.hobbies),
          subtitle: Wrap(
            spacing: 3,
            children: [
              for (final hobby in person.hobbies ?? <Hobby>[])
                Chip(
                  side: BorderSide(
                    color:
                        hobby.color?.findInvert() ??
                        labelSmall?.color ??
                        ColorScheme.of(context).onSurface,
                  ),
                  label: Text(
                    hobby.name,
                    style: labelSmall?.copyWith(
                      color: hobby.color?.findInvert(),
                    ),
                  ),
                  color: WidgetStateProperty.all(hobby.color),
                ),
            ],
          ),
        ),
        ListTile(
          title: Text(texts.fields.tags),
          subtitle: Wrap(
            spacing: 3,
            children: [
              for (final tag in person.tags ?? <Tag>[])
                Chip(
                  side: BorderSide(
                    color:
                        tag.color?.findInvert() ??
                        labelSmall?.color ??
                        ColorScheme.of(context).onSurface,
                  ),
                  label: Text(
                    tag.name,
                    style: labelSmall?.copyWith(
                      color: tag.color?.findInvert(),
                    ),
                  ),
                  color: WidgetStateProperty.all(tag.color),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
