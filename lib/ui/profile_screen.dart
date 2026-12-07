import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'core.dart';
import 'theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.editing = false,
  });
  final AppController controller;
  final bool editing;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _locale, _type, _stay;
  String? _stage;
  late TextEditingController _university;
  DateTime? _arrival;
  bool _saving = false;
  String? _error;
  String w(String en, String ko) => _locale == 'ko' ? ko : en;
  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _locale = p.locale;
    _type = p.studentType;
    _stay = p.stayLength;
    _stage = widget.editing ? p.stage : null;
    _arrival = p.arrivalDate;
    _university = TextEditingController(text: p.university);
  }

  @override
  void dispose() {
    _university.dispose();
    super.dispose();
  }

  String typeLabel(String value) => switch (value) {
    'degree' => w('Degree programme', '학위 과정'),
    'exchange' => w('Exchange programme', '교환 과정'),
    'language' => w('Language programme', '어학 과정'),
    _ => w('Not sure yet', '아직 미정'),
  };
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: widget.editing ? Text(w('Your details', '내 상황')) : const Brand(),
      automaticallyImplyLeading: widget.editing,
    ),
    body: SafeArea(
      child: ContentWidth(
        width: 570,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ko', label: Text('한국어')),
                  ],
                  selected: {_locale},
                  onSelectionChanged: (v) => setState(() => _locale = v.first),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                widget.editing
                    ? w('A plan that fits you.', '내 상황에 맞는 계획.')
                    : w(
                        'A clear start\nto life in Korea.',
                        '한국 생활의 시작,\n차근차근 준비해요.',
                      ),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(
                widget.editing
                    ? w(
                        'Change your situation anytime. Your notes and completed tasks stay saved.',
                        '상황을 바꿔도 메모와 완료 기록은 유지됩니다.',
                      )
                    : w(
                        'Find what to prepare, follow the official steps, and keep your place.',
                        '준비할 일을 찾고, 공식 절차를 확인하고, 하던 일을 이어가세요.',
                      ),
                style: const TextStyle(color: Palette.muted),
              ),
              SectionHeading(
                w('Where are you in your journey?', '지금 어느 단계인가요?'),
              ),
              if (_stage == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    w(
                      'Choose a stage to start. You can change it later.',
                      '단계를 선택하면 시작할 수 있어요. 나중에 바꿀 수 있습니다.',
                    ),
                    style: const TextStyle(fontSize: 12, color: Palette.muted),
                  ),
                ),
              for (final value in journeyStages) ...[
                _StageChoice(
                  value: value,
                  selected: _stage == value,
                  title: switch (value) {
                    'before' => w('Before arrival', '입국 전'),
                    'arrival' => w('Settling in', '정착하기'),
                    _ => w('Semester life', '학기 생활'),
                  },
                  subtitle: switch (value) {
                    'before' => w(
                      'Visa, documents and a place to stay',
                      '비자, 서류, 첫 거주지 준비',
                    ),
                    'arrival' => w(
                      'Residence, health cover and daily essentials',
                      '체류등록, 보험, 생활 준비',
                    ),
                    _ => w(
                      'University dates, support and your next term',
                      '학교 일정, 지원, 다음 학기 준비',
                    ),
                  },
                  onTap: () => setState(() => _stage = value),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _type,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: w('Your study programme', '내 과정'),
                ),
                items: studentTypes
                    .map(
                      (v) =>
                          DropdownMenuItem(value: v, child: Text(typeLabel(v))),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                initialValue: _stay,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: w('Planned stay in Korea', '한국 체류 예정 기간'),
                ),
                items: stayLengths
                    .map(
                      (v) => DropdownMenuItem(
                        value: v,
                        child: Text(switch (v) {
                          'over90' => w('More than 90 days', '90일 초과'),
                          'short' => w('90 days or less', '90일 이하'),
                          _ => w('Not sure yet', '아직 미정'),
                        }),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _stay = v!),
              ),
              const SizedBox(height: 18),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 16),
                title: Text(
                  w('School and arrival date (optional)', '학교·입국일 (선택)'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  TextField(
                    controller: _university,
                    maxLength: 80,
                    decoration: InputDecoration(
                      labelText: w('University or school', '학교 이름'),
                      helperText: w(
                        'For your plan label. No university account is connected.',
                        '계획에 표시할 이름입니다. 학교 계정과 연결되지 않습니다.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  DateControl(
                    value: _arrival,
                    locale: _locale,
                    label: w('Choose arrival date', '입국 예정일 선택'),
                    clock: widget.controller.now,
                    onChanged: (d) => setState(() => _arrival = d),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                InfoNote(_error!, warning: true),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('save-profile'),
                  onPressed: _saving || _stage == null
                      ? null
                      : () async {
                          setState(() {
                            _saving = true;
                            _error = null;
                          });
                          final ok = await widget.controller.saveProfile(
                            StudentProfile(
                              locale: _locale,
                              stage: _stage!,
                              studentType: _type,
                              stayLength: _stay,
                              university: _university.text.trim(),
                              arrivalDate: _arrival,
                            ),
                          );
                          if (!context.mounted) return;
                          if (ok) {
                            if (widget.editing) Navigator.pop(context);
                          } else {
                            setState(() {
                              _saving = false;
                              _error = w(
                                'Could not save. Your entries are still here. Try again.',
                                '저장하지 못했습니다. 입력은 유지됩니다. 다시 시도하세요.',
                              );
                            });
                          }
                        },
                  child: Text(
                    _saving
                        ? w('Saving…', '저장 중…')
                        : widget.editing
                        ? w('Save details', '내 상황 저장')
                        : w('Build my plan', '내 계획 시작'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                w(
                  'Your plan stays on this device. No account, ID number or document uploads needed.',
                  '계획은 이 기기에 저장됩니다. 계정, 식별 번호, 개인 서류 업로드는 필요하지 않습니다.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.6,
                  color: Palette.muted,
                ),
              ),
              if (!widget.editing)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _saving
                        ? null
                        : () => importPlan(context, widget.controller),
                    child: Text(
                      w('Already have a backup? Restore it', '백업이 있나요? 불러오기'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _StageChoice extends StatelessWidget {
  const _StageChoice({
    required this.value,
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final String value, title, subtitle;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? Palette.mint : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? Palette.green : Palette.line),
      ),
      child: InkWell(
        key: ValueKey('stage-$value'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 22,
                color: selected ? Palette.green : Palette.muted,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Palette.muted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
