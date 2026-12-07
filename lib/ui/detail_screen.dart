import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'profile_screen.dart';
import 'task_editor.dart';
import 'theme.dart';

typedef LinkOpener = Future<bool> Function(Uri uri);

class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.controller,
    required this.task,
    required this.openLink,
  });
  final AppController controller;
  final PlannedTask task;
  final LinkOpener openLink;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final c = controller;
      final guide = task.guide;
      final personal = c.state.personalTasks
          .where((p) => p.id == task.id)
          .firstOrNull;
      final title =
          guide?.title.read(c.locale) ?? personal?.title ?? task.title;
      final record = c.state.record(task.id);
      final applicable = guide?.appliesTo(c.profile) ?? true;
      final current = PlannedTask(
        id: task.id,
        stage: guide?.stage ?? personal?.stage ?? task.stage,
        title: title,
        record: record,
        guide: guide,
        personal: personal,
      );
      Future<void> changeStatus(TaskStatus status) async {
        final old = record.status;
        final ok = await c.setStatus(task.id, status);
        if (!context.mounted) return;
        showFeedback(
          context,
          ok
              ? c.t('Plan updated', '계획을 수정했습니다.')
              : c.t(
                  'Could not save. Your plan is unchanged.',
                  '저장하지 못했습니다. 기존 계획은 유지됩니다.',
                ),
          action: ok
              ? SnackBarAction(
                  label: c.t('Undo', '취소'),
                  onPressed: () => c.setStatus(task.id, old),
                )
              : null,
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: Text(c.t('Task details', '할 일 상세')),
          actions: [
            if (personal != null)
              IconButton(
                tooltip: c.t('Delete your task', '내 할 일 삭제'),
                icon: const Icon(Icons.delete_outline),
                onPressed: c.busy
                    ? null
                    : () async {
                        final confirmed = await confirmAction(
                          context,
                          title: c.t('Delete this task?', '이 할 일을 삭제할까요?'),
                          body: c.t(
                            'Its notes, date and completion record will be removed.',
                            '이 할 일의 메모, 날짜, 완료 기록도 함께 삭제됩니다.',
                          ),
                          confirm: c.t('Delete task', '삭제'),
                          cancel: c.t('Keep task', '유지'),
                        );
                        if (!confirmed || !context.mounted) return;
                        final ok = await c.deletePersonalTask(task.id);
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.pop(context);
                        } else {
                          showFeedback(
                            context,
                            c.t(
                              'Could not delete. Please try again.',
                              '삭제하지 못했습니다. 다시 시도하세요.',
                            ),
                          );
                        }
                      },
              ),
          ],
        ),
        body: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
            children: [
              Text(
                c.stageLabel(current.stage),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Palette.green,
                ),
              ),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              if (guide != null) ...[
                const SizedBox(height: 14),
                Text(
                  guide.summary.read(c.locale),
                  style: const TextStyle(color: Palette.muted, fontSize: 16),
                ),
              ],
              const SizedBox(height: 22),
              if (!applicable) ...[
                InfoNote(
                  c.t(
                    'This guide is outside your current programme or stay length. You can still read it. Update your details if your situation changes.',
                    '현재 과정·체류기간에 해당하지 않는 안내입니다. 읽어볼 수 있으며 상황이 바뀌면 내 정보를 수정하세요.',
                  ),
                  warning: true,
                  action: TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProfileScreen(controller: c, editing: true),
                      ),
                    ),
                    child: Text(c.t('Edit your details', '내 상황 수정')),
                  ),
                ),
                const SizedBox(height: 18),
              ] else if (guide?.needsApplicabilityCheck(c.profile) ??
                  false) ...[
                InfoNote(
                  c.t(
                    'Some details are not set yet. Check that this guidance applies to you before acting.',
                    '아직 미정인 정보가 있습니다. 실제 행동 전에 본인에게 적용되는지 확인하세요.',
                  ),
                  warning: true,
                ),
                const SizedBox(height: 18),
              ],
              if (guide != null) ...[
                if (guide.needsSchoolCheck)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Text(
                      c.t(
                        'Confirm the requirements with your school or the relevant office.',
                        '학교·해당 기관에 요구사항을 확인하세요.',
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Palette.green,
                      ),
                    ),
                  ),
                const Divider(),
                SectionHeading(c.t('What to have ready', '준비할 것')),
                for (final item in guide.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Icon(
                            Icons.circle,
                            size: 5,
                            color: Palette.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(item.read(c.locale))),
                      ],
                    ),
                  ),
                SectionHeading(c.t('How to go about it', '진행 순서')),
                for (var i = 0; i < guide.steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Palette.mint,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Palette.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(guide.steps[i].read(c.locale))),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                InfoNote(guide.caution.read(c.locale), warning: true),
                SectionHeading(
                  c.t('When can I mark this done?', '어떤 상태에서 완료로 표시하나요?'),
                ),
                Text(guide.completion.read(c.locale)),
                const SizedBox(height: 10),
                Text(
                  c.t(
                    'You record this yourself. It does not confirm an authority’s approval.',
                    '본인이 실제 행동을 기록합니다. 기관의 승인을 확인하는 기능은 아닙니다.',
                  ),
                  style: const TextStyle(fontSize: 12, color: Palette.muted),
                ),
              ] else
                InfoNote(
                  c.t(
                    'A task you added. Use the instructions you received from your school or office.',
                    '직접 추가한 일입니다. 학교·기관에서 실제 안내받은 내용을 참고하세요.',
                  ),
                ),
              SectionHeading(
                c.t('Your plan for this task', '이 할 일의 내 계획'),
                action: TextButton.icon(
                  key: const ValueKey('edit-task'),
                  onPressed: c.busy
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute<String>(
                            builder: (_) =>
                                TaskEditor(controller: c, existing: current),
                          ),
                        ),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(c.t('Edit', '수정')),
                ),
              ),
              _DetailLine(
                label: c.t('Status', '상태'),
                value: c.statusLabel(record.status),
              ),
              _DetailLine(
                label: c.t('Your target', '내 목표일'),
                value: record.targetDate == null
                    ? c.t('No date set', '미지정')
                    : c.dateLabel(record.targetDate!),
              ),
              const SizedBox(height: 12),
              if (record.note.isNotEmpty)
                SelectableText(record.note)
              else
                Text(
                  c.t(
                    'No notes yet. Add what you need to remember.',
                    '아직 메모가 없습니다. 기억할 내용을 기록해 두세요.',
                  ),
                  style: const TextStyle(color: Palette.muted, fontSize: 14),
                ),
              if (record.completedAt != null) ...[
                const SizedBox(height: 14),
                Text(
                  '${c.t('Marked done', '완료로 표시한 날')} · ${c.dateLabel(record.completedAt!)}',
                  style: const TextStyle(fontSize: 12, color: Palette.green),
                ),
              ],
              if (guide != null) ...[
                const SizedBox(height: 28),
                const Divider(),
                SectionHeading(
                  c.t('Check the official information', '공식 자료 확인'),
                ),
                Text(
                  guide.source.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  guide.source.publisher,
                  style: const TextStyle(fontSize: 12, color: Palette.muted),
                ),
                const SizedBox(height: 6),
                Text(
                  '${c.t('Reviewed', '확인일')} ${c.dateLabel(guide.source.checkedAt)}',
                  style: const TextStyle(fontSize: 12, color: Palette.muted),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  key: const ValueKey('official-source'),
                  onPressed: () async {
                    bool ok;
                    try {
                      ok = await openLink(guide.source.url);
                    } catch (_) {
                      ok = false;
                    }
                    if (!context.mounted || ok) return;
                    showFeedback(
                      context,
                      c.t(
                        'Could not open the website. Check your connection or copy the link.',
                        '사이트를 열지 못했습니다. 연결을 확인하거나 링크를 복사하세요.',
                      ),
                      action: SnackBarAction(
                        label: c.t('Copy link', '링크 복사'),
                        onPressed: () => copyText(
                          context,
                          guide.source.url.toString(),
                          c.t('Link copied', '링크를 복사했습니다.'),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.open_in_new, size: 17),
                  label: Text(c.t('Open official guidance', '공식 안내 열기')),
                ),
                const SizedBox(height: 14),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    c.t('Need to ask an office?', '기관에 물어보고 싶나요?'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SelectableText(
                        '안녕하세요. ${guide.title.ko} 관련해서 제 상황에 필요한 서류와 절차를 확인하고 싶습니다.',
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => copyText(
                          context,
                          '안녕하세요. ${guide.title.ko} 관련해서 제 상황에 필요한 서류와 절차를 확인하고 싶습니다.',
                          c.t('Korean question copied', '한국어 질문을 복사했습니다.'),
                        ),
                        icon: const Icon(Icons.copy_outlined, size: 16),
                        label: Text(c.t('Copy Korean question', '한국어 질문 복사')),
                      ),
                    ),
                  ],
                ),
              ],
              if (applicable &&
                  record.status != TaskStatus.done &&
                  record.status != TaskStatus.skipped) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (record.status == TaskStatus.todo)
                      OutlinedButton(
                        onPressed: c.busy
                            ? null
                            : () => changeStatus(TaskStatus.doing),
                        child: Text(c.t('Mark in progress', '진행 중으로 표시')),
                      ),
                    TextButton(
                      onPressed: c.busy
                          ? null
                          : () => changeStatus(TaskStatus.skipped),
                      child: Text(
                        c.t('I don’t need this task', '내게 필요하지 않은 일'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        bottomNavigationBar: applicable
            ? SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  decoration: const BoxDecoration(
                    color: Palette.paper,
                    border: Border(top: BorderSide(color: Palette.line)),
                  ),
                  child: ContentWidth(
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('task-primary'),
                        onPressed: c.busy
                            ? null
                            : () => changeStatus(
                                record.status == TaskStatus.done ||
                                        record.status == TaskStatus.skipped
                                    ? TaskStatus.todo
                                    : TaskStatus.done,
                              ),
                        icon: Icon(
                          record.status == TaskStatus.done ||
                                  record.status == TaskStatus.skipped
                              ? Icons.replay
                              : Icons.check_rounded,
                          size: 20,
                        ),
                        label: Text(
                          c.busy
                              ? c.t('Saving…', '저장 중…')
                              : record.status == TaskStatus.done
                              ? c.t('Reopen task', '다시 준비하기')
                              : record.status == TaskStatus.skipped
                              ? c.t('Add back to my plan', '내 계획에 다시 넣기')
                              : c.t('Mark as done', '완료로 표시'),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : null,
      );
    },
  );
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Palette.muted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
