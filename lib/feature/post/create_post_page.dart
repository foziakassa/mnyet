import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mnyet/domain/model/category_model.dart';
import 'package:mnyet/domain/model/listing_model.dart';
import 'package:mnyet/domain/bloc/auth_bloc.dart';
import 'package:mnyet/domain/bloc/category_bloc.dart';
import 'package:mnyet/domain/bloc/category_event.dart';
import 'package:mnyet/domain/bloc/category_state.dart';
import 'package:mnyet/domain/bloc/listing_bloc.dart';
import 'package:mnyet/domain/bloc/listing_event.dart';
import 'package:mnyet/domain/bloc/listing_state.dart';
import 'package:mnyet/domain/bloc/location_search_bloc.dart';
import 'package:mnyet/domain/bloc/location_search_event.dart';
import 'package:mnyet/domain/bloc/location_search_state.dart';
import 'package:mnyet/feature/post/map_location_picker_page.dart';
import 'package:mnyet/repository/location_service.dart';
import 'package:mnyet/shared/constant/color.dart';

class _ServiceItemEntry {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  void dispose() {
    nameController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
  }
}

class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocationSearchBloc>(
      create: (_) => LocationSearchBloc(),
      child: const _CreatePostView(),
    );
  }
}

class _CreatePostView extends StatefulWidget {
  const _CreatePostView();

  @override
  State<_CreatePostView> createState() => _CreatePostViewState();
}

