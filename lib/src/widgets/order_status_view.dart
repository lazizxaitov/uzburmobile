import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

String _tr(BuildContext context, String ru, String uz) =>
    Localizations.localeOf(context).languageCode == 'uz' ? uz : ru;

/// Описание статуса заказа: подпись, иконка, цвет и шаг на шкале.
class OrderStatusInfo {
  const OrderStatusInfo({
    required this.label,
    required this.icon,
    required this.color,
    required this.step,
  });

  final String label;
  final IconData icon;
  final Color color;

  /// 0..4 — позиция на шкале; -1 — отменён.
  final int step;

  static const _green = Color(0xFF2E9D5B);
  static const _red = Color(0xFFD64545);
  static const _blue = Color(0xFF2F7FD8);
  static const _orange = Color(0xFFE08A1E);

  static OrderStatusInfo of(
    BuildContext context,
    String status, {
    bool delivery = true,
  }) {
    switch (status) {
      case 'accepted':
        return OrderStatusInfo(
          label: _tr(context, 'Подтверждён', 'Tasdiqlandi'),
          icon: Icons.verified_rounded,
          color: AppColors.primary,
          step: 0,
        );
      case 'cooking':
        return OrderStatusInfo(
          label: _tr(context, 'Готовится', 'Tayyorlanmoqda'),
          icon: Icons.soup_kitchen_rounded,
          color: _orange,
          step: 1,
        );
      case 'ready':
        return OrderStatusInfo(
          label: _tr(context, 'Готов', 'Tayyor'),
          icon: Icons.takeout_dining_rounded,
          color: _orange,
          step: 2,
        );
      case 'on_way':
        return OrderStatusInfo(
          label: _tr(context, 'В пути', "Yo'lda"),
          icon: Icons.delivery_dining_rounded,
          color: _blue,
          step: 3,
        );
      case 'delivered':
        return OrderStatusInfo(
          label: delivery
              ? _tr(context, 'Доставлен', 'Yetkazildi')
              : _tr(context, 'Выдан', 'Topshirildi'),
          icon: Icons.check_circle_rounded,
          color: _green,
          step: delivery ? 4 : 3,
        );
      case 'cancelled':
      case 'canceled':
        return OrderStatusInfo(
          label: _tr(context, 'Отменён', 'Bekor qilindi'),
          icon: Icons.cancel_rounded,
          color: _red,
          step: -1,
        );
      case 'new':
      default:
        return OrderStatusInfo(
          label: _tr(context, 'Отправлен', 'Yuborildi'),
          icon: Icons.receipt_long_rounded,
          color: AppColors.primary,
          step: 0,
        );
    }
  }

  static bool isActive(String status) =>
      status != 'delivered' && status != 'canceled' && status != 'cancelled';
}

/// Плашка статуса с иконкой.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({
    super.key,
    this.delivery = true,
    required this.status,
  });

  final String status;
  final bool delivery;

  @override
  Widget build(BuildContext context) {
    final info = OrderStatusInfo.of(context, status, delivery: delivery);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.fromLTRB(8, 5, 11, 5),
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: info.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icon, size: 15, color: info.color),
          const SizedBox(width: 5),
          Text(
            info.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: info.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Шкала этапов заказа: Принят → Готовится → Готов → В пути → Доставлен.
class OrderStatusTracker extends StatelessWidget {
  const OrderStatusTracker({
    super.key,
    this.delivery = true,
    required this.status,
    this.compact = false,
  });

  final String status;
  final bool delivery;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final info = OrderStatusInfo.of(context, status, delivery: delivery);
    if (info.step < 0) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: info.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(info.icon, color: info.color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _tr(context, 'Заказ отменён', 'Buyurtma bekor qilindi'),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: info.color,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final steps = <(IconData, String)>[
      (
        Icons.receipt_long_rounded,
        status == 'new'
            ? _tr(context, 'Отправлен', 'Yuborildi')
            : _tr(context, 'Принят', 'Qabul'),
      ),
      (Icons.soup_kitchen_rounded, _tr(context, 'Готовится', 'Tayyorlanmoqda')),
      (Icons.takeout_dining_rounded, _tr(context, 'Готов', 'Tayyor')),
      if (delivery)
        (Icons.delivery_dining_rounded, _tr(context, 'В пути', "Yo'lda")),
      (
        Icons.check_circle_rounded,
        delivery
            ? _tr(context, 'Доставлен', 'Yetkazildi')
            : _tr(context, 'Выдан', 'Topshirildi'),
      ),
    ];
    final size = compact ? 30.0 : 38.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                _StepDot(
                  icon: steps[i].$1,
                  size: size,
                  done: i < info.step || info.step == steps.length - 1,
                  current: i == info.step && info.step != steps.length - 1,
                  color: info.color,
                ),
                if (!compact) ...[
                  const SizedBox(height: 6),
                  Text(
                    steps[i].$2,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.15,
                      fontWeight: i == info.step
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: i <= info.step
                          ? AppColors.textMain
                          : AppColors.textMain.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (i < steps.length - 1)
            Padding(
              padding: EdgeInsets.only(top: size / 2 - 1.5),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: compact ? 10 : 12,
                height: 3,
                decoration: BoxDecoration(
                  color: i < info.step
                      ? info.color
                      : AppColors.secondary.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StepDot extends StatefulWidget {
  const _StepDot({
    required this.icon,
    required this.size,
    required this.done,
    required this.current,
    required this.color,
  });

  final IconData icon;
  final double size;
  final bool done;
  final bool current;
  final Color color;

  @override
  State<_StepDot> createState() => _StepDotState();
}

class _StepDotState extends State<_StepDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.current) _pulse.repeat();
  }

  @override
  void didUpdateWidget(covariant _StepDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!widget.current && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.done || widget.current;
    final dot = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active
            ? widget.color
            : AppColors.secondary.withValues(alpha: 0.6),
        boxShadow: widget.current
            ? [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Icon(
        widget.icon,
        size: widget.size * 0.52,
        color: active
            ? Colors.white
            : AppColors.textMain.withValues(alpha: 0.35),
      ),
    );
    if (!widget.current) return dot;
    // Пульсирующее кольцо вокруг текущего этапа.
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = _pulse.value;
        // Кольцо выходит за размер точки, но не влияет на раскладку.
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              OverflowBox(
                maxWidth: widget.size * 1.5,
                maxHeight: widget.size * 1.5,
                child: Container(
                  width: widget.size * (1 + 0.45 * t),
                  height: widget.size * (1 + 0.45 * t),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withValues(alpha: 0.25 * (1 - t)),
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: dot,
    );
  }
}
