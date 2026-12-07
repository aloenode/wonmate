import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'theme.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({
    super.key,
    required this.controller,
    required this.stage,
    required this.onStage,
    required this.openTask,
    required this.addTask,
  });
  final AppController controller;
  final String stage;
  final ValueChanged<String> onStage;
  final void Function(PlannedTask) openTask;
  final VoidCallback addTask;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final tasks = c.tasks.where((t) => t.stage == stage).toList();
    final pending = tasks
        .where(
          (t) =>
              t.record.status != TaskStatus.done &&
              t.record.status != TaskStatus.skipped,
        )
        .toList();
    final done = tasks
        .where((t) => t.record.status == TaskStatus.done)
        .toList();
    final skipped = tasks
        .where((t) => t.record.status == TaskStatus.skipped)
        .toList();
    Widget row(PlannedTask t) => Column(
      children: [
        TaskRow(task: t, controller: c, onTap: () => openTask(t)),
        const Divider(),
      ],
    );
    return ContentWidth(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  c.t('Your plan', '내 계획'),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              IconButton(
                key: const ValueKey('add-task'),
                tooltip: c.t('Add your own task', '내 할 일 추가'),
                icon: const Icon(Icons.add, size: 26),
                onPressed: addTask,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            c.t(
              'Keep your place. Take one useful step at a time.',
              '하던 일을 이어서, 필요한 일부터 하나씩.',
            ),
            style: const TextStyle(color: Palette.muted),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: journeyStages
                .map(
                  (s) => ChoiceChip(
                    key: ValueKey('plan-stage-$s'),
                    label: Text(c.stageLabel(s)),
                    selected: stage == s,
                    selectedColor: Palette.mint,
                    showCheckmark: false,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 6,
                    ),
                    onSelected: (_) => onStage(s),
                  ),
                )
                .toList(),
          ),
          SectionHeading(c.stageLabel(stage)),
          if (pending.isEmpty)
            EmptyMessage(
              title: c.t('Nothing waiting here.', '남은 일이 없어요.'),
              body: c.t(
                'Review completed items below, or add a task from your school.',
                '아래 완료 기록을 다시 확인하거나 학교에서 안내받은 일을 추가하세요.',
              ),
              action: OutlinedButton.icon(
                onPressed: addTask,
                icon: const Icon(Icons.add, size: 18),
                label: Text(c.t('Add a task', '할 일 추가')),
              ),
            ),
          ...pending.map(row),
          if (done.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: ExpansionTile(
                key: PageStorageKey('completed-$stage'),
                tilePadding: EdgeInsets.zero,
                title: Text(
                  c.t(
                    'Marked done (${done.length})',
                    '완료로 표시 (${done.length})',
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  c.t(
                    'Your record, not an authority’s approval',
                    '내 기록이며 기관 승인과는 다릅니다.',
                  ),
                  style: const TextStyle(fontSize: 12),
                ),
                children: done.map(row).toList(),
              ),
            ),
          if (skipped.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ExpansionTile(
                key: PageStorageKey('skipped-$stage'),
                tilePadding: EdgeInsets.zero,
                title: Text(
                  c.t(
                    'Not needed (${skipped.length})',
                    '필요하지 않음 (${skipped.length})',
                  ),
                  style: const TextStyle(fontSize: 14, color: Palette.muted),
                ),
                children: skipped.map(row).toList(),
              ),
            ),
          const SizedBox(height: 28),
          InfoNote(
            c.t(
              'These are general preparation tasks. Your university or office may ask for more. Add their instructions as your own task.',
              '일반적인 준비 안내입니다. 학교·기관의 추가 안내는 내 할 일로 기록하세요.',
            ),
          ),
        ],
      ),
    );
  }
}
