import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/theme/app_theme.dart';
import '../../core/models/product_model.dart';
import '../../core/services/product_service.dart';

class ProductEditModal extends StatefulWidget {
  final ProductModel product;
  final bool isOpen;
  final VoidCallback onClose;
  final Function(ProductModel) onSave;
  final bool isLoading;

  const ProductEditModal({
    super.key,
    required this.product,
    required this.isOpen,
    required this.onClose,
    required this.onSave,
    this.isLoading = false,
  });

  @override
  State<ProductEditModal> createState() => _ProductEditModalState();
}

class _ProductEditModalState extends State<ProductEditModal> {
  final ProductService _productService = ProductService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  // Form data
  late ProductModel _product;
  int _selectedCategoryId = 0;
  double _price = 0.0;
  int _stock = 0;
  bool _isNew = false;
  bool _isBestSelling = false;
  bool _isDealOffer = false;
  double? _originalPrice;
  double? _discountPercentage;
  DateTime? _discountStartDate;
  DateTime? _discountEndDate;

  // Media
  final List<File> _selectedImages = [];
  List<String> _imageUrls = [];
  List<Map<String, dynamic>> _existingMedia = [];

  // Categories
  List<Map<String, dynamic>> _categories = [];
  bool _isLoadingCategories = false;
  bool _isLoadingMedia = false;

  // Form validation
  final Map<String, String> _errors = {};
  bool _isSubmitting = false;

