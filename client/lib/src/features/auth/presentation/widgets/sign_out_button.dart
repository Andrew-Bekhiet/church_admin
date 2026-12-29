import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_event.dart';
import 'package:church_admin/src/features/auth/domain/models/sign_out_source.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () =>
          AuthBloc.I.add(const SignOut(SignOutSource.signOutButton)),
      icon: const Icon(Symbols.logout),
      label: const Text('تسجيل الخروج'),
    );
  }
}
