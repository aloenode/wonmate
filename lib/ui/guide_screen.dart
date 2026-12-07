import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'theme.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.controller,
    required this.openTask,
  });
  final AppController controller;
  final void Function(PlannedTask) openTask;
  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  final _query = TextEditingController();
  String? _stage;
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final result = c.guides
        .where(
          (g) =>
              (_stage == null || g.stage == _stage) && g.matches(_query.text),
        )
        .toList();
    return ContentWidth(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Text(
            c.t('A clearer way through.', '어렵게 느껴질 때, 안내부터.'),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          Text(
            c.t(
              'Plain-language guides, linked to official information.',
              '공식 자료와 연결된 쉬운 안내를 찾아보세요.',
            ),
            style: const TextStyle(color: Palette.muted),
          ),
          const SizedBox(height: 25),
          TextField(
            key: const ValueKey('guide-search'),
            controller: _query,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: c.t('Search visa, housing, health…', '비자, 주거, 보험 검색…'),
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: c.t('Clear search', '검색 지우기'),
                      onPressed: () {
                        _query.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(c.t('All guides', '전체 안내')),
                selected: _stage == null,
                showCheckmark: false,
                selectedColor: Palette.mint,
                onSelected: (_) => setState(() => _stage = null),
              ),
              ...journeyStages.map(
                (s) => ChoiceChip(
                  label: Text(c.stageLabel(s)),
                  selected: _stage == s,
                  showCheckmark: false,
                  selectedColor: Palette.mint,
                  onSelected: (_) => setState(() => _stage = s),
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            c.t('${result.length} guides', '${result.length}개 안내'),
            style: const TextStyle(fontSize: 12, color: Palette.muted),
          ),
          if (result.isEmpty)
            EmptyMessage(
              icon: Icons.search_off_outlined,
              title: c.t('No matching guides yet.', '일치하는 안내가 없어요.'),
              body: c.t(
                'Try a shorter term in English or Korean, or clear the stage filter.',
                '짧은 한국어·영어 단어로 찾거나 단계 필터를 해제해 보세요.',
              ),
              action: OutlinedButton(
                onPressed: () {
                  _query.clear();
                  setState(() => _stage = null);
                },
                child: Text(c.t('Show all guides', '전체 안내 보기')),
              ),
            ),
          for (final guide in result) ...[
            TaskRow(
              task: PlannedTask(
                id: guide.id,
                stage: guide.stage,
                title: guide.title.read(c.locale),
                record: c.state.record(guide.id),
                guide: guide,
              ),
              controller: c,
              onTap: () => widget.openTask(
                PlannedTask(
                  id: guide.id,
                  stage: guide.stage,
                  title: guide.title.read(c.locale),
                  record: c.state.record(guide.id),
                  guide: guide,
                ),
              ),
            ),
            const Divider(),
          ],
          const SizedBox(height: 28),
          InfoNote(
            c.t(
              'These guides are saved on your device. Opening an official website needs an internet connection. School-specific rules still need checking.',
              '안내는 기기에 저장되어 있습니다. 공식 사이트는 인터넷 연결이 필요하며 학교별 조건은 따로 확인해야 합니다.',
            ),
          ),
        ],
      ),
    );
  }
}
