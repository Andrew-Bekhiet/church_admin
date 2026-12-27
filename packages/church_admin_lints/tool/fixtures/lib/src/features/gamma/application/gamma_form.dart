import 'package:church_admin_lints_fixtures/src/core/form_controllers.dart';

class Gamma {
  final String name;
  final String? color;

  const Gamma({required this.name, this.color});
}

abstract class GammaObjectForm extends AdvancedFormController {
  final photo = AdvancedFieldController('');
  final name = AdvancedFieldController('');

  Gamma toObject();
}

class GammaForm extends GammaObjectForm {
  final color = AdvancedFieldController<String?>(null);

  GammaForm() {
    registerFields([photo, name, color]);
  }

  @override
  Gamma toObject() => Gamma(name: name.fieldValue, color: color.fieldValue);
}

class ForgetfulGammaForm extends GammaObjectForm {
  final color = AdvancedFieldController<String?>(null);
  // expect_lint: copy_every_form_field(shade)
  final shade = AdvancedFieldController<String?>(null);

  ForgetfulGammaForm() {
    // expect_lint: copy_every_form_field(color)
    registerFields([photo, name, color]);
  }

  @override
  Gamma toObject() => Gamma(name: name.fieldValue);
}
