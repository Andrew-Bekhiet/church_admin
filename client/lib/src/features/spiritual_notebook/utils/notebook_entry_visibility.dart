import 'package:church_admin/church_admin.dart';

extension NotebookEntryVisibility on SpiritualNotebookBootstrapState {
  /// Whether a way into «نوتتي» shows: only once the servant's profile has
  /// loaded with the notebook feature, so one whose notebook is off never
  /// lands on a page that cannot open.
  bool get offersNotebook => switch (this) {
    SpiritualNotebookBootstrapLoaded(:final profile) =>
      profile?.hasFeature(CoreFeature.notebook) ?? false,
    _ => false,
  };
}
