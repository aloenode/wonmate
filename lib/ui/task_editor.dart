import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'theme.dart';

class TaskEditor extends StatefulWidget {
  const TaskEditor({
    super.key,
    required this.controller,
    this.existing,
    this.initialStage,
  });
  final AppController controller;
  final PlannedTask? existing;
  final String? initialStage;
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  final _form = GlobalKey<FormState>();
  late TextEditingController _title, _note;
  late String _stage;
  DateTime? _date;
  bool _saving = false;
  String? _error;
  AppController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.existing?.title ?? '');
    _note = TextEditingController(text: widget.existing?.record.note ?? '');
    _date = widget.existing?.record.targetDate;
    _stage = widget.existing?.stage ?? widget.initialStage ?? c.profile.stage;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGuide = widget.existing?.guide != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null
              ? c.t('Add your own task', '내 할 일 추가')
              : c.t('Edit your plan', '내 계획 수정'),
        ),
      ),
      body: SafeArea(
        child: ContentWidth(
          width: 620,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isGuide
                        ? widget.existing!.guide!.title.read(c.locale)
                        : c.t(
                            'Something your school asked you to do?',
                            '학교에서 별도로 안내받은 일이 있나요?',
                          ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isGuide
                        ? c.t(
                            'Add a note or a date for your own plan. Official instructions stay unchanged.',
                            '메모와 개인 목표일을 기록하세요. 공식 안내 내용은 바뀌지 않습니다.',
                          )
                        : c.t(
                            'Keep it in your plan. Your own tasks are separate from official guides.',
                            '내 계획에 함께 기록하세요. 개인 작업은 공식 안내와 구분됩니다.',
                          ),
                    style: const TextStyle(color: Palette.muted),
                  ),
                  const SizedBox(height: 28),
                  if (!isGuide)
                    TextFormField(
                      key: const ValueKey('personal-title'),
                      controller: _title,
                      maxLength: 120,
                      maxLines: 2,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: c.t('Task name', '할 일 이름'),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? c.t('Give your task a name.', '할 일 이름을 입력하세요.')
                          : null,
                    ),
                  const SizedBox(height: 16),
                  if (!isGuide)
                    DropdownButtonFormField<String>(
                      initialValue: _stage,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: c.t('Journey stage', '여정 단계'),
                      ),
                      items: journeyStages
                          .map(
                            (v) => DropdownMenuItem(
                              value: v,
                              child: Text(c.stageLabel(v)),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _stage = v!),
                    ),
                  SectionHeading(
                    c.t('Your target date (optional)', '내 목표일 (선택)'),
                  ),
                  DateControl(
                    value: _date,
                    locale: c.locale,
                    label: c.t('Choose a date', '날짜 선택'),
                    clock: c.now,
                    onChanged: (v) => setState(() => _date = v),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c.t(
                      'A planning date you choose. Check official deadlines separately.',
                      '직접 정하는 계획일입니다. 공식 기한은 별도로 확인하세요.',
                    ),
                    style: const TextStyle(fontSize: 12, color: Palette.muted),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    key: const ValueKey('personal-note'),
                    controller: _note,
                    maxLines: 5,
                    maxLength: 4000,
                    decoration: InputDecoration(
                      labelText: c.t('Notes (optional)', '메모 (선택)'),
                      hintText: c.t(
                        'Next steps, a question to ask, or where to find the details',
                        '다음 행동, 물어볼 질문, 안내를 찾을 곳',
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    InfoNote(_error!, warning: true),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('save-personal-task'),
                      onPressed: _saving
                          ? null
                          : () async {
                              if (!_form.currentState!.validate()) return;
                              setState(() {
                                _saving = true;
                                _error = null;
                              });
                              final id = isGuide
                                  ? (await c.saveTaskDetails(
                                          widget.existing!.id,
                                          _note.text,
                                          _date,
                                        )
                                        ? widget.existing!.id
                                        : null)
                                  : await c.savePersonalTask(
                                      id: widget.existing?.id,
                                      title: _title.text,
                                      stage: _stage,
                                      note: _note.text,
                                      date: _date,
                                    );
                              if (!context.mounted) return;
                              if (id != null) {
                                Navigator.pop(context, id);
                              } else {
                                setState(() {
                                  _saving = false;
                                  _error = c.t(
                                    'Could not save. Your entries are still here.',
                                    '저장하지 못했습니다. 입력은 유지됩니다.',
                                  );
                                });
                              }
                            },
                      child: Text(
                        _saving
                            ? c.t('Saving…', '저장 중…')
                            : c.t('Save task', '할 일 저장'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
