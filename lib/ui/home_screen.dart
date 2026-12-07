import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.openTask,
    required this.openPlan,
    required this.openGuides,
  });
  final AppController controller;
  final void Function(PlannedTask) openTask;
  final void Function(String) openPlan;
  final VoidCallback openGuides;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final pending = c.nextTasks;
    final next = pending.isEmpty ? null : pending.first;
    return ContentWidth(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Text(
            c.stageLabel(c.profile.stage),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Palette.green,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            c.t('Your next step.', '다음 할 일을, 차근차근.'),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          Text(
            c.t(
              'A little clarity for your life in Korea.',
              '한국 생활에 필요한 일을 하나씩 준비하세요.',
            ),
            style: const TextStyle(color: Palette.muted),
          ),
          const SizedBox(height: 27),
          Row(
            children: [
              Expanded(
                child: Text(
                  c.t('Whole journey', '전체 여정'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                c.t(
                  '${c.completed} of ${c.active.length} done',
                  '${c.active.length}개 중 ${c.completed}개 완료',
                ),
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label: c.t('Tasks marked done by you', '내가 완료로 표시한 작업'),
            value: '${c.completed}/${c.active.length}',
            child: LinearProgressIndicator(
              value: c.progress,
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: Palette.line,
              color: Palette.green,
            ),
          ),
          const SizedBox(height: 26),
          if (next != null)
            Material(
              color: Palette.ink,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                key: const ValueKey('next-task'),
                onTap: () => openTask(next),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              c.t('Start here', '여기부터 시작해요'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Palette.mint,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.north_east,
                            size: 20,
                            color: Palette.mint,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        next.title,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        next.guide?.summary.read(c.locale) ??
                            c.t(
                              'An item you added to your plan.',
                              '내 계획에 직접 추가한 일입니다.',
                            ),
                        style: const TextStyle(
                          color: Color(0xFFD1DFD8),
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Icon(
                            next.record.targetDate == null
                                ? Icons.format_list_numbered
                                : Icons.calendar_today_outlined,
                            size: 15,
                            color: Palette.mint,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              next.record.targetDate == null
                                  ? c.t('See what to prepare', '준비사항 확인하기')
                                  : '${c.t('Your target', '내 목표일')} · ${c.dateLabel(next.record.targetDate!)}',
                              style: const TextStyle(
                                color: Palette.mint,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            EmptyMessage(
              title: c.t('Your current plan is clear.', '지금 계획을 모두 정리했어요.'),
              body: c.t(
                'You can revisit any task or add something your school asks for.',
                '필요한 일을 다시 확인하거나 학교에서 안내받은 일을 추가할 수 있어요.',
              ),
              action: OutlinedButton(
                onPressed: () => openPlan(c.profile.stage),
                child: Text(c.t('Review my plan', '내 계획 살펴보기')),
              ),
            ),
          if (pending.length > 1) ...[
            SectionHeading(
              c.t('Also in your plan', '이어서 준비할 일'),
              action: TextButton(
                onPressed: () => openPlan(c.profile.stage),
                child: Text(c.t('View all', '전체 보기')),
              ),
            ),
            for (final task in pending.skip(1).take(2)) ...[
              TaskRow(task: task, controller: c, onTap: () => openTask(task)),
              const Divider(),
            ],
          ],
          SectionHeading(c.t('Your journey', '내 여정')),
          for (final stage in journeyStages)
            _JourneyRow(
              controller: c,
              stage: stage,
              onTap: () => openPlan(stage),
            ),
          SectionHeading(c.t('Your schedule', '내 일정')),
          if (c.scheduled.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                c.t(
                  'No target dates yet. Add a date inside a task when you know your plan.',
                  '아직 정한 목표일이 없어요. 계획이 정해지면 각 할 일에 날짜를 넣어 주세요.',
                ),
                style: const TextStyle(color: Palette.muted, fontSize: 14),
              ),
            ),
          for (final task in c.scheduled.take(3))
            TaskRow(task: task, controller: c, onTap: () => openTask(task)),
          const SizedBox(height: 16),
          InfoNote(
            c.t(
              'Official sources, in plain language. Confirm requirements with your school or the relevant office.',
              '공식 자료를 쉽게 정리했습니다. 내 상황의 요구사항은 학교·해당 기관에 확인하세요.',
            ),
            action: TextButton(
              onPressed: openGuides,
              child: Text(c.t('Browse the guides', '안내 둘러보기')),
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyRow extends StatelessWidget {
  const _JourneyRow({
    required this.controller,
    required this.stage,
    required this.onTap,
  });
  final AppController controller;
  final String stage;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    final tasks = c.active.where((t) => t.stage == stage).toList();
    final complete = tasks
        .where((t) => t.record.status == TaskStatus.done)
        .length;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            children: [
              Container(
                width: 27,
                height: 27,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: stage == c.profile.stage
                      ? Palette.green
                      : Palette.mint,
                ),
                child: Text(
                  '${journeyStages.indexOf(stage) + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: stage == c.profile.stage
                        ? Colors.white
                        : Palette.green,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  c.stageLabel(stage),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$complete/${tasks.length}',
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right, size: 18, color: Palette.muted),
            ],
          ),
        ),
      ),
    );
  }
}
