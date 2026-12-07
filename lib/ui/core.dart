import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/app_controller.dart';
import '../domain/models.dart';
import 'theme.dart';

class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.width = 760});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Palette.green,
          borderRadius: BorderRadius.circular(9),
        ),
        child: const Icon(
          Icons.turn_right_rounded,
          size: 24,
          color: Palette.paper,
        ),
      ),
      if (!compact) ...[
        const SizedBox(width: 9),
        const Text(
          'WonMate',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
          ),
        ),
      ],
    ],
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.action});
  final String title;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        ?action,
      ],
    ),
  );
}

class InfoNote extends StatelessWidget {
  const InfoNote(this.message, {super.key, this.warning = false, this.action});
  final String message;
  final bool warning;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: warning ? const Color(0xFFF4EEDD) : const Color(0xFFEDF3ED),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Icon(
            warning ? Icons.info_outline : Icons.verified_outlined,
            size: 19,
            color: warning ? Palette.amber : Palette.green,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: const TextStyle(fontSize: 13, height: 1.6)),
              ?action,
            ],
          ),
        ),
      ],
    ),
  );
}

class EmptyMessage extends StatelessWidget {
  const EmptyMessage({
    super.key,
    required this.title,
    required this.body,
    this.action,
    this.icon = Icons.check_circle_outline,
  });
  final String title, body;
  final Widget? action;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 32, color: Palette.green),
        const SizedBox(height: 16),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(body, style: const TextStyle(color: Palette.muted)),
        if (action != null) ...[const SizedBox(height: 12), action!],
      ],
    ),
  );
}

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.controller,
    required this.onTap,
  });
  final PlannedTask task;
  final AppController controller;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final done = task.record.status == TaskStatus.done;
    final skipped = task.record.status == TaskStatus.skipped;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('task-${task.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: done ? Palette.mint : Colors.white,
                  border: Border.all(color: Palette.line),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  done
                      ? Icons.check_rounded
                      : skipped
                      ? Icons.remove_rounded
                      : task.isPersonal
                      ? Icons.edit_note_outlined
                      : categoryIcon(task.guide!.category),
                  size: 21,
                  color: done ? Palette.green : Palette.ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                        color: skipped ? Palette.muted : Palette.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.record.targetDate != null && !done && !skipped
                          ? '${controller.t('Your target', '내 목표일')} · ${controller.dateLabel(task.record.targetDate!)}'
                          : task.record.status == TaskStatus.todo
                          ? task.isPersonal
                                ? controller.t('Your task', '내가 추가한 일')
                                : controller.stageLabel(task.stage)
                          : controller.statusLabel(task.record.status),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Palette.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Palette.muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class DateControl extends StatelessWidget {
  const DateControl({
    super.key,
    required this.value,
    required this.locale,
    required this.onChanged,
    required this.label,
    this.clock,
  });
  final DateTime? value;
  final String locale, label;
  final ValueChanged<DateTime?> onChanged;
  final DateTime Function()? clock;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(
            value == null
                ? label
                : '${value!.year}.${value!.month.toString().padLeft(2, '0')}.${value!.day.toString().padLeft(2, '0')}',
          ),
          onPressed: () async {
            final result = await showDatePicker(
              context: context,
              initialDate: value ?? (clock?.call() ?? DateTime.now()),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100, 12, 31),
              helpText: label,
              locale: Locale(locale),
            );
            if (result != null) onChanged(result);
          },
        ),
      ),
      if (value != null)
        IconButton(
          tooltip: locale == 'ko' ? '날짜 해제' : 'Clear date',
          onPressed: () => onChanged(null),
          icon: const Icon(Icons.close, size: 20),
        ),
    ],
  );
}

void showFeedback(
  BuildContext context,
  String message, {
  SnackBarAction? action,
}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 3),
      action: action,
    ),
  );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirm,
  required String cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirm),
          ),
        ],
      ),
    ) ??
    false;

Future<bool> importPlan(BuildContext context, AppController controller) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ImportPlanDialog(controller: controller),
    ) ??
    false;

class _ImportPlanDialog extends StatefulWidget {
  const _ImportPlanDialog({required this.controller});
  final AppController controller;
  @override
  State<_ImportPlanDialog> createState() => _ImportPlanDialogState();
}

class _ImportPlanDialogState extends State<_ImportPlanDialog> {
  final _input = TextEditingController();
  String? _error;
  bool _loading = false;
  AppController get c => widget.controller;
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_loading,
    child: AlertDialog(
      title: Text(c.t('Restore a plan', '계획 불러오기')),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.t(
                  'Paste a WonMate backup. Restoring replaces the plan on this device. Copy your current backup first.',
                  'WonMate 백업을 붙여 넣으세요. 이 기기의 현재 계획을 대체합니다. 기존 계획을 먼저 백업해 두세요.',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _input,
                maxLines: 7,
                maxLength: 1000000,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: c.t('Backup text', '백업 내용'),
                  errorText: _error,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context, false),
          child: Text(c.t('Cancel', '취소')),
        ),
        FilledButton(
          onPressed: _loading
              ? null
              : () async {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  try {
                    final ok = await c.importBackup(_input.text.trim());
                    if (!context.mounted) return;
                    if (ok) {
                      // Enable the route pop after the protected write has completed.
                      setState(() => _loading = false);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) Navigator.pop(context, true);
                      });
                    } else {
                      setState(() {
                        _loading = false;
                        _error = c.t(
                          'Could not save. Your plan is unchanged.',
                          '저장하지 못했습니다. 기존 계획은 유지됩니다.',
                        );
                      });
                    }
                  } catch (_) {
                    if (!context.mounted) return;
                    setState(() {
                      _loading = false;
                      _error = c.t(
                        'This is not a valid WonMate backup. Your plan is unchanged.',
                        '올바른 WonMate 백업이 아닙니다. 기존 계획은 유지됩니다.',
                      );
                    });
                  }
                },
          child: Text(c.t('Restore plan', '계획 불러오기')),
        ),
      ],
    ),
  );
}

Future<void> copyText(BuildContext context, String text, String message) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showFeedback(context, message);
  } catch (_) {
    if (context.mounted) {
      showFeedback(
        context,
        'Clipboard unavailable. Select and copy the text instead.',
      );
    }
  }
}
