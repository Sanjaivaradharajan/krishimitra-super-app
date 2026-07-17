import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/product_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';

/// Lets a farmer post a new marketplace listing: picks images from
/// gallery/camera, fills in product details, uploads images to
/// Firebase Storage, then writes the listing document to Firestore.
class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String _category = AppConstants.productCategories.first;
  String _unit = 'kg';
  final List<XFile> _pickedImages = [];
  final Map<String, Uint8List> _imagePreviews = {};
  bool _isSubmitting = false;

  final _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isEmpty) return;
      for (final image in images) {
        final bytes = await image.readAsBytes();
        _imagePreviews[image.path] = bytes;
      }
      setState(() => _pickedImages.addAll(images));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open image picker: $e')),
      );
    }
  }

  void _removeImage(XFile image) {
    setState(() {
      _pickedImages.remove(image);
      _imagePreviews.remove(image.path);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_pickedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one product image')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final user = auth.userModel;
    if (user == null) return;

    setState(() => _isSubmitting = true);

    try {
      final productService = ProductService();
      final imageUrls = await productService.uploadImages(
        uid: user.uid,
        images: _pickedImages,
      );

      final product = ProductModel(
        id: '',
        sellerId: user.uid,
        sellerName: user.name,
        sellerPhone: user.phone,
        name: _nameController.text.trim(),
        category: _category,
        price: double.parse(_priceController.text.trim()),
        quantity: double.parse(_quantityController.text.trim()),
        unit: _unit,
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim().isEmpty
            ? user.location
            : _locationController.text.trim(),
        imageUrls: imageUrls,
        createdAt: DateTime.now(),
      );

      await productService.createProduct(product);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product posted to the marketplace!')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not post product: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post a Product')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Photos',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                _buildImagePicker(),
                const SizedBox(height: 20),

                Text(
                  'Category',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _buildCategoryDropdown(),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _nameController,
                  label: 'Product Name',
                  hint: 'e.g. Organic Tomatoes',
                  prefixIcon: Icons.local_florist_outlined,
                  validator: (v) => Validators.required(v, field: 'Product name'),
                ),
                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _priceController,
                        label: 'Price (₹)',
                        hint: '0.00',
                        prefixIcon: Icons.currency_rupee,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: Validators.price,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _quantityController,
                        label: 'Quantity',
                        hint: '0',
                        prefixIcon: Icons.scale_outlined,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: Validators.quantity,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildUnitSelector(),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Describe the quality, harvest date, etc.',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 4,
                  validator: (v) => Validators.required(v, field: 'Description'),
                ),
                const SizedBox(height: 16),

                AppTextField(
                  controller: _locationController,
                  label: 'Location (optional — defaults to your profile)',
                  hint: 'Village / District, State',
                  prefixIcon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 28),

                PrimaryButton(
                  label: 'Post Product',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                  icon: Icons.check_circle_outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return SizedBox(
      height: 90,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._pickedImages.map((image) {
            final bytes = _imagePreviews[image.path];
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: bytes != null
                        ? Image.memory(bytes, width: 90, height: 90, fit: BoxFit.cover)
                        : Container(width: 90, height: 90, color: AppColors.lightBorder),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => _removeImage(image),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(3),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.08),
                border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.4)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_a_photo_outlined, color: AppColors.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _category,
      items: AppConstants.productCategories
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => _category = value);
      },
      decoration: const InputDecoration(),
    );
  }

  Widget _buildUnitSelector() {
    const units = ['kg', 'quintal', 'ton', 'liter', 'dozen', 'piece'];
    return Wrap(
      spacing: 8,
      children: units.map((u) {
        final selected = _unit == u;
        return ChoiceChip(
          label: Text(u),
          selected: selected,
          onSelected: (_) => setState(() => _unit = u),
          selectedColor: AppColors.primaryGreen.withValues(alpha: 0.15),
          labelStyle: TextStyle(
            color: selected ? AppColors.primaryGreen : AppColors.textSecondaryLight,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
          side: BorderSide(
            color: selected ? AppColors.primaryGreen : AppColors.lightBorder,
          ),
        );
      }).toList(),
    );
  }
}
