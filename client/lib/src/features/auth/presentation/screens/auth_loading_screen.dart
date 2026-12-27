import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/widgets/session_replay_unmask.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_bloc.dart';
import 'package:church_admin/src/features/auth/application/bloc/auth_state.dart';
import 'package:church_admin/src/features/auth/presentation/widgets/sign_out_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AuthLoadingScreen extends ConsumerWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SessionReplayUnmask(
      child: BlocBuilder<AuthBloc, AuthState>(
        bloc: ref.read(authBlocProvider),
        builder: (_, state) {
          if (state is AuthExceptionState) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('خطأ في تسجيل الدخول'),
                actions: const [SignOutButton()],
              ),
              body: Center(
                child: ErrorWidget.builder(
                  FlutterErrorDetails(
                    exception:
                        state.exception ?? Exception('Unknown Auth Exception'),
                    stack: state.stackTrace,
                    library: 'AuthLoadingScreen',
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              actions: const [SignOutButton()],
            ),
            body: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 15,
              children: [
                Center(child: CircularProgressIndicator()),
                Text('جاري التحميل...'),
              ],
            ),
          );
        },
      ),
    );
  }
}