  // Media picker
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _initializeForm();
    _loadCategories();
    _loadProductMedia();
  }

  @override
  void didUpdateWidget(ProductEditModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product != widget.product) {
      _product = widget.product;
      _initializeForm();
      _loadProductMedia();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    _nameController.text = _product.name;
    _descriptionController.text = _product.description;
    _priceController.text = _product.price.toString();
    _price = _product.price;
    _stockController.text = _product.stock.toString();
    _stock = _product.stock;
    _selectedCategoryId =
        _product.categoryId ?? 0; // Use categoryId from ProductModel
    _imageUrls = _product.images
        .where((img) => img.startsWith('http'))
        .toList();

    // Initialize deal offer fields
    _isNew = _product.isNew;
    _isBestSelling = _product.isBestSelling;
    _isDealOffer = _product.isDealOffer;
    _originalPrice = _product.originalPrice;
    _discountPercentage = _product.discountPercentage;
    _discountStartDate = _product.discountStartDate;
    _discountEndDate = _product.discountEndDate;
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoadingCategories = true;
    });

    try {
      final categories = await _productService.getCategories();
      print('Loaded categories: $categories'); // Debug log
      print('Selected category ID: $_selectedCategoryId'); // Debug log

      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });

      // Validate that the selected category ID exists in the loaded categories
      if (_selectedCategoryId != 0 &&
          !categories.any((cat) => cat['category_id'] == _selectedCategoryId)) {
        print(
          'Category ID $_selectedCategoryId not found in categories, resetting to 0',
        ); // Debug log
        setState(() {
          _selectedCategoryId =
              0; // Reset to default if the selected category doesn't exist
        });
      }
    } catch (e) {
      print('Error loading categories: $e'); // Debug log
      setState(() {
        _isLoadingCategories = false;
        _selectedCategoryId = 0; // Reset on error
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'products.load_categories_error'.tr().replaceAll(
                '{error}',
                e.toString(),
              ),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _loadProductMedia() async {
    setState(() {
      _isLoadingMedia = true;
    });

    try {
      final media = await _productService.getProductMedia(_product.id);
      setState(() {
        _existingMedia = media;
        _isLoadingMedia = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMedia = false;
      });
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images.map((xFile) => File(xFile.path)));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'products.pick_images_error'.tr().replaceAll(
              '{error}',
              e.toString(),
            ),
          ),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingMedia(Map<String, dynamic> media) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('products.delete_media'.tr()),
        content: Text('products.delete_media_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _productService.deleteProductMedia(media['id']);
                setState(() {
                  _existingMedia.removeWhere((m) => m['id'] == media['id']);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('products.media_deleted'.tr()),
                    backgroundColor: AppTheme.success,
                  ),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'products.delete_media_error'.tr().replaceAll(
                        '{error}',
                        e.toString(),
                      ),
                    ),
                    backgroundColor: AppTheme.error,
                  ),
                );
              }
            },
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );
  }

  void _addImageUrl() {
    final TextEditingController urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('products.add_image_url'.tr()),
        content: TextField(
          controller: urlController,
          decoration: InputDecoration(
            labelText: 'products.image_url'.tr(),
            hintText: 'products.image_url_hint'.tr(),
          ),
          onSubmitted: (url) {
            if (url.isNotEmpty) {
              setState(() {
                _imageUrls.add(url);
              });
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('common.cancel'.tr()),
          ),
          TextButton(
            onPressed: () {
              final url = urlController.text.trim();
              if (url.isNotEmpty) {
                setState(() {
                  _imageUrls.add(url);
                });
                Navigator.pop(context);
              }
            },
            child: Text('common.add'.tr()),
          ),
        ],
      ),
    );
  }

  void _removeImageUrl(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  bool _validateForm() {
    _errors.clear();

    if (_nameController.text.trim().isEmpty) {
      _errors['name'] = 'products.name_required'.tr();
    }

    if (_priceController.text.isEmpty || _price <= 0) {
      _errors['price'] = 'products.price_required'.tr();
    }

    if (_selectedCategoryId == 0) {
      _errors['category'] = 'products.category_required'.tr();
    }

    setState(() {});
    return _errors.isEmpty;
  }

  Future<void> _submitForm() async {
    if (!_validateForm()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
            // Update product model
      final updatedProduct = _product.copyWith(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: _price,
        stock: _stock,
        categoryId: _selectedCategoryId,
        category: _categories.isNotEmpty
            ? _categories.firstWhere(
                    (cat) => cat['category_id'] == _selectedCategoryId,
                    orElse: () => {'name_en': 'General'},
                  )['name_en'] ??
                  'General'
            : 'General',
        images: [..._imageUrls, ..._selectedImages.map((file) => file.path)],
        updatedAt: DateTime.now(),
        isNew: _isNew,
        isBestSelling: _isBestSelling,
        isDealOffer: _isDealOffer,
        originalPrice: _originalPrice,
        discountPercentage: _discountPercentage,
        discountStartDate: _discountStartDate,
        discountEndDate: _discountEndDate,
      );

            // Update product
      final savedProduct = await _productService.editVendorProduct(
        _product.id,
        updatedProduct,
      );

            // Upload new media files if any
      if (_selectedImages.isNotEmpty) {
                for (final image in _selectedImages) {
          await _productService.uploadVendorProductMedia(
            savedProduct.id,
            image,
          );
        }
      }

      widget.onSave(savedProduct);
      widget.onClose();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('products.update_success'.tr()),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    } catch (e) {
                  if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'products.update_error'.tr().replaceAll('{error}', e.toString()),
            ),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen) return const SizedBox.shrink();

    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.9,
          constraints: BoxConstraints(maxWidth: 800, maxHeight: 900),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'products.edit_product'.tr(),
                        style: AppTheme.titleLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onClose,
                      icon: Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Information Section
                        _buildSectionHeader(
                          'products.product_information'.tr(),
                          Icons.shopping_bag,
                        ),
                        const SizedBox(height: 16),

                        // Name and Category
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                fillColor: Colors.white,

                                labelText: 'products.product_name'.tr(),
                                border: OutlineInputBorder(),
                                errorText: _errors['name'],
                              ),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<int>(
                              value: _selectedCategoryId == 0
                                  ? null
                                  : _selectedCategoryId,
                              decoration: InputDecoration(
                                fillColor: Colors.white,

                                labelText: 'products.category'.tr(),
                                border: OutlineInputBorder(),
                                errorText: _errors['category'],
                              ),
                              items: [
                                DropdownMenuItem<int>(
                                  value: null,
                                  child: Text(
                                    _isLoadingCategories
                                        ? 'common.loading'.tr()
                                        : 'products.select_category'.tr(),
                                  ),
                                ),
                                ..._categories.map((category) {
                                  print(
                                    'Category item: ${category['category_id']} - ${category['name_en']}',
                                  ); // Debug log
                                  return DropdownMenuItem<int>(
                                    value: category['category_id'] as int,
                                    child: Text(
                                      category['name_en'] ?? 'Unknown',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                print('Selected category: $value'); // Debug log
                                setState(() {
                                  _selectedCategoryId = value ?? 0;
                                });
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Price and Stock
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _priceController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  fillColor: Colors.white,

                                  labelText: 'products.price'.tr(),
                                  border: OutlineInputBorder(),
                                  errorText: _errors['price'],
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _price = double.tryParse(value) ?? 0.0;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _stockController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  fillColor: Colors.white,

                                  labelText: 'products.stock'.tr(),
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _stock = int.tryParse(value) ?? 0;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            fillColor: Colors.white,

                            labelText: 'products.description'.tr(),
                            border: OutlineInputBorder(),
                            alignLabelWithHint: true,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Special Categories Section
                        _buildSectionHeader(
                          'products.special_categories'.tr(),
                          Icons.star,
                        ),
                        const SizedBox(height: 16),

                        Wrap(
                          spacing: 16,
                          children: [
                            CheckboxListTile(
                              title: Text('products.new_product'.tr()),
                              value: _isNew,
                              onChanged: (value) {
                                setState(() {
                                  _isNew = value ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            CheckboxListTile(
                              title: Text('products.best_selling'.tr()),
                              value: _isBestSelling,
                              onChanged: (value) {
                                setState(() {
                                  _isBestSelling = value ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            CheckboxListTile(
                              title: Text('products.deal_offer'.tr()),
                              value: _isDealOffer,
                              onChanged: (value) {
                                setState(() {
                                  _isDealOffer = value ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          ],
                        ),

                        // Deal Offer Settings (only show if deal offer is checked)
                        if (_isDealOffer) ...[
                          const SizedBox(height: 16),
                          _buildSectionHeader(
                            'products.deal_offer_settings'.tr(),
                            Icons.local_offer,
                          ),
                          const SizedBox(height: 16),

                          // Original Price and Discount Percentage
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'products.original_price'.tr(),
                                    border: OutlineInputBorder(),
                                  ),
                                  controller: TextEditingController(
                                    text: _originalPrice?.toString() ?? '',
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      _originalPrice = double.tryParse(value);
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'products.discount_percentage'
                                        .tr(),
                                    border: OutlineInputBorder(),
                                  ),
                                  controller: TextEditingController(
                                    text: _discountPercentage?.toString() ?? '',
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      _discountPercentage = double.tryParse(
                                        value,
                                      );
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Discount Start and End Dates
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    labelText: 'products.discount_start_date'
                                        .tr(),
                                    border: OutlineInputBorder(),
                                    suffixIcon: Icon(Icons.calendar_today),
                                  ),
                                  controller: TextEditingController(
                                    text:
                                        _discountStartDate?.toString().split(
                                          ' ',
                                        )[0] ??
                                        '',
                                  ),
                                  onTap: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _discountStartDate ?? DateTime.now(),
                                      firstDate: DateTime.now(),
                                      lastDate: DateTime.now().add(
                                        Duration(days: 365),
                                      ),
                                    );
                                    if (date != null) {
                                      setState(() {
                                        _discountStartDate = date;
                                      });
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    labelText: 'products.discount_end_date'
                                        .tr(),
                                    border: OutlineInputBorder(),
                                    suffixIcon: Icon(Icons.calendar_today),
                                  ),
                                  controller: TextEditingController(
                                    text:
                                        _discountEndDate?.toString().split(
                                          ' ',
                                        )[0] ??
                                        '',
                                  ),
                                  onTap: () async {
                                    final date = await showDatePicker(
                                      context: context,
                                      initialDate:
                                          _discountEndDate ??
                                          _discountStartDate ??
                                          DateTime.now(),
                                      firstDate:
                                          _discountStartDate ?? DateTime.now(),
                                      lastDate: DateTime.now().add(
                                        Duration(days: 365),
                                      ),
                                    );
                                    if (date != null) {
                                      setState(() {
                                        _discountEndDate = date;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Media Section
                        _buildSectionHeader('products.media'.tr(), Icons.image),
                        const SizedBox(height: 16),

                        // All Media (Existing + New)
                        if (_isLoadingMedia)
                          Center(child: CircularProgressIndicator())
                        else ...[
                          // Existing Media
                          if (_existingMedia.isNotEmpty) ...[
                            Text(
                              'products.existing_media'.tr(),
                              style: AppTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 120,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _existingMedia.length,
                                itemBuilder: (context, index) {
                                  final media = _existingMedia[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Stack(
                                      children: [
                                        Container(
                                          width: 100,
                                          height: 100,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            color: Colors.grey[300],
                                          ),
                                          child: media['type'] == 'image'
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  child: Image.network(
                                                    media['url'],
                                                    fit: BoxFit.cover,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) {
                                                          return Icon(
                                                            Icons.image,
                                                            size: 32,
                                                          );
                                                        },
                                                  ),
                                                )
                                              : Icon(
                                                  Icons.video_file,
                                                  size: 32,
                                                ),
                                        ),
                                        Positioned(
                                          top: 4,
                                          right: 4,
                                          child: GestureDetector(
                                            onTap: () =>
                                                _removeExistingMedia(media),
                                            child: Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: 16,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // New Media
                          if (_selectedImages.isNotEmpty ||
                              _imageUrls.isNotEmpty) ...[
                            Text(
                              'products.new_media'.tr(),
                              style: AppTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 120,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    _selectedImages.length + _imageUrls.length,
                                itemBuilder: (context, index) {
                                  if (index < _selectedImages.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Stack(
                                        children: [
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              image: DecorationImage(
                                                image: FileImage(
                                                  _selectedImages[index],
                                                ),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: GestureDetector(
                                              onTap: () => _removeImage(index),
                                              child: Container(
                                                padding: EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } else {
                                    final urlIndex =
                                        index - _selectedImages.length;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: Stack(
                                        children: [
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              color: Colors.grey[300],
                                            ),
                                            child: Center(
                                              child: Text(
                                                'products.url_image'.tr(),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 4,
                                            right: 4,
                                            child: GestureDetector(
                                              onTap: () =>
                                                  _removeImageUrl(urlIndex),
                                              child: Container(
                                                padding: EdgeInsets.all(4),
                                                decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.close,
                                                  color: Colors.white,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ],

                        // Media Buttons
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _pickImages,
                              icon: Icon(Icons.photo_library),
                              label: Text('products.pick_images'.tr()),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: _addImageUrl,
                              icon: Icon(Icons.link),
                              label: Text('products.add_url'.tr()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Action Buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: widget.onClose,
                        child: Text('common.cancel'.tr()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text('products.save_changes'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 24),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primary,
          ),
        ),
      ],
    );
  }
}
