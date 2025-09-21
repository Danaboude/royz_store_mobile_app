import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class PromotionsPage extends StatelessWidget {
  const PromotionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(t('promotions.title')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(Icons.local_offer, color: Colors.orange),
              title: Text('Special Discount'),
              subtitle: Text('Get 20% off on all electronics'),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigate to specific promotion
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.flash_on, color: Colors.red),
              title: Text('Flash Sale'),
              subtitle: Text('Limited time offers'),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigate to flash sale
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.card_giftcard, color: Colors.green),
              title: Text('Free Shipping'),
              subtitle: Text('Free shipping on orders over \$50'),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigate to shipping promotion
              },
            ),
          ),
        ],
      ),
    );
  }
} 