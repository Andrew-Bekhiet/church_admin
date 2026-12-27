import 'package:flutter/foundation.dart';
// expect_lint: layer_imports(core does not depend on features)
import 'package:church_admin_lints_fixtures/src/features/alpha/domain/alpha_model.dart';

class CoreReadsFeature {
  final AlphaModel model = AlphaModel();
  final Key key = UniqueKey();
}
