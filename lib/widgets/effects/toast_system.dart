import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

enum ToastType { success, error, info, warning }

// ── Global toast manager ──────────────────────────────────────────────────────

class ToastManager {
  static final _queue = <_ToastEntry>[];
  static OverlayState? _overlay;

  static void init(BuildContext context) {
    _overlay = Overlay.of(context);
  }

  static void show(
    String message, {
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = _overlay;
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastWidget(
        message: message,
        type: type,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () {
          if (entry.mounted) entry.remove();
          _queue.removeWhere((e) => e.entry == entry);
        },
      ),
    );

    final toastEntry = _ToastEntry(entry: entry);
    _queue.add(toastEntry);
    overlay.insert(entry);
  }

  static void success(String message) => show(message, type: ToastType.success);
  static void error(String message)   => show(message, type: ToastType.error);
  static void info(String message)    => show(message, type: ToastType.info);
  static void warning(String message) => show(message, type: ToastType.warning);
}

class _ToastEntry {
  final OverlayEntry entry;
  _ToastEntry({required this.entry});
}

// ── Toast widget ──────────────────────────────────────────────────────────────

class _ToastWidget extends StatefulWidget {
  final String message;
  final ToastType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;

  const _ToastWidget({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _slide;
  late Animation<double> _fade;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _slide = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();

    Future.delayed(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    await _ctrl.reverse();
    widget.onDismiss();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (icon, accent) = _typeConfig(widget.type);

    return Positioned(
      top: 80, right: 24,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, child) => FadeTransition(
          opacity: _fade,
          child: Transform.translate(
            offset: Offset(0, -20 * (1.0 - _slide.value)),
            child: child,
          ),
        ),
        child: GestureDetector(
          onTap: _dismiss,
          child: Container(
            constraints: const BoxConstraints(minWidth: 240, maxWidth: 360),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xF0160A2E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.35), width: 1),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
                const BoxShadow(
                  color: Color(0x60000000),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.14),
                  ),
                  child: Icon(icon, color: accent, size: 16),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    widget.message,
                    style: AppTypography.bodyM().copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (widget.actionLabel != null) ...[
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      widget.onAction?.call();
                      _dismiss();
                    },
                    child: Text(
                      widget.actionLabel!,
                      style: TextStyle(
                        fontFamily: 'Space Grotesk',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Icon(Icons.close_rounded, size: 14, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (IconData, Color) _typeConfig(ToastType t) => switch (t) {
    ToastType.success => (Icons.check_circle_rounded, const Color(0xFF22C55E)),
    ToastType.error   => (Icons.error_rounded,        const Color(0xFFEF4444)),
    ToastType.warning => (Icons.warning_rounded,      const Color(0xFFF59E0B)),
    ToastType.info    => (Icons.info_rounded,         AppColors.primaryBlue),
  };
}

// ── Extension for easy usage ──────────────────────────────────────────────────

extension ToastContext on BuildContext {
  void showToast(String message, {ToastType type = ToastType.info}) {
    ToastManager.init(this);
    ToastManager.show(message, type: type);
  }
}
