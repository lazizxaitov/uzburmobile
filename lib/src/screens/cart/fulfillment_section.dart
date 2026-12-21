import '../../config/app_config.dart';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

import '../../models/branch.dart';
import '../../theme/app_colors.dart';

String _tr(BuildContext context, String ru, String uz) =>
    Localizations.localeOf(context).languageCode == 'uz' ? uz : ru;

/// Вкладки вверху корзины: «Доставка» / «В ресторане».
class OrderTypeTabs extends StatelessWidget {
  const OrderTypeTabs({
    super.key,
    required this.inRestaurant,
    required this.onChanged,
  });

  final bool inRestaurant;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final half = constraints.maxWidth / 2;
          return Stack(
            fit: StackFit.expand,
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: inRestaurant ? half : 0,
                top: 0,
                bottom: 0,
                width: half,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgWhite,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Tab(
                    icon: Icons.delivery_dining_rounded,
                    label: _tr(context, 'Доставка', 'Yetkazib berish'),
                    selected: !inRestaurant,
                    onTap: () => onChanged(false),
                  ),
                  _Tab(
                    icon: Icons.storefront_rounded,
                    label: _tr(context, 'В ресторане', 'Restoranda'),
                    selected: inRestaurant,
                    onTap: () => onChanged(true),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primaryDark
        : AppColors.textMain.withValues(alpha: 0.55);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Карта с филиалами + список филиалов для выбора.
class BranchPicker extends StatefulWidget {
  const BranchPicker({
    super.key,
    required this.branches,
    required this.selectedId,
    required this.loading,
    required this.onSelected,
    required this.onRetry,
  });

  final List<Branch> branches;
  final String? selectedId;
  final bool loading;
  final ValueChanged<String> onSelected;
  final VoidCallback onRetry;

  @override
  State<BranchPicker> createState() => _BranchPickerState();
}

class _BranchPickerState extends State<BranchPicker> {
  YandexMapController? _controller;
  Uint8List? _pinIcon;
  Uint8List? _pinIconSelected;

  @override
  void initState() {
    super.initState();
    _buildPins();
  }

  @override
  void didUpdateWidget(covariant BranchPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectedChanged = oldWidget.selectedId != widget.selectedId;
    final branchesChanged = oldWidget.branches != widget.branches;
    if (selectedChanged || branchesChanged) _focusCamera();
  }

  Future<void> _buildPins() async {
    final normal = await _drawPin(AppColors.primary, 0.9);
    final selected = await _drawPin(AppColors.accent, 1.15);
    if (!mounted) return;
    setState(() {
      _pinIcon = normal;
      _pinIconSelected = selected;
    });
  }

  /// Рисует пин (капля с белой точкой) в PNG — без отдельных ассетов.
  Future<Uint8List> _drawPin(Color color, double scale) async {
    final dpr = ui.PlatformDispatcher.instance.views.first.devicePixelRatio;
    final w = 34 * scale * dpr;
    final h = 44 * scale * dpr;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final r = w / 2;
    final path = Path()
      ..moveTo(r, h)
      ..quadraticBezierTo(r * 0.25, h * 0.62, 0, r)
      ..arcTo(
        Rect.fromCircle(center: Offset(r, r), radius: r),
        3.1416,
        3.1416,
        false,
      )
      ..quadraticBezierTo(w - r * 0.25, h * 0.62, r, h)
      ..close();
    canvas.drawShadow(path, Colors.black, 3 * dpr, false);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(Offset(r, r), r * 0.42, Paint()..color = Colors.white);
    final image = await recorder.endRecording().toImage(w.ceil(), h.ceil());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  List<Branch> get _located =>
      widget.branches.where((branch) => branch.hasLocation).toList();

  Future<void> _focusCamera() async {
    final controller = _controller;
    if (controller == null) return;
    final located = _located;
    if (located.isEmpty) return;
    final selected = located
        .where((b) => b.id == widget.selectedId)
        .firstOrNull;
    if (selected != null) {
      await controller.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(
              latitude: selected.latitude!,
              longitude: selected.longitude!,
            ),
            zoom: 15,
          ),
        ),
        animation: const MapAnimation(duration: 0.4),
      );
      return;
    }
    if (located.length == 1) {
      await controller.moveCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: Point(
              latitude: located.first.latitude!,
              longitude: located.first.longitude!,
            ),
            zoom: 14,
          ),
        ),
      );
      return;
    }
    // Показать все филиалы.
    var minLat = located.first.latitude!, maxLat = minLat;
    var minLng = located.first.longitude!, maxLng = minLng;
    for (final b in located) {
      if (b.latitude! < minLat) minLat = b.latitude!;
      if (b.latitude! > maxLat) maxLat = b.latitude!;
      if (b.longitude! < minLng) minLng = b.longitude!;
      if (b.longitude! > maxLng) maxLng = b.longitude!;
    }
    await controller.moveCamera(
      CameraUpdate.newGeometry(
        Geometry.fromBoundingBox(
          BoundingBox(
            southWest: Point(latitude: minLat - 0.01, longitude: minLng - 0.01),
            northEast: Point(latitude: maxLat + 0.01, longitude: maxLng + 0.01),
          ),
        ),
      ),
    );
  }

  List<MapObject> _mapObjects() {
    final normal = _pinIcon;
    final selected = _pinIconSelected;
    if (normal == null || selected == null) return const [];
    return [
      for (final branch in _located)
        PlacemarkMapObject(
          mapId: MapObjectId('branch_${branch.id}'),
          point: Point(
            latitude: branch.latitude!,
            longitude: branch.longitude!,
          ),
          zIndex: branch.id == widget.selectedId ? 2 : 1,
          opacity: 1,
          consumeTapEvents: true,
          onTap: (_, _) => widget.onSelected(branch.id),
          icon: PlacemarkIcon.single(
            PlacemarkIconStyle(
              image: BitmapDescriptor.fromBytes(
                branch.id == widget.selectedId ? selected : normal,
              ),
              anchor: const Offset(0.5, 1),
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (widget.branches.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgWhite,
          borderRadius: BorderRadius.circular(22),
        ),
        child: widget.loading
            ? const Center(child: CircularProgressIndicator.adaptive())
            : Column(
                children: [
                  Text(
                    _tr(
                      context,
                      'Не удалось загрузить филиалы',
                      'Filiallarni yuklab bo‘lmadi',
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onRetry,
                    child: Text(_tr(context, 'Повторить', 'Qayta urinish')),
                  ),
                ],
              ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!AppConfig.local) ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 210,
            child: YandexMap(
              mapObjects: _mapObjects(),
              // Карта внутри прокручиваемого списка — забираем жесты себе.
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
              onMapCreated: (controller) {
                _controller = controller;
                _focusCamera();
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final branch in widget.branches)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _BranchTile(
              branch: branch,
              selected: branch.id == widget.selectedId,
              onTap: () => widget.onSelected(branch.id),
            ),
          ),
      ],
    );
  }
}

class _BranchTile extends StatelessWidget {
  const _BranchTile({
    required this.branch,
    required this.selected,
    required this.onTap,
  });

  final Branch branch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.secondary : AppColors.bgWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.secondary.withValues(alpha: 0.6),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_on_rounded,
              color: selected ? AppColors.accent : AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  if (branch.address.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      branch.address,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMain.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  _HoursLine(branch: branch),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected
                  ? AppColors.primary
                  : AppColors.textMain.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

/// Выбор: «Самовывоз» или «На месте».
class DineModeToggle extends StatelessWidget {
  const DineModeToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final OrderType value;
  final ValueChanged<OrderType> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(OrderType type, IconData icon, String label, String hint) {
      final selected = value == type;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onChanged(type),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.bgWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : AppColors.secondary.withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: selected ? Colors.white : AppColors.primaryDark,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : AppColors.textMain,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: selected
                        ? Colors.white.withValues(alpha: 0.85)
                        : AppColors.textMain.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        option(
          OrderType.pickup,
          Icons.shopping_bag_outlined,
          _tr(context, 'Самовывоз', 'Olib ketish'),
          _tr(context, 'Заберу с собой', 'O‘zim olib ketaman'),
        ),
        const SizedBox(width: 10),
        option(
          OrderType.dineIn,
          Icons.restaurant_rounded,
          _tr(context, 'На месте', 'Joyida'),
          _tr(context, 'Поем в ресторане', 'Restoranda yeyman'),
        ),
      ],
    );
  }
}

/// «Открыто · 10:00–23:00» зелёным или «Закрыто · …» красным.
class _HoursLine extends StatelessWidget {
  const _HoursLine({required this.branch});

  final Branch branch;

  @override
  Widget build(BuildContext context) {
    final color = branch.isOpen
        ? const Color(0xFF2E9D5B)
        : const Color(0xFFD64545);
    final hours = branch.hoursText;
    final String text;
    if (!branch.isOpen) {
      text = hours.isEmpty
          ? _tr(context, 'Закрыто', 'Yopiq')
          : '${_tr(context, 'Закрыто', 'Yopiq')} · $hours';
    } else {
      text = hours.isEmpty
          ? _tr(context, 'Открыто круглосуточно', 'Kun-u tun ochiq')
          : '${_tr(context, 'Открыто', 'Ochiq')} · $hours';
    }
    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 13, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
