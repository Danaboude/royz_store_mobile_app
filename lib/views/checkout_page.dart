import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../blocs/checkout_bloc.dart';
import '../models/checkout_models.dart';
import '../services/checkout_service.dart';
import '../theme/app_theme.dart';
import '../blocs/cart_bloc.dart';
import '../services/user_service.dart';

class CheckoutPage extends StatelessWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = CheckoutForm(
      name: '',
      phone: '',
      countryCode: '+963',
      region: '', // Will be set to selected zone name
      address: '', // User input address
      addressDetails: '', // User input address details
      notes: '',
      paymentMethod: '',
    );
    return BlocProvider(
      create: (_) => CheckoutBloc(form),
      child: _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  final _couponController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int? _selectedAddressId;
  String? _error;
  List<AddressModel> _addresses = [];
  bool _loadingAddresses = true;
  String? _addressLoadError;
  bool _showOrderSummary = true;
  bool _showSuccessDialog = false;
  String? _orderNumber;
  
  // Delivery zones state
  List<DeliveryZone> _deliveryZones = [];
  bool _loadingZones = true;
  String? _zoneLoadError;
  DeliveryZone? _selectedZone;
  
  final List<String> _regions = [
    'Damascus',
    'Aleppo',
    'Homs',
    'Hama',
    'Latakia',
    'Tartus',
    'Daraa',
    'Deir ez-Zor',
    'Raqqa',
    'Hasakah',
    'Idlib',
    'Quneitra',
    'As-Suwayda',
  ];

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
    _fetchDeliveryZones();
  }

  Future<void> _fetchAddresses() async {
    setState(() => _loadingAddresses = true);
    try {
      print('[DEBUG] Fetching delivery addresses...');
      final addresses = await UserService().getDeliveryAddresses();
      print('[DEBUG] Addresses loaded: count = \'${addresses.length}\'');
      setState(() {
        _addresses = addresses;
        _loadingAddresses = false;
        _addressLoadError = null;
      });
    } catch (e) {
      print('[DEBUG] Failed to load addresses: $e');
      setState(() {
        _addresses = [];
        _loadingAddresses = false;
        _addressLoadError = e.toString();
      });
    }
  }

  Future<void> _fetchDeliveryZones() async {
    setState(() => _loadingZones = true);
    try {
      print('[DEBUG] Fetching delivery zones...');
      final zones = await CheckoutService().getDeliveryZones();
      print('[DEBUG] Zones loaded: count = \'${zones.length}\'');
      setState(() {
        _deliveryZones = zones;
        _loadingZones = false;
        _zoneLoadError = null;
        // Set default zone if available
        if (zones.isNotEmpty && _selectedZone == null) {
          _selectedZone = zones.first;
        }
      });
    } catch (e) {
      print('[DEBUG] Failed to load zones: $e');
      setState(() {
        _deliveryZones = [];
        _loadingZones = false;
        _zoneLoadError = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _couponController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CheckoutBloc>();
    final theme = Theme.of(context);
    final t = tr;
    print('[DEBUG] CheckoutPage build called');
    return Scaffold(
      appBar: AppBar(title: Text(tr('checkout.completeOrder'))),
      body: Stack(
        children: [
          BlocConsumer<CartBloc, CartState>(
            listener: (context, cartState) {
              if (cartState is CartError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(cartState.message)),
                );
              }
            },
            builder: (context, cartState) {
              print('[DEBUG] CartBloc state: ${cartState.runtimeType}');
              if (cartState is CartLoading) {
                print('[DEBUG] Cart is loading');
                return const Center(child: CircularProgressIndicator());
              }
              if (cartState is CartError) {
                print('[DEBUG] Cart error: ${cartState.message}');
                return Center(child: Text(cartState.message));
              }
              if (cartState is CartLoaded) {
                print(
                  '[DEBUG] Cart loaded: items=${cartState.items.length}, total=${cartState.total}',
                );
                final cartItems = cartState.items;
                final cartSubtotal = cartState.total;
                if (_loadingAddresses) {
                  print('[DEBUG] Addresses still loading');
                  return const Center(child: CircularProgressIndicator());
                }
                if (_addressLoadError != null) {
                  print('[DEBUG] Address load error: $_addressLoadError');
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 48),
                        SizedBox(height: 16),
                        Text(
                          tr('checkout.noAddressesFound'),
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 8),
                        Text(
                          _addressLoadError!,
                          style: TextStyle(color: Colors.red, fontSize: 13),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchAddresses,
                          child: Text(tr('common.retry') ?? 'Retry'),
                        ),
                      ],
                    ),
                  );
                }
                print('[DEBUG] About to build checkout form');
                return BlocConsumer<CheckoutBloc, CheckoutState>(
                  listener: (context, state) {
                    if (state is CouponApplied) {
                      _error = null;
                    } else if (state is CouponError) {
                      _error = state.message;
                    } else if (state is OrderSuccess) {
                      setState(() {
                        _showSuccessDialog = true;
                        _orderNumber = state.orderNumber;
                        _error = null;
                      });
                      
                      // Clear cart after successful order
                      context.read<CartBloc>().add(ClearCart());
                      
                      // Show success message
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr('checkout.cartCleared')),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    } else if (state is OrderError) {
                      _error = state.message;
                    }
                  },
                  builder: (context, state) {
                    final form = state is CheckoutInitial
                        ? state.form
                        : context.read<CheckoutBloc>().form;
                    CouponResult? coupon;
                    if (state is CouponApplied) {
                      coupon = state.coupon;
                    }
                    final discount = coupon?.discountPercentage != null ? cartSubtotal * (coupon!.discountPercentage! / 100) : 0.0;
                    final shipping = _selectedZone?.deliveryFee ?? 0.0;
                    final total = cartSubtotal - discount + shipping;
                    print('[DEBUG] Order summary: coupon=${coupon?.code}, discount=$discount, total=$total');
                    return Stack(
                      children: [
                        SingleChildScrollView(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Divider(),
                                Text(
                                  tr('checkout.billingDetails'),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: TextFormField(
                                        decoration: InputDecoration(
                                          labelText: tr('common.name'),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        initialValue: form.name,
                                        onChanged: (v) =>
                                            bloc.add(UpdateFormField('name', v)),
                                        // Removed validation since field is hidden
                                        validator: (v) => null,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 1,
                                      child: TextFormField(
                                        decoration: InputDecoration(
                                          labelText: tr('common.phone'),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        initialValue: form.phone,
                                        keyboardType: TextInputType.phone,
                                        onChanged: (v) =>
                                            bloc.add(UpdateFormField('phone', v)),
                                        validator: (v) => v == null || v.length < 8
                                            ? tr('common.invalidPhone')
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Hidden region and address inputs - removed from UI but kept for backend
                                // Region dropdown (hidden)
                              // Address field (visible)
                                TextFormField(
                                  decoration: InputDecoration(
                                    labelText: tr('common.address'),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  initialValue: form.address,
                                  onChanged: (v) =>
                                      bloc.add(UpdateFormField('address', v)),
                                  validator: (v) => v == null || v.isEmpty
                                      ? tr('common.pleaseFillAllFields')
                                      : null,
                                ),
                                // Address details field (hidden)
                              const SizedBox(height: 12),
                                // Delivery Zone Selection
                                if (_loadingZones)
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                else if (_zoneLoadError != null)
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.red),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.error_outline, color: Colors.red, size: 20),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            tr('checkout.failedToLoadZones', args: [_zoneLoadError!]),
                                            style: TextStyle(color: Colors.red),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: _fetchDeliveryZones,
                                          child: Text(tr('checkout.retry')),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (_deliveryZones.isNotEmpty)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr('checkout.deliveryZone'),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      DropdownButtonFormField<DeliveryZone>(
                                        value: _selectedZone != null && _deliveryZones.contains(_selectedZone) 
                                            ? _selectedZone 
                                            : (_deliveryZones.isNotEmpty ? _deliveryZones.first : null),
                                        items: _deliveryZones.map((zone) {
                                          return DropdownMenuItem<DeliveryZone>(
                                            value: zone,
                                            child: Text(
                                              '${zone.nameAr} - ${zone.deliveryFee.toStringAsFixed(0)} ل.س',
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (DeliveryZone? newZone) {
                                          setState(() {
                                            _selectedZone = newZone;
                                          });
                                          if (newZone != null) {
                                            // Always update with correct types as strings for bloc compatibility
                                            bloc.add(UpdateFormField('deliveryZoneId', newZone.zoneId.toString()));
                                            bloc.add(UpdateFormField('deliveryFee', newZone.deliveryFee.toString()));
                                            // Always update region to selected zone name (localized)
                                            //final zoneName = context.locale.languageCode == 'ar' ? newZone.nameAr : newZone.nameEn;
                                           // bloc.add(UpdateFormField('region', zoneName));
                                          }
                                        },
                                        decoration: InputDecoration(
                                          labelText: tr('checkout.selectDeliveryZone'),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null) {
                                            return tr('checkout.pleaseSelectDeliveryZone');
                                          }
                                          return null;
                                        },
                                      ),
                                      if (_selectedZone != null) ...[
                                        SizedBox(height: 8),
                                        Container(
                                          padding: EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: Colors.blue[50],
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.blue),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(Icons.info_outline, color: Colors.blue, size: 20),
                                              SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  tr('checkout.estimatedDeliveryTime', args: [_selectedZone!.estimatedDeliveryTime.toString()]),
                                                  style: TextStyle(color: Colors.blue[700]),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  )
                                else
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.orange),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.warning_amber_outlined, color: Colors.orange, size: 20),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            tr('checkout.noZonesAvailable'),
                                            style: TextStyle(color: Colors.orange[700]),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  decoration: InputDecoration(
                                    labelText: tr('checkout.notes'),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  initialValue: form.notes,
                                  onChanged: (v) =>
                                      bloc.add(UpdateFormField('notes', v)),
                                ),
                                const SizedBox(height: 18),
                                Divider(),
                                // Coupon section (move this above order summary)
                                Text(
                                  tr('cartSummary.coupon'),
                                  style: theme.textTheme.titleMedium,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _couponController,
                                        decoration: InputDecoration(
                                          labelText: tr('cartSummary.coupon'),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    ElevatedButton(
                                      onPressed: () async {
                                        final service = CheckoutService();
                                        print('[DEBUG] Coupon apply button pressed. Coupon: ${_couponController.text}, CartSubtotal: $cartSubtotal');
                                        final result = await service.validateCoupon(
                                          _couponController.text,
                                          cartSubtotal,
                                        );
                                        print('[DEBUG] Coupon API result: valid=${result.valid}, error=${result.error}, discount_percentage=${result.discountPercentage}');
                                        if (result.valid) {
                                          bloc.add(
                                            ApplyCoupon(_couponController.text, cartSubtotal),
                                          );
                                          setState(() {
                                            _error = null;
                                          });
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(tr('cartSummary.couponApplied')),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        } else {
                                          setState(() {
                                            _error = result.error ?? tr('cartSummary.invalidCoupon');
                                          });
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(result.error ?? tr('cartSummary.invalidCoupon')),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                          // Do not clear coupon from state, just show error
                                        }
                                      },
                                      child: Text(tr('cartSummary.applyCoupon')),
                                    ),
                                  ],
                                ),
                                // Coupon status badge
                                if (coupon != null && coupon.valid)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                                        SizedBox(width: 6),
                                        Text(tr('cartSummary.couponApplied'), style: TextStyle(color: Colors.green)),
                                      ],
                                    ),
                                  ),
                                if (_error != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.error_outline, color: Colors.red, size: 18),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            _error!,
                                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 18),
                                // Collapsible order summary (now below coupon)
                                GestureDetector(
                                  onTap: () => setState(() => _showOrderSummary = !_showOrderSummary),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('cartSummary.orderSummary'),
                                        style: theme.textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Icon(
                                        _showOrderSummary
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                      ),
                                    ],
                                  ),
                                ),
                                if (_showOrderSummary) ...[
                                  const SizedBox(height: 8),
                                  ...cartItems.map(
                                    (item) => ListTile(
                                      title: Text(item.name),
                                      trailing: Text(
                                        '${item.price * item.quantity} ل.س',
                                      ),
                                      subtitle: Text(
                                        '${tr('common.quantity')}: ${item.quantity}',
                                      ),
                                    ),
                                  ),
                                  Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('cartSummary.subtotal'),
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      Text('${cartSubtotal.toStringAsFixed(0)} ل.س'),
                                    ],
                                  ),
                                  if (discount > 0)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          tr('cartSummary.coupon'),
                                          style: theme.textTheme.bodyLarge?.copyWith(
                                            color: Colors.green,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              '-${discount.toStringAsFixed(0)} ل.س',
                                              style: TextStyle(color: Colors.green),
                                            ),
                                            if (coupon != null && coupon.code != null)
                                              Padding(
                                                padding: const EdgeInsets.only(left: 8.0),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.withOpacity(0.12),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    coupon.code!,
                                                    style: TextStyle(
                                                      color: Colors.green[900],
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('cartSummary.shipping'),
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      Text('${shipping.toStringAsFixed(0)} ل.س'),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        tr('cartSummary.totalLabel'),
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${total.toStringAsFixed(0)} ل.س',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                ],
                                const SizedBox(height: 18),
                                Divider(),
                                Text(
                                  tr('cartSummary.paymentMethod'),
                                  style: theme.textTheme.titleMedium,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: RadioListTile<String>(
                                        value: 'cash',
                                        groupValue: form.paymentMethod,
                                        onChanged: (v) => bloc.add(
                                          UpdateFormField('paymentMethod', v),
                                        ),
                                        title: Text(tr('cartSummary.cashOnDelivery')),
                                      ),
                                    ),
                                    // Expanded(
                                    //   child: RadioListTile<String>(
                                    //     value: 'syriatelMtn',
                                    //     groupValue: form.paymentMethod,
                                    //     onChanged: (v) => bloc.add(
                                    //       UpdateFormField('paymentMethod', v),
                                    //     ),
                                    //     title: Text(tr('cartSummary.syriatelMtn')),
                                    //   ),
                                    // ),
                                  ],
                                ),
                               if (form.paymentMethod == 'syriatelMtn') ...[
                                 const SizedBox(height: 12),
                                 TextFormField(
                                   decoration: InputDecoration(
                                     labelText: 'Payment Code',
                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                   ),
                                   keyboardType: TextInputType.number,
                                   onChanged: (v) => bloc.add(UpdateFormField('paymentCode', v)),
                                 ),
                                 const SizedBox(height: 12),
                                 TextFormField(
                                   decoration: InputDecoration(
                                     labelText: 'Payment Amount',
                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                   ),
                                   keyboardType: TextInputType.number,
                                   onChanged: (v) => bloc.add(UpdateFormField('paymentAmount', v)),
                                 ),
                                 const SizedBox(height: 12),
                                 TextFormField(
                                   decoration: InputDecoration(
                                     labelText: 'Wallet PIN',
                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                   ),
                                   obscureText: true,
                                   keyboardType: TextInputType.number,
                                   onChanged: (v) => bloc.add(UpdateFormField('walletPin', v)),
                                 ),
                               ],
                                const SizedBox(height: 80), // For sticky button space
                              ],
                            ),
                          ),
                        ),
                        // Sticky Place Order button
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_error != null && _error!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red[50],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.red),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.error_outline, color: Colors.red, size: 20),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _error!,
                                            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              Container(
                                color: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kPrimaryColor,
                                      foregroundColor: kWhite,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      textStyle: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final formValid = _formKey.currentState?.validate() ?? false;
                                      if (!formValid) {
                                        // Scroll to the first invalid input
                                        Future.delayed(Duration(milliseconds: 100), () {
                                          _scrollController.animateTo(
                                            0,
                                            duration: Duration(milliseconds: 400),
                                            curve: Curves.easeInOut,
                                          );
                                        });
                                        return;
                                      }
                                      
                                      try {
                                        // First, create delivery address like web checkout does
                                        final addressResponse = await UserService().createDeliveryAddress({
                                          'address': '${form.address}, ${form.addressDetails}, ${form.region}',
                                          'phone': form.phone,
                                        });
                                        
                                        if (addressResponse == null) {
                                          setState(() {
                                            _error = tr('checkout.failedToCreateAddress');
                                          });
                                          return;
                                        }
                                        
                                        // Transform payment method to match backend expectations
                                        final transformedPaymentMethod = form.paymentMethod == 'syriatelMtn' ? 'transfer' : form.paymentMethod;
                                        
                                        // Convert cart items to the format expected by the backend
                                        final cartItems = cartState.items.map((item) {
                                          // Log the item structure to debug
                                          print('[DEBUG] Cart item structure: $item');
                                          
                                          // Extract price from the item - CartItem already has price
                                          final productPrice = item.price;
                                          final productName = item.name;
                                          final finalPrice = item.price; // Use the same price as final_price
                                          
                                          // Ensure we have a valid price
                                          if (productPrice <= 0) {
                                            print('[DEBUG] Invalid product price for item: $item');
                                            return null;
                                          }
                                          
                                          return {
                                            'product_id': item.id,
                                            'quantity': item.quantity,
                                            'product_price': productPrice,
                                            'product_name': productName,
                                            'final_price': finalPrice,
                                          };
                                        })
                                        .where((item) => item != null)
                                        .map((item) => item as Map<String, dynamic>)
                                        .toList();
                                        
                                        // Update form with the created address ID and cart items
                                        bloc.add(UpdateFormField('deliveryAddressId', addressResponse['address_id']));
                                        bloc.add(UpdateFormField('cartItems', cartItems));
                                        
                                        // Submit order with the created address
                                        bloc.add(SubmitOrderWithPaymentMethod(transformedPaymentMethod));
                                      } catch (e) {
                                        setState(() {
                                          _error = tr('checkout.errorCreatingAddress', args: [e.toString()]);
                                        });
                                      }
                                    },
                                    child: Text(tr('checkout.placeOrder')),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              }
              print('[DEBUG] CartBloc state not recognized, showing loader');
              return const Center(child: CircularProgressIndicator());
            },
          ),
          // Modern Success Dialog
          if (_showSuccessDialog)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  margin: EdgeInsets.all(20),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 50,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        tr('checkout.orderSuccess'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      Text(
                        tr('checkout.orderNumber'),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                        ),
                        child: Text(
                          '#${_orderNumber ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      Text(
                        tr('checkout.continueShopping'),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _showSuccessDialog = false;
                            });
                            // Close checkout page and navigate to home
                            Navigator.of(context).popUntil((route) => route.isFirst);
                          },
                          child: Text(
                            tr('checkout.continueShopping'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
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
  }
}

// Progress indicator widgets
class _StepCircle extends StatelessWidget {
  final bool active;
  final String label;
  const _StepCircle({required this.active, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: active ? kPrimaryColor : Colors.grey[300],
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check, color: Colors.white, size: 16),
        ),
        SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10)),
      ],
    );
  }
}

class _StepDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 32, height: 2, color: Colors.grey[300]);
  }
}
