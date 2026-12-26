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

            ViewMeetingLoadFailed() => LoadFailedView(
              message: 'تعذر تحميل الاجتماع',
              onRetry: context.read<ViewMeetingCubit>().retry,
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
}
