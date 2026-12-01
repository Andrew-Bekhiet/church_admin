import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantAccountScreen extends StatefulWidget {
  const ServantAccountScreen({super.key});

  @override
  State<ServantAccountScreen> createState() => _ServantAccountScreenState();
}

class _ServantAccountScreenState extends State<ServantAccountScreen> {
  late final ServantAccountCubit _cubit = ServantAccountCubit(
    notebookApi: globalProviderContainer.read(coreNotebookApiProvider),
  );

  String? _loadedProfileId;

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return BlocProvider.value(
      value: _cubit,
      child:
          BlocBuilder<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            builder: (context, bootstrap) {
              final profile = bootstrap.profile;
              if (profile == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (_loadedProfileId != profile.id) {
                _loadedProfileId = profile.id;
                unawaited(_cubit.load(profile.id));
              }

              return BlocBuilder<ServantAccountCubit, ServantAccountState>(
                builder: (context, state) {
                  final inboxItems = state.inbox?.items ?? const <InboxItem>[];

                  return RefreshIndicator(
                    onRefresh: () => _cubit.load(profile.id),
                    child: ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        12,
                        16,
                        24,
                      ),
                      children: [
                        Row(
                          spacing: 12,
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: colorScheme.primaryContainer,
                              foregroundColor: colorScheme.onPrimaryContainer,
                              child: Text(
                                profile.displayName.isEmpty
                                    ? 'خ'
                                    : profile.displayName.substring(0, 1),
                                style: textTheme.titleLarge,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.displayName,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'حساب خادم في النوتة الروحية',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Card.outlined(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 8,
                              children: [
                                Text(
                                  'افتح نوتتي في تطبيق المخدوم',
                                  style: textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'لو عندك تطبيق المخدوم (كولي أمر)، تقدر تفتح نوتتك كخادم هناك بكود صالح ١٠ دقائق.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                if (state.claimCode case final code?)
                                  ListTile(
                                    contentPadding: EdgeInsetsDirectional.zero,
                                    title: SelectableText(
                                      code.code,
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Symbols.content_copy),
                                      onPressed: () async {
                                        await Clipboard.setData(
                                          ClipboardData(text: code.code),
                                        );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              const SnackBar(
                                                content: Text('تم نسخ الكود'),
                                              ),
                                            );
                                      },
                                    ),
                                  )
                                else
                                  FilledButton.tonal(
                                    onPressed: () => unawaited(
                                      _cubit.generateClaimCode(profile.id),
                                    ),
                                    child: const Text('اعرض كود الربط'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'مين بيتابعني',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (state.followers.isEmpty)
                          Card.outlined(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(14),
                              child: Text(
                                'مفيش حد بيتابع نوتتك حالياً.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else
                          Card.outlined(
                            child: Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < state.followers.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  ListTile(
                                    leading: const Icon(Symbols.visibility),
                                    title: Text(state.followers[i].name),
                                    subtitle: Text(
                                      _roleLabel(state.followers[i].role),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          'الإشعارات (${state.inbox?.unreadCount ?? 0} غير مقروء)',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (inboxItems.isEmpty)
                          Card.outlined(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(14),
                              child: Text(
                                'مفيش إشعارات دلوقتي.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          )
                        else
                          Card.outlined(
                            child: Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < inboxItems.take(10).length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  ListTile(
                                    leading: Icon(
                                      inboxItems[i].isRead
                                          ? Symbols.notifications
                                          : Symbols.notifications_active,
                                      color: inboxItems[i].isRead
                                          ? colorScheme.onSurfaceVariant
                                          : ServantThemeColors.primary,
                                    ),
                                    title: Text(inboxItems[i].title),
                                    subtitle: Text(inboxItems[i].body),
                                    onTap: () => unawaited(
                                      _cubit.markInboxRead(
                                        profile.id,
                                        inboxItems[i],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        if (state.prefs.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'إعدادات التنبيهات',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card.outlined(
                            child: Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < state.prefs.length;
                                  i++
                                ) ...[
                                  if (i > 0) const Divider(height: 1),
                                  SwitchListTile(
                                    title: Text(state.prefs[i].kind),
                                    subtitle: state.prefs[i].time != null
                                        ? Text('الساعة ${state.prefs[i].time}')
                                        : null,
                                    value: state.prefs[i].enabled,
                                    onChanged: (enabled) => unawaited(
                                      _cubit.togglePref(
                                        profile.id,
                                        state.prefs[i],
                                        enabled,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          ),
    );
  }

  String _roleLabel(String role) => switch (role) {
    'priest' => 'الأب الكاهن',
    'service_leader' => 'أمين الخدمة',
    _ => 'خادم',
  };

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
