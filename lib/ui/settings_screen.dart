import 'package:flutter/material.dart';
import '../domain/app_controller.dart';
import 'core.dart';
import 'profile_screen.dart';
import 'theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final AppController controller;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final c = controller;
      return Scaffold(
        appBar: AppBar(title: Text(c.t('Your space', '내 공간'))),
        body: ContentWidth(
          width: 680,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                c.t('Make it yours.', '내게 맞게 관리해요.'),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                c.t(
                  'Your situation, language and saved plan.',
                  '내 상황, 언어, 저장한 계획을 관리하세요.',
                ),
                style: const TextStyle(color: Palette.muted),
              ),
              SectionHeading(c.t('Your details', '내 상황')),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text(
                  c.profile.university.isEmpty
                      ? c.t('School not set', '학교 미지정')
                      : c.profile.university,
                ),
                subtitle: Text(
                  '${c.typeLabel(c.profile.studentType)} · ${c.stageLabel(c.profile.stage)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(controller: c, editing: true),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.translate),
                title: Text(c.t('Language', '언어')),
                subtitle: Text(c.locale == 'ko' ? '한국어' : 'English'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(controller: c, editing: true),
                  ),
                ),
              ),
              SectionHeading(c.t('Back up your plan', '계획 백업')),
              Text(
                c.t(
                  'Copy a backup to keep somewhere safe. It includes your notes and dates. Backups are plain text, so avoid sensitive information.',
                  '백업을 복사해 안전한 곳에 보관하세요. 메모와 날짜가 포함된 일반 텍스트이므로 민감한 정보는 기록하지 마세요.',
                ),
                style: const TextStyle(color: Palette.muted, fontSize: 14),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('export-backup'),
                onPressed: () => _export(context, c),
                icon: const Icon(Icons.copy_outlined, size: 18),
                label: Text(c.t('View and copy backup', '백업 보기·복사')),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const ValueKey('import-backup'),
                onPressed: c.busy
                    ? null
                    : () async {
                        final restored = await importPlan(context, c);
                        if (context.mounted && restored) {
                          showFeedback(
                            context,
                            c.t('Plan restored', '계획을 불러왔습니다.'),
                          );
                        }
                      },
                icon: const Icon(Icons.restore_outlined, size: 18),
                label: Text(c.t('Restore from a backup', '백업에서 불러오기')),
              ),
              SectionHeading(
                c.t('How your information is used', '내 정보는 어떻게 쓰이나요?'),
              ),
              InfoNote(
                c.t(
                  'Your plan is stored on this device. There are no accounts, ads or external analytics. Opening a source website follows that website’s own privacy policy.',
                  '계획은 이 기기에 저장됩니다. 계정, 광고, 외부 분석 전송은 없습니다. 출처 사이트를 열면 해당 사이트의 개인정보 정책이 적용됩니다.',
                ),
              ),
              const SizedBox(height: 18),
              Text(
                c.t(
                  'This build provides saved, source-backed guidance and keyword search. It does not generate AI answers, submit documents, verify approvals or send background reminders.',
                  '이 버전은 저장된 공식 자료 기반 안내와 검색을 제공합니다. 생성 AI 답변, 서류 제출, 기관 승인 확인, 백그라운드 알림은 제공하지 않습니다.',
                ),
                style: const TextStyle(color: Palette.muted, fontSize: 13),
              ),
              SectionHeading(c.t('Start over', '처음부터 다시')),
              Text(
                c.t(
                  'Delete this device’s profile, tasks, notes and recovery copy. Copy a backup first if you want to keep them.',
                  '이 기기의 프로필, 할 일, 메모와 복구 사본을 삭제합니다. 보관하려면 먼저 백업하세요.',
                ),
                style: const TextStyle(color: Palette.muted, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: const ValueKey('reset-plan'),
                  onPressed: c.busy
                      ? null
                      : () async {
                          final confirmed = await confirmAction(
                            context,
                            title: c.t(
                              'Delete your saved plan?',
                              '저장된 계획을 삭제할까요?',
                            ),
                            body: c.t(
                              'All planning data and the recovery copy on this device will be removed. This cannot be undone here.',
                              '이 기기의 계획 데이터와 복구 사본을 모두 삭제합니다. 앱에서 되돌릴 수 없습니다.',
                            ),
                            confirm: c.t('Delete all data', '모두 삭제'),
                            cancel: c.t('Keep my plan', '계획 유지'),
                          );
                          if (!confirmed || !context.mounted) return;
                          final ok = await c.reset();
                          if (!context.mounted) return;
                          if (ok) {
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          } else {
                            showFeedback(
                              context,
                              c.t(
                                'Could not reset. Your current plan is still shown. Try again.',
                                '초기화하지 못했습니다. 현재 계획은 유지됩니다. 다시 시도하세요.',
                              ),
                            );
                          }
                        },
                  child: Text(
                    c.t('Delete saved plan', '저장된 계획 삭제'),
                    style: const TextStyle(color: Color(0xFF9A3B32)),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'WonMate',
                  applicationVersion: '0.1.0',
                ),
                child: Text(c.t('Open-source licenses', '오픈소스 라이선스')),
              ),
              const Brand(),
              const SizedBox(height: 8),
              Text(
                c.t(
                  'Version 0.1.0 · Local planning MVP',
                  '버전 0.1.0 · 로컬 계획 MVP',
                ),
                style: const TextStyle(fontSize: 12, color: Palette.muted),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _export(
    BuildContext context,
    AppController c,
  ) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(c.t('Your backup', '내 백업')),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.t(
                  'Copy this text into a file you control. You can paste it back into Restore from a backup.',
                  '아래 내용을 복사해 직접 관리하는 파일에 보관하세요. 백업 불러오기에 붙여 넣어 복원할 수 있습니다.',
                ),
              ),
              const SizedBox(height: 16),
              SelectableText(
                c.state.encode(),
                style: const TextStyle(fontSize: 11, height: 1.5),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(c.t('Close', '닫기')),
        ),
        FilledButton.icon(
          onPressed: () => copyText(
            context,
            c.state.encode(),
            c.t('Backup copied', '백업을 복사했습니다.'),
          ),
          icon: const Icon(Icons.copy, size: 17),
          label: Text(c.t('Copy backup', '백업 복사')),
        ),
      ],
    ),
  );
}
