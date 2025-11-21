import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/models/charger_model.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/listing_provider.dart';

class CreateListingScreen extends ConsumerStatefulWidget {
  const CreateListingScreen({super.key});

  @override
  ConsumerState<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends ConsumerState<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController();
  
  ChargerType _selectedChargerType = ChargerType.homeWallConnector;
  int _maxPowerKw = 11;
  List<String> _selectedAmenities = [];
  List<XFile> _selectedImages = [];
  Set<DateTime> _availableDates = {};

  final List<String> _availableAmenities = [
    'Covered Parking',
    'Security Camera',
    'Well Lit',
    '24/7 Access',
    'Near Amenities',
    'WiFi Available',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage();
    
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one photo')),
      );
      return;
    }

    final listingData = {
      'title': _titleController.text,
      'description': _descriptionController.text,
      'address': _addressController.text,
      'price_per_kwh': double.parse(_priceController.text),
      'charger_type': _selectedChargerType.toString().split('.').last,
      'max_power_kw': _maxPowerKw,
      'amenities': _selectedAmenities,
      'available_dates': _availableDates.map((d) => d.toIso8601String()).toList(),
    };

    await ref.read(listingProvider.notifier).createListing(
      listingData,
      _selectedImages,
    );

    final state = ref.read(listingProvider);
    
    if (mounted) {
      if (state.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.error!)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.successListing)),
        );
        context.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listingState = ref.watch(listingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.createListing),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'List Your Charger',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Share your charging station and earn money when you\'re not using it',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              
              const SizedBox(height: 24),
              
              // Basic Info
              _buildSectionTitle('Basic Information'),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Title',
                hint: 'e.g., Home Charger in Downtown',
                controller: _titleController,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              
              const SizedBox(height: 16),
              
              CustomTextField(
                label: 'Description',
                hint: 'Describe your charging location',
                controller: _descriptionController,
                maxLines: 4,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              
              const SizedBox(height: 24),
              
              // Location
              _buildSectionTitle('Location'),
              const SizedBox(height: 16),
              
              CustomTextField(
                label: AppStrings.chargerAddress,
                hint: 'Enter full address',
                controller: _addressController,
                prefixIcon: Icons.location_on,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              
              const SizedBox(height: 24),
              
              // Charger Details
              _buildSectionTitle('Charger Details'),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<ChargerType>(
                value: _selectedChargerType,
                decoration: const InputDecoration(
                  labelText: 'Charger Type',
                  prefixIcon: Icon(Icons.ev_station),
                ),
                items: ChargerType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getChargerTypeName(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedChargerType = value!;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              Text(
                'Max Power: $_maxPowerKw kW',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _maxPowerKw.toDouble(),
                min: 3,
                max: 22,
                divisions: 19,
                label: '$_maxPowerKw kW',
                activeColor: AppColors.teslaRed,
                onChanged: (value) {
                  setState(() {
                    _maxPowerKw = value.toInt();
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              CustomTextField(
                label: AppStrings.setPrice,
                hint: '0.00',
                controller: _priceController,
                prefixIcon: Icons.attach_money,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  if (double.tryParse(value!) == null) return 'Invalid price';
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Amenities
              _buildSectionTitle('Amenities'),
              const SizedBox(height: 16),
              
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableAmenities.map((amenity) {
                  final isSelected = _selectedAmenities.contains(amenity);
                  return FilterChip(
                    label: Text(amenity),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedAmenities.add(amenity);
                        } else {
                          _selectedAmenities.remove(amenity);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 24),
              
              // Photos
              _buildSectionTitle(AppStrings.uploadPhotos),
              const SizedBox(height: 16),
              
              if (_selectedImages.isNotEmpty)
                SizedBox(
                  height: 120,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length + 1,
                    itemBuilder: (context, index) {
                      if (index == _selectedImages.length) {
                        return _buildAddPhotoButton();
                      }
                      return _buildPhotoThumbnail(index);
                    },
                  ),
                )
              else
                _buildAddPhotoButton(),
              
              const SizedBox(height: 24),
              
              // Availability Calendar
              _buildSectionTitle(AppStrings.selectAvailability),
              const SizedBox(height: 16),
              
              Card(
                child: TableCalendar(
                  firstDay: DateTime.now(),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: DateTime.now(),
                  selectedDayPredicate: (day) => _availableDates.contains(day),
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      if (_availableDates.contains(selectedDay)) {
                        _availableDates.remove(selectedDay);
                      } else {
                        _availableDates.add(selectedDay);
                      }
                    });
                  },
                  calendarStyle: CalendarStyle(
                    selectedDecoration: const BoxDecoration(
                      color: AppColors.teslaRed,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.teslaRed.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Submit Button
              PrimaryButton(
                text: AppStrings.publish,
                onPressed: _submitListing,
                isLoading: listingState.isLoading,
                icon: Icons.publish,
              ),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }

  Widget _buildAddPhotoButton() {
    return InkWell(
      onTap: _pickImages,
      child: Container(
        width: 120,
        height: 120,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: AppColors.teslaGray.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.teslaGray.withOpacity(0.5),
            style: BorderStyle.solid,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, size: 40),
            SizedBox(height: 8),
            Text('Add Photo'),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(int index) {
    return Container(
      width: 120,
      height: 120,
      margin: const EdgeInsets.only(right: 8),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              _selectedImages[index].path,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.teslaGray,
                  child: const Icon(Icons.image),
                );
              },
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              icon: const Icon(Icons.close, color: AppColors.teslaWhite),
              onPressed: () => _removeImage(index),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                padding: const EdgeInsets.all(4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getChargerTypeName(ChargerType type) {
    switch (type) {
      case ChargerType.homeWallConnector:
        return 'Tesla Wall Connector';
      case ChargerType.mobileConnector:
        return 'Mobile Connector';
      case ChargerType.universalWallConnector:
        return 'Universal Wall Connector';
      case ChargerType.other:
        return 'Other';
    }
  }
}

