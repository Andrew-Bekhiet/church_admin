import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingScreen extends StatelessWidget {
  final String meetingId;
  final Meeting? meeting;

  const ViewMeetingScreen({required this.meetingId, this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ViewMeetingCubit(meetingId: meetingId, meeting: meeting),
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الاجتماع')),
        body: BlocBuilder<ViewMeetingCubit, ViewMeetingState>(
          builder: (context, state) => switch (state) {
            ViewMeetingLoading() => const Center(
              child: CircularProgressIndicator(
                key: ViewMeetingScreenKeys.loading,
              ),
            ),

            ViewMeetingShown(:final meeting) => ViewMeetingDetails(
              meeting: meeting,
            ),

            ViewMeetingNotFound() => const Center(
              child: Text(
                'لم يتم العثور على الاجتماع',
                key: ViewMeetingScreenKeys.notFound,
              ),
            ),

            ViewMeetingLoadFailed() => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const Text('تعذر تحميل الاجتماع'),
                  FilledButton(
                    key: ViewMeetingScreenKeys.retryButton,
                    onPressed: context.read<ViewMeetingCubit>().retry,
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}

abstract final class ViewMeetingScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ViewMeetingScreenKeys, #loading));
  static const Key notFound = ValueKey((ViewMeetingScreenKeys, #notFound));
  static const Key retryButton = ValueKey((
    ViewMeetingScreenKeys,
    #retryButton,
  ));
}
