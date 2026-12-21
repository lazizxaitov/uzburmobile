import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:yandex_mapkit/yandex_mapkit.dart';

import '../../../l10n/app_localizations.dart';
import '../../config/app_config.dart';
import '../../theme/app_colors.dart';

class AddressMapSelection {
  const AddressMapSelection({
    required this.latitude,
    required this.longitude,
    required this.addressLine,
  });

  final double latitude;
  final double longitude;
  final String addressLine;
}

class _AddressSearchResult {
  const _AddressSearchResult({
    required this.addressLine,
    required this.latitude,
    required this.longitude,
  });

  final String addressLine;
  final double latitude;
  final double longitude;
}

class AddressMapPickerScreen extends StatefulWidget {
  const AddressMapPickerScreen({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
  });

  final double? initialLatitude;
  final double? initialLongitude;

  @override
  State<AddressMapPickerScreen> createState() => _AddressMapPickerScreenState();
}

class _AddressMapPickerScreenState extends State<AddressMapPickerScreen> {
  static const _fallbackPoint = Point(latitude: 41.3111, longitude: 69.2797);

  YandexMapController? _controller;
  final TextEditingController _searchController = TextEditingController();
  Point _selectedPoint = _fallbackPoint;
  Timer? _searchDebounce;
  bool _loadingAddress = true;
  bool _searching = false;
  bool _saving = false;
  List<_AddressSearchResult> _searchResults = const [];
  String _addressLine = '';

