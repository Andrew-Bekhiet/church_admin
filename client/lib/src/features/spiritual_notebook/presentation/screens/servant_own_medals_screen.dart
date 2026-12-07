import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's own medals, «أوسمتي», opened from a medal push.
class ServantOwnMedalsScreen extends StatefulWidget {
  final String profileId;
  final String firstName;

  const ServantOwnMedalsScreen({
    required this.profileId,
    required this.firstName,
    super.key,
  });

  @override
  State<ServantOwnMedalsScreen> createState() => _ServantOwnMedalsScreenState();
}

class _ServantOwnMedalsScreenState extends State<ServantOwnMedalsScreen> {
  late final ServantOwnMedalsCubit _cubit = ServantOwnMedalsCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load(widget.profileId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServantOwnMedalsCubit, ServantOwnMedalsState>(
      bloc: _cubit,
      builder: (context, state) => switch (state) {
        ServantOwnMedalsLoaded(:final medals) => ServantMemberMedalsScreen(
          firstName: widget.firstName,
          medals: medals,
        ),
        ServantOwnMedalsLoading() => Scaffold(
          appBar: AppBar(title: const Text('أوسمتي')),
          body: const Center(
            key: ServantOwnMedalsScreenKeys.loading,
            child: CircularProgressIndicator(),
          ),
        ),
        ServantOwnMedalsLoadFailed(:final error) => Scaffold(
          appBar: AppBar(title: const Text('أوسمتي')),
          body: CoreStatusView(
            key: ServantOwnMedalsScreenKeys.loadFailed,
            icon: Symbols.error_outline,
            title: 'تعذر تحميل الأوسمة',
            subtitle: error.userMessage,
            actionLabel: 'إعادة المحاولة',
            onAction: () => unawaited(_cubit.load(widget.profileId)),
          ),
        ),
      },
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantOwnMedalsScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantOwnMedalsScreenKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantOwnMedalsScreenKeys, #loadFailed),
  );
}
