import 'package:flutter/material.dart';
import '../../presentation/models/product_model.dart';
import '../../core/theme/app_theme.dart';

class AddProductBottomSheet extends StatefulWidget {
  final Product? product;
  final Function(Product) onProductCreated;

  const AddProductBottomSheet({
    super.key,
    this.product,
    required this.onProductCreated,
  });

  @override
  State<AddProductBottomSheet> createState() => _AddProductBottomSheetState();
}

class _AddProductBottomSheetState extends State<AddProductBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _discountPercentageController = TextEditingController();
  
  bool _isLoading = false;
  bool _isNew = false;
  bool _isBestSelling = false;
  bool _isDealOffer = false;
  int _selectedCategoryId = 14;
  DateTime? _discountStartDate;
  DateTime? _discountEndDate;
  String? _selectedImageUrl;
  final List<String> _imageUrls = [];
  final List<String> _videoUrls = [];
  
  // Subscription status
  bool _hasSubscription = false;
  final bool _subscriptionExpired = false;
  int _productLimit = 0;
  int _currentProducts = 0;

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _loadSubscriptionStatus();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _originalPriceController.dispose();
    _discountPercentageController.dispose();
    super.dispose();
  }

  void _initializeForm() {
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _stockController.text = widget.product!.stockQuantity.toString();
      _selectedCategoryId = widget.product!.categoryId ?? 14;
      _isNew = widget.product!.isNew;
      _isBestSelling = widget.product!.isBestSelling;
      _isDealOffer = widget.product!.isDealOffer;
      _selectedImageUrl = widget.product!.primaryImageUrl;
      
      if (widget.product!.comparePrice != null) {
        _originalPriceController.text = widget.product!.comparePrice!.toString();
      }
      if (widget.product!.discountPercentageValue != null) {
        _discountPercentageController.text = widget.product!.discountPercentageValue!.toString();
      }
      if (widget.product!.discountStartDate != null) {
        _discountStartDate = widget.product!.discountStartDate;
      }
      if (widget.product!.discountEndDate != null) {
        _discountEndDate = widget.product!.discountEndDate;
      }
    } else {
      _stockController.text = '1';
    }
  }

  Future<void> _loadSubscriptionStatus() async {
    // TODO: Implement subscription status check
    setState(() {
      _hasSubscription = true;
      _productLimit = 100;
      _currentProducts = 5;
    });
  }

  bool _canAddProduct() {
    if (widget.product != null) return true;
    
    if (!_hasSubscription) {
      _showSubscriptionAlert('You need to subscribe to a package to add products.');
      return false;
    }
    
    if (_subscriptionExpired) {
      _showSubscriptionAlert('Your subscription has expired. Please renew to continue adding products.');
      return false;
    }
    
    if (_productLimit > 0 && _currentProducts >= _productLimit) {
      _showSubscriptionAlert('You have reached your maximum allowed products. Please upgrade your subscription to add more.');
      return false;
    }
    
    return true;
  }

  void _showSubscriptionAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Subscription Required'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_canAddProduct()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Create product data
      final productData = {
        'name': _nameController.text,
        'description': _descriptionController.text,
        'price': double.parse(_priceController.text),
        'stock': int.parse(_stockController.text),
        'category_id': _selectedCategoryId,
        'is_new': _isNew,
        'is_best_selling': _isBestSelling,
        'is_deal_offer': _isDealOffer,
        'image_url': _selectedImageUrl,
        'image_urls': _imageUrls,
        'video_urls': _videoUrls,
      };

      if (_isDealOffer) {
        if (_originalPriceController.text.isNotEmpty) {
          productData['original_price'] = double.parse(_originalPriceController.text);
        }
        if (_discountPercentageController.text.isNotEmpty) {
          productData['discount_percentage'] = double.parse(_discountPercentageController.text);
        }
        if (_discountStartDate != null) {
          productData['discount_start_date'] = _discountStartDate!.toIso8601String();
        }
        if (_discountEndDate != null) {
          productData['discount_end_date'] = _discountEndDate!.toIso8601String();
        }
      }

      // Create a mock product for now (replace with actual API call)
      final newProduct = Product(
        weight: 0.0,
        tags: [],
        id: widget.product?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        stockQuantity: int.parse(_stockController.text),
        status: ProductStatus.active,
        category: ProductCategory.electronics,
        primaryImageUrl: _selectedImageUrl,
        isNew: _isNew,
        isBestSelling: _isBestSelling,
        isDealOffer: _isDealOffer,
        comparePrice: _originalPriceController.text.isNotEmpty 
            ? double.tryParse(_originalPriceController.text) 
            : null,
        discountPercentageValue: _discountPercentageController.text.isNotEmpty 
            ? double.tryParse(_discountPercentageController.text) 
            : null,
        discountStartDate: _discountStartDate,
        discountEndDate: _discountEndDate,
        createdAt: DateTime.now(),
        vendorId: 'current_vendor_id',
      );

      widget.onProductCreated(newProduct);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.product != null ? 'Product updated successfully!' : 'Product created successfully!'),
          backgroundColor: AppTheme.success,
        ),
      );
    } catch (e) {
      String errorMessage = 'Failed to save product';
      if (e.toString().contains('403')) {
        errorMessage = 'You have reached your product limit. Please upgrade your subscription.';
      } else if (e.toString().contains('401')) {
        errorMessage = 'Authentication failed. Please log in again.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    
    return Container(
      height: screenHeight * 0.9,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  widget.product != null ? 'Edit Product' : 'Add New Product',
                  style: AppTheme.headlineSmall,
                ),
                Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Information
                    _buildSection(
                      title: 'Product Information',
                      icon: Icons.inventory,
                      children: [
                        _buildTextField(
                          controller: _nameController,
                          label: 'Product Name *',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Product name is required';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _priceController,
                          label: 'Price *',
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Price is required';
                            }
                            if (double.tryParse(value) == null || double.parse(value) <= 0) {
                              return 'Price must be greater than 0';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _stockController,
                          label: 'Stock',
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          maxLines: 3,
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Special Categories
                    _buildSection(
                      title: 'Special Categories',
                      icon: Icons.local_offer,
                      children: [
                        _buildCheckbox(
                          value: _isNew,
                          onChanged: (value) => setState(() => _isNew = value!),
                          label: 'New Product',
                        ),
                        _buildCheckbox(
                          value: _isBestSelling,
                          onChanged: (value) => setState(() => _isBestSelling = value!),
                          label: 'Best Selling',
                        ),
                        _buildCheckbox(
                          value: _isDealOffer,
                          onChanged: (value) => setState(() => _isDealOffer = value!),
                          label: 'Deal Offer',
                        ),
                      ],
                    ),

                    if (_isDealOffer) ...[
                      SizedBox(height: 16),
                      _buildSection(
                        title: 'Deal Offer Settings',
                        icon: Icons.percent,
                        children: [
                          _buildTextField(
                            controller: _originalPriceController,
                            label: 'Original Price',
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 16),
                          _buildTextField(
                            controller: _discountPercentageController,
                            label: 'Discount Percentage (%)',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value != null && value.isNotEmpty) {
                                final discount = double.tryParse(value);
                                if (discount == null || discount < 0 || discount > 100) {
                                  return 'Discount must be between 0 and 100';
                                }
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ],

                    SizedBox(height: 16),

                    // Media
                    _buildSection(
                      title: 'Media',
                      icon: Icons.image,
                      children: [
                        _buildTextField(
                          controller: TextEditingController(text: _selectedImageUrl ?? ''),
                          label: 'Main Image URL',
                          onChanged: (value) => _selectedImageUrl = value,
                        ),
                        SizedBox(height: 16),
                        
                        // Image URLs
                        Text('Additional Images', style: AppTheme.titleSmall),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ..._imageUrls.map((url) => Chip(
                              label: Text(url.length > 20 ? '${url.substring(0, 20)}...' : url),
                              onDeleted: () => setState(() => _imageUrls.remove(url)),
                            )),
                          ],
                        ),
                        SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _addImageUrl,
                          icon: Icon(Icons.add),
                          label: Text('Add Image URL'),
                        ),
                        
                        SizedBox(height: 16),
                        
                        // Video URLs
                        Text('Videos', style: AppTheme.titleSmall),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            ..._videoUrls.map((url) => Chip(
                              label: Text(url.length > 20 ? '${url.substring(0, 20)}...' : url),
                              onDeleted: () => setState(() => _videoUrls.remove(url)),
                            )),
                          ],
                        ),
                        SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: _addVideoUrl,
                          icon: Icon(Icons.add),
                          label: Text('Add Video URL'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Action Buttons
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveProduct,
                    child: _isLoading
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              SizedBox(width: 8),
                              Text('Saving...'),
                            ],
                          )
                        : Text(widget.product != null ? 'Update Product' : 'Add Product'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppTheme.primary, size: 24),
                SizedBox(width: 8),
                Text(
                  title,
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int? maxLines,
    String? Function(String?)? validator,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      maxLines: maxLines ?? 1,
      validator: validator,
      onChanged: onChanged,
    );
  }

  Widget _buildCheckbox({
    required bool value,
    required Function(bool?)? onChanged,
    required String label,
  }) {
    return CheckboxListTile(
      title: Text(label),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }

  Future<void> _addImageUrl() async {
    final TextEditingController urlController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Image URL'),
        content: TextField(
          controller: urlController,
          decoration: InputDecoration(
            hintText: 'Enter image URL',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (urlController.text.isNotEmpty) {
                setState(() {
                  _imageUrls.add(urlController.text);
                });
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _addVideoUrl() async {
    final TextEditingController urlController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Video URL'),
        content: TextField(
          controller: urlController,
          decoration: InputDecoration(
            hintText: 'Enter video URL',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (urlController.text.isNotEmpty) {
                setState(() {
                  _videoUrls.add(urlController.text);
                });
                Navigator.pop(context);
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
} 