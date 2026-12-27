import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mnyet/domain/bloc/location_search_bloc.dart';
import 'package:mnyet/domain/bloc/location_search_event.dart';
import 'package:mnyet/domain/bloc/location_search_state.dart';
import 'package:mnyet/repository/location_service.dart';
import 'package:mnyet/shared/constant/color.dart';

class MapLocationPickerPage extends StatelessWidget {
  const MapLocationPickerPage({
    super.key,
    this.initialLocation,
    this.initialAddress,
  });

  final LatLng? initialLocation;
  final String? initialAddress;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocationSearchBloc>(
      create: (_) => LocationSearchBloc(),
      child: _MapLocationPickerView(
        initialLocation: initialLocation,
        initialAddress: initialAddress,
      ),
    );
  }
}

class _MapLocationPickerView extends StatefulWidget {
  const _MapLocationPickerView({
    this.initialLocation,
    this.initialAddress,
  });

  final LatLng? initialLocation;
  final String? initialAddress;

  @override
  State<_MapLocationPickerView> createState() => _MapLocationPickerViewState();
}

class _MapLocationPickerViewState extends State<_MapLocationPickerView> {
  static const LatLng _defaultCenter = LatLng(9.0192, 38.7525); // Addis Ababa

  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  late LatLng _selectedPosition;
  String _selectedAddress = '';

  @override
  void initState() {
    super.initState();
    _selectedPosition = widget.initialLocation ?? _defaultCenter;
    _selectedAddress = widget.initialAddress?.trim() ?? '';
    if (_selectedAddress.isNotEmpty) {
      _searchController.text = _selectedAddress;
    } else if (widget.initialLocation != null) {
      context.read<LocationSearchBloc>().add(
        LocationReverseGeocodeRequested(
          latitude: _selectedPosition.latitude,
          longitude: _selectedPosition.longitude,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _selectSuggestion(LocationSuggestion suggestion) async {
    final target = LatLng(suggestion.latitude, suggestion.longitude);
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedPosition = target;
      _selectedAddress = suggestion.displayName;
      _searchController.text = suggestion.displayName;
    });
    context.read<LocationSearchBloc>().add(const LocationSearchCleared());
    await _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: target, zoom: 15),
      ),
    );
  }

  void _onMapTap(LatLng position) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedPosition = position;
    });
    context.read<LocationSearchBloc>().add(
      LocationReverseGeocodeRequested(
        latitude: position.latitude,
        longitude: position.longitude,
      ),
    );
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _selectedAddress = '';
    });
    context.read<LocationSearchBloc>().add(const LocationSearchCleared());
  }

  void _confirm() {
    final address = _selectedAddress.isNotEmpty
        ? _selectedAddress
        : '${_selectedPosition.latitude.toStringAsFixed(5)}, ${_selectedPosition.longitude.toStringAsFixed(5)}';
    Navigator.of(context).pop(
      LocationSuggestion(
        displayName: address,
        latitude: _selectedPosition.latitude,
        longitude: _selectedPosition.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;

    return BlocConsumer<LocationSearchBloc, LocationSearchState>(
      listenWhen: (previous, current) =>
          previous.resolvedAddress != current.resolvedAddress &&
          current.resolvedAddress != null,
      listener: (context, state) {
        setState(() {
          _selectedAddress = state.resolvedAddress!;
          _searchController.text = state.resolvedAddress!;
        });
      },
      builder: (context, searchState) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            title: const Text('Select Location'),
          ),
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _selectedPosition,
                  zoom: 14,
                ),
                onMapCreated: (controller) => _mapController = controller,
                onTap: _onMapTap,
                myLocationButtonEnabled: false,
                markers: {
                  Marker(
                    markerId: const MarkerId('selected_location'),
                    position: _selectedPosition,
                    draggable: true,
                    onDragEnd: _onMapTap,
                  ),
                },
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Column(
                  children: [
                    Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {});
                          context.read<LocationSearchBloc>().add(
                            LocationQueryChanged(value),
                          );
                        },
                        decoration: InputDecoration(
                          hintText: 'Search location in Ethiopia...',
                          prefixIcon: Icon(Icons.search, color: primary),
                          suffixIcon: searchState.isSearching
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : (_searchController.text.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear location',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: _clearSearch,
                                    )
                                  : null),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    if (searchState.suggestions.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        constraints: const BoxConstraints(maxHeight: 220),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: searchState.suggestions.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = searchState.suggestions[index];
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.location_on_outlined,
                                color: primary,
                              ),
                              title: Text(
                                item.displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                              onTap: () => _selectSuggestion(item),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 16,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.place, color: primary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: searchState.isResolvingAddress
                                  ? const Text(
                                      'Resolving address...',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF64748B),
                                      ),
                                    )
                                  : Text(
                                      _selectedAddress.isNotEmpty
                                          ? _selectedAddress
                                          : 'Tap on the map to select a location',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_selectedPosition.latitude.toStringAsFixed(5)}, ${_selectedPosition.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: primary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _confirm,
                          child: const Text(
                            'Confirm Location',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