class _CreatePostViewState extends State<_CreatePostView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<_ServiceItemEntry> _serviceItems = [_ServiceItemEntry()];
  final List<XFile> _selectedImages = [];
  final ImagePicker _imagePicker = ImagePicker();

  GoogleMapController? _previewMapController;
  LatLng? _selectedLatLng;
  CategoryModel? _selectedCategory;
  CategoryModel? _selectedSubcategory;
  bool _showImageError = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    if (user != null && user.fullName.isNotEmpty) {
      _nameController.text = user.fullName;
    }
    final categoryBloc = context.read<CategoryBloc>();
    if (categoryBloc.state.categories.isEmpty) {
      categoryBloc.add(const CategoriesRequested());
    }
  }

  @override
  void dispose() {
    _previewMapController?.dispose();
    _nameController.dispose();
    _shopNameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    for (final item in _serviceItems) {
      item.dispose();
    }
    super.dispose();
  }

  void _onCategorySelected(CategoryModel? category) {
    setState(() {
      _selectedCategory = category;
      _selectedSubcategory = null;
    });
    if (category == null) {
      context.read<CategoryBloc>().add(const SubcategoriesCleared());
    } else {
      context.read<CategoryBloc>().add(
        SubcategoriesRequested(parentId: category.id),
      );
    }
  }

  Future<void> _applyLocationSuggestion(LocationSuggestion suggestion) async {
    final latLng = LatLng(suggestion.latitude, suggestion.longitude);
    FocusScope.of(context).unfocus();
    setState(() {
      _locationController.text = suggestion.displayName;
      _selectedLatLng = latLng;
    });
    context.read<LocationSearchBloc>().add(const LocationSearchCleared());
    await _previewMapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: latLng, zoom: 15),
      ),
    );
  }

  void _deleteLocation() {
    setState(() {
      _locationController.clear();
      _selectedLatLng = null;
    });
    context.read<LocationSearchBloc>().add(const LocationSearchCleared());
  }

  Future<void> _openMapPicker() async {
    final picked = await Navigator.of(context).push<LocationSuggestion>(
      MaterialPageRoute(
        builder: (_) => MapLocationPickerPage(
          initialLocation: _selectedLatLng,
          initialAddress: _locationController.text,
        ),
      ),
    );
    if (picked != null && mounted) {
      await _applyLocationSuggestion(picked);
    }
  }

  void _addServiceItem() {
    setState(() {
      _serviceItems.add(_ServiceItemEntry());
    });
  }

  void _removeServiceItem(int index) {
    if (_serviceItems.length <= 1) return;
    setState(() {
      final removed = _serviceItems.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _pickMultiImages() async {
    try {
      final picked = await _imagePicker.pickMultiImage(imageQuality: 85);
      if (picked.isNotEmpty && mounted) {
        setState(() {
          _selectedImages.addAll(picked);
          _showImageError = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open image gallery')),
      );
    }
  }

  Future<void> _pickCameraImage() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() {
          _selectedImages.add(picked);
          _showImageError = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open camera')),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  num _parsePrice(String raw) {
    final parsed = double.parse(raw.trim());
    if (parsed == parsed.roundToDouble()) {
      return parsed.toInt();
    }
    return parsed;
  }

  void _resetForm() {
    _shopNameController.clear();
    _locationController.clear();
    _descriptionController.clear();
    for (final item in _serviceItems) {
      item.dispose();
    }
    setState(() {
      _serviceItems
        ..clear()
        ..add(_ServiceItemEntry());
      _selectedImages.clear();
      _selectedLatLng = null;
      _selectedCategory = null;
      _selectedSubcategory = null;
      _showImageError = false;
    });
    context.read<CategoryBloc>().add(const SubcategoriesCleared());
    context.read<LocationSearchBloc>().add(const LocationSearchCleared());
  }

  void _submit() {
    final formValid = _formKey.currentState?.validate() ?? false;
    final hasImages = _selectedImages.isNotEmpty;
    setState(() => _showImageError = !hasImages);

    if (!formValid || !hasImages || _selectedCategory == null) return;

    final services = _serviceItems.map((entry) {
      return ListingServiceItemModel(
        name: entry.nameController.text.trim(),
        minPrice: _parsePrice(entry.minPriceController.text),
        maxPrice: _parsePrice(entry.maxPriceController.text),
        currency: 'ETB',
      );
    }).toList();

    context.read<ListingBloc>().add(
      ListingCreateRequested(
        categoryId: _selectedCategory!.id,
        subcategoryId: _selectedSubcategory?.id,
        name: _shopNameController.text.trim(),
        description: _descriptionController.text.trim(),
        serviceLocation: _locationController.text.trim(),
        services: services,
        images: List<XFile>.from(_selectedImages),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData prefixIcon,
    required Color primary,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
      prefixIcon: Icon(prefixIcon, color: const Color(0xFF64748B), size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700, width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = colors['primary']!;

    return BlocListener<ListingBloc, ListingState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == ListingStatus.success) {
          _resetForm();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message ?? 'Listing created successfully'),
              backgroundColor: Colors.green,
            ),
          );
          context.read<ListingBloc>().add(const ListingStatusReset());
        } else if (state.status == ListingStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Failed to create listing'),
              backgroundColor: Colors.red.shade700,
            ),
          );
          context.read<ListingBloc>().add(const ListingStatusReset());
        }
      },
      child: Container(
        color: const Color(0xFFF8FAFC),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Create Seller Post',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Share your shop or services, price ranges, location, and photos.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),

                // 1. Category, Subcategory, Name & Service/Shop Name
                BlocBuilder<CategoryBloc, CategoryState>(
                  builder: (context, categoryState) {
                    return _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Business Info',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              if (categoryState.isLoadingCategories)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Category'),
                          DropdownButtonFormField<CategoryModel>(
                            key: ValueKey(_selectedCategory?.id),
                            initialValue: _selectedCategory,
                            isExpanded: true,
                            decoration: _inputDecoration(
                              hintText: 'Select category',
                              prefixIcon: Icons.category_outlined,
                              primary: primary,
                            ),
                            items: categoryState.categories
                                .map(
                                  (category) => DropdownMenuItem(
                                    value: category,
                                    child: Text(category.name),
                                  ),
                                )
                                .toList(),
                            onChanged: _onCategorySelected,
                            validator: (value) {
                              if (value == null) {
                                return 'Please select a category';
                              }
                              return null;
                            },
                          ),
                          if (categoryState.isLoadingSubcategories) ...[
                            const SizedBox(height: 12),
                            const LinearProgressIndicator(minHeight: 2),
                          ] else if (categoryState.subcategories.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _fieldLabel('Subcategory'),
                            DropdownButtonFormField<CategoryModel>(
                              key: ValueKey(
                                'sub_${_selectedCategory?.id}_${_selectedSubcategory?.id}',
                              ),
                              initialValue: _selectedSubcategory,
                              isExpanded: true,
                              decoration: _inputDecoration(
                                hintText: 'Select subcategory',
                                prefixIcon: Icons.subdirectory_arrow_right,
                                primary: primary,
                              ),
                              items: categoryState.subcategories
                                  .map(
                                    (sub) => DropdownMenuItem(
                                      value: sub,
                                      child: Text(sub.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() => _selectedSubcategory = value);
                              },
                              validator: (value) {
                                if (categoryState.subcategories.isNotEmpty &&
                                    value == null) {
                                  return 'Please select a subcategory';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 14),
                          _fieldLabel('Name'),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: _inputDecoration(
                              hintText: 'Your full name',
                              prefixIcon: Icons.person_outline,
                              primary: primary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter your name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Service or Shop Name'),
                          TextFormField(
                            controller: _shopNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: _inputDecoration(
                              hintText: 'e.g. ProFix Mobile & Laptop Repair',
                              prefixIcon: Icons.storefront_outlined,
                              primary: primary,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter your service or shop name';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // 2. Location (Google Map + Ethiopia search on typing + Select from Map + Delete)
                BlocBuilder<LocationSearchBloc, LocationSearchState>(
                  builder: (context, searchState) {
                    return _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Location',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _openMapPicker,
                                icon: Icon(
                                  Icons.map_outlined,
                                  size: 18,
                                  color: primary,
                                ),
                                label: Text(
                                  'Select from Map',
                                  style: TextStyle(
                                    color: primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _fieldLabel('Search or enter location'),
                          TextFormField(
                            controller: _locationController,
                            onChanged: (value) {
                              setState(() {});
                              context.read<LocationSearchBloc>().add(
                                LocationQueryChanged(value),
                              );
                            },
                            decoration: _inputDecoration(
                              hintText: 'Search location in Ethiopia...',
                              prefixIcon: Icons.location_on_outlined,
                              primary: primary,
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
                                  : ((_locationController.text.isNotEmpty ||
                                            _selectedLatLng != null)
                                        ? IconButton(
                                            tooltip: 'Delete location',
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Color(0xFFE53935),
                                            ),
                                            onPressed: _deleteLocation,
                                          )
                                        : null),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter or select a location';
                              }
                              return null;
                            },
                          ),
                          if (searchState.suggestions.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              constraints: const BoxConstraints(maxHeight: 200),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: ListView.separated(
                                shrinkWrap: true,
                                physics: const ClampingScrollPhysics(),
                                itemCount: searchState.suggestions.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final item = searchState.suggestions[index];
                                  return ListTile(
                                    dense: true,
                                    leading: Icon(
                                      Icons.place_outlined,
                                      color: primary,
                                      size: 20,
                                    ),
                                    title: Text(
                                      item.displayName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    onTap: () => _applyLocationSuggestion(item),
                                  );
                                },
                              ),
                            ),
                          ],
                          if (_selectedLatLng != null) ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                height: 150,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    GoogleMap(
                                      initialCameraPosition: CameraPosition(
                                        target: _selectedLatLng!,
                                        zoom: 15,
                                      ),
                                      onMapCreated: (c) =>
                                          _previewMapController = c,
                                      scrollGesturesEnabled: false,
                                      zoomGesturesEnabled: false,
                                      zoomControlsEnabled: false,
                                      myLocationButtonEnabled: false,
                                      onTap: (_) => _openMapPicker(),
                                      markers: {
                                        Marker(
                                          markerId: const MarkerId(
                                            'post_location',
                                          ),
                                          position: _selectedLatLng!,
                                        ),
                                      },
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Material(
                                        color: Colors.white.withValues(
                                          alpha: 0.92,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          onTap: _deleteLocation,
                                          child: const Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.delete_outline,
                                                  size: 16,
                                                  color: Color(0xFFE53935),
                                                ),
                                                SizedBox(width: 4),
                                                Text(
                                                  'Delete',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFFE53935),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                // 3. Items / Services Sold + Price Range
                _sectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Products & Services',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _addServiceItem,
                            icon: Icon(Icons.add, size: 18, color: primary),
                            label: Text(
                              'Add Item',
                              style: TextStyle(
                                color: primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'List what your company or shop sells with a price range (ETB).',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_serviceItems.length, (index) {
                        final entry = _serviceItems[index];
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: index == _serviceItems.length - 1 ? 0 : 12,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Item #${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334155),
                                      ),
                                    ),
                                  ),
                                  if (_serviceItems.length > 1)
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      tooltip: 'Remove item',
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                        color: Color(0xFFE53935),
                                      ),
                                      onPressed: () =>
                                          _removeServiceItem(index),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: entry.nameController,
                                decoration: _inputDecoration(
                                  hintText: 'Item or service name',
                                  prefixIcon: Icons.sell_outlined,
                                  primary: primary,
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Enter item or service name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: entry.minPriceController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                      decoration: _inputDecoration(
                                        hintText: 'Min price',
                                        prefixIcon: Icons.payments_outlined,
                                        primary: primary,
                                      ),
                                      validator: (value) {
                                        final parsed = double.tryParse(
                                          value?.trim() ?? '',
                                        );
                                        if (parsed == null || parsed < 0) {
                                          return 'Valid min';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: entry.maxPriceController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.]'),
                                        ),
                                      ],
                                      decoration: _inputDecoration(
                                        hintText: 'Max price',
                                        prefixIcon: Icons.payments_outlined,
                                        primary: primary,
                                      ),
                                      validator: (value) {
                                        final max = double.tryParse(
                                          value?.trim() ?? '',
                                        );
                                        if (max == null || max < 0) {
                                          return 'Valid max';
                                        }
                                        final min = double.tryParse(
                                          entry.minPriceController.text.trim(),
                                        );
                                        if (min != null && max < min) {
                                          return 'Max >= min';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 4. Description
                _sectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText:
                              'Describe your services, opening hours, or products...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.all(14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE2E8F0),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: primary, width: 1.5),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: Colors.red.shade700),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Colors.red.shade700,
                              width: 1.5,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a description';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 5. One or Multiple Images
                _sectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Photos',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add one or more photos of your shop, products, or services.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickMultiImages,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.photo_library_outlined,
                                size: 18,
                              ),
                              label: const Text('Gallery'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _pickCameraImage,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(
                                Icons.camera_alt_outlined,
                                size: 18,
                              ),
                              label: const Text('Camera'),
                            ),
                          ),
                        ],
                      ),
                      if (_showImageError) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Please select at least one photo',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (_selectedImages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: List.generate(_selectedImages.length, (
                            index,
                          ) {
                            final image = _selectedImages[index];
                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: kIsWeb
                                      ? Image.network(
                                          image.path,
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(image.path),
                                          width: 88,
                                          height: 88,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: GestureDetector(
                                    onTap: () => _removeImage(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE53935),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Submit Button
                BlocBuilder<ListingBloc, ListingState>(
                  builder: (context, listingState) {
                    final isSubmitting = listingState.isSubmitting;
                    return FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: isSubmitting ? null : _submit,
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Publish Post',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