  @override
  void initState() {
    super.initState();
    final lat = widget.initialLatitude;
    final lng = widget.initialLongitude;
    if (lat != null && lng != null) {
      _selectedPoint = Point(latitude: lat, longitude: lng);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAddressForPoint(_selectedPoint);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onMapCreated(YandexMapController controller) async {
    _controller = controller;
    await controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _selectedPoint, zoom: 15),
      ),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 0.35,
      ),
    );
  }

  Future<void> _loadAddressForPoint(Point point) async {
    setState(() {
      _loadingAddress = true;
    });
    final addressLine = await _reverseGeocode(point);
    if (!mounted) return;
    setState(() {
      _selectedPoint = point;
      _addressLine = addressLine;
      if (_searchController.text.trim().isEmpty) {
        _searchController.text = addressLine;
      }
      _loadingAddress = false;
    });
  }

  Future<List<_AddressSearchResult>> _searchAddresses(String query) async {
    final key = AppConfig.yandexGeocoderApiKey.isNotEmpty
        ? AppConfig.yandexGeocoderApiKey
        : AppConfig.yandexMapkitApiKey;
    final languageCode = Localizations.localeOf(context).languageCode;
    if (key.isEmpty || query.trim().isEmpty) return const [];

    try {
      final response = await http.get(
        Uri.https('geocode-maps.yandex.ru', '/1.x/', {
          'apikey': key,
          'geocode': query.trim(),
          'lang': languageCode == 'uz' ? 'uz_UZ' : 'ru_RU',
          'format': 'json',
          'results': '6',
          'bbox': '69.0,41.15~69.45,41.42',
          'rspn': '1',
        }),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const [];
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final collection =
          json['response']?['GeoObjectCollection'] as Map<String, dynamic>?;
      final members =
          collection?['featureMember'] as List<dynamic>? ?? const [];

      return members
          .map((item) {
            final geoObject =
                item['GeoObject'] as Map<String, dynamic>? ?? const {};
            final text =
                geoObject['metaDataProperty']?['GeocoderMetaData']?['text']
                    ?.toString()
                    .trim() ??
                '';
            final pos = geoObject['Point']?['pos']?.toString().trim() ?? '';
            final parts = pos.split(' ');
            final longitude = parts.length > 1
                ? double.tryParse(parts[0])
                : null;
            final latitude = parts.length > 1
                ? double.tryParse(parts[1])
                : null;
            if (text.isEmpty || latitude == null || longitude == null) {
              return null;
            }
            return _AddressSearchResult(
              addressLine: text,
              latitude: latitude,
              longitude: longitude,
            );
          })
          .whereType<_AddressSearchResult>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _searching = false;
        _searchResults = const [];
      });
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 350), () async {
      if (!mounted) return;
      setState(() {
        _searching = true;
      });
      final results = await _searchAddresses(value);
      if (!mounted) return;
      if (_searchController.text.trim() != value.trim()) return;
      setState(() {
        _searchResults = results;
        _searching = false;
      });
    });
  }

  Future<void> _selectSearchResult(_AddressSearchResult result) async {
    FocusScope.of(context).unfocus();
    _searchDebounce?.cancel();
    setState(() {
      _searchResults = const [];
      _searchController.text = result.addressLine;
      _addressLine = result.addressLine;
      _loadingAddress = false;
      _selectedPoint = Point(
        latitude: result.latitude,
        longitude: result.longitude,
      );
    });
    await _controller?.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _selectedPoint, zoom: 17),
      ),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 0.35,
      ),
    );
  }

  Future<String> _reverseGeocode(Point point) async {
    final key = AppConfig.yandexGeocoderApiKey.isNotEmpty
        ? AppConfig.yandexGeocoderApiKey
        : AppConfig.yandexMapkitApiKey;
    final languageCode = Localizations.localeOf(context).languageCode;
    if (key.isEmpty) {
      return '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
    }

    try {
      final response = await http.get(
        Uri.https('geocode-maps.yandex.ru', '/1.x/', {
          'apikey': key,
          'geocode': '${point.longitude},${point.latitude}',
          'lang': languageCode == 'uz' ? 'uz_UZ' : 'ru_RU',
          'format': 'json',
          'results': '1',
        }),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final collection =
          json['response']?['GeoObjectCollection'] as Map<String, dynamic>?;
      final members =
          collection?['featureMember'] as List<dynamic>? ?? const [];
      if (members.isEmpty) {
        return '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
      }
      final geoObject = members.first['GeoObject'] as Map<String, dynamic>?;
      final text =
          geoObject?['metaDataProperty']?['GeocoderMetaData']?['text']
              as String?;
      if (text != null && text.trim().isNotEmpty) {
        return text.trim();
      }
    } catch (_) {}

    return '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';
  }

  Future<void> _useCurrentLocation() async {
    final l10n = AppLocalizations.of(context)!;
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.locationServicesDisabled)));
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.locationPermissionDenied)));
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    final point = Point(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    await _controller?.moveCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: point, zoom: 16)),
      animation: const MapAnimation(
        type: MapAnimationType.smooth,
        duration: 0.35,
      ),
    );
    await _loadAddressForPoint(point);
  }

  Future<void> _confirmSelection() async {
    if (_saving) return;
    setState(() {
      _saving = true;
    });
    final addressLine = _addressLine.trim().isEmpty
        ? '${_selectedPoint.latitude.toStringAsFixed(6)}, ${_selectedPoint.longitude.toStringAsFixed(6)}'
        : _addressLine.trim();
    if (!mounted) return;
    Navigator.of(context).pop(
      AddressMapSelection(
        latitude: _selectedPoint.latitude,
        longitude: _selectedPoint.longitude,
        addressLine: addressLine,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(title: Text(l10n.findAddressOnMap)),
      body: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: AppConfig.local
                  ? const SizedBox.expand()
                  : YandexMap(
                      onMapCreated: _onMapCreated,
                      onCameraPositionChanged: (cameraPosition, _, finished) {
                        _selectedPoint = cameraPosition.target;
                        if (finished) {
                          _loadAddressForPoint(cameraPosition.target);
                        }
                      },
                    ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 84,
            child: Column(
              children: [
                Material(
                  color: AppColors.bgWhite,
                  borderRadius: BorderRadius.circular(20),
                  elevation: 4,
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchAddressPlaceholder,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.trim().isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchDebounce?.cancel();
                                setState(() {
                                  _searchController.clear();
                                  _searchResults = const [];
                                  _searching = false;
                                });
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.bgWhite,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (_searching || _searchResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: AppColors.bgWhite,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: _searching
                        ? const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _searchResults.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              l10n.nothingFound,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 260),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              itemCount: _searchResults.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: AppColors.secondary.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              itemBuilder: (context, index) {
                                final result = _searchResults[index];
                                return ListTile(
                                  onTap: () => _selectSearchResult(result),
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                    color: AppColors.primaryDeep,
                                  ),
                                  title: Text(
                                    result.addressLine,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
              ],
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(0, -18),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 52,
                  color: AppColors.primaryDeep,
                ),
              ),
            ),
          ),
          Positioned(
            top: 16,
            right: 16,
            child: Material(
              color: AppColors.bgWhite,
              borderRadius: BorderRadius.circular(18),
              elevation: 4,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: _useCurrentLocation,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: const Icon(
                    Icons.my_location_rounded,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgWhite,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.selectedAddress,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _loadingAddress ? l10n.searchingAddress : _addressLine,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMain.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: _saving ? null : _confirmSelection,
                      child: Text(l10n.confirmAddress),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
