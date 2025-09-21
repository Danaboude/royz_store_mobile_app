import 'package:ecommerce_mobile/core/theme/app_theme.dart';
import 'package:ecommerce_mobile/views/home_page.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';


class ReviewScreen extends StatefulWidget {
    final VoidCallback onNext;

  const ReviewScreen({super.key, required this.onNext});

  @override
  _ReviewScreenState createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to the homepage after 4 seconds
    Future.delayed(Duration(seconds: 4), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr("reviewTitle"),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C2C54),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          Text(
            tr("accountUnderReview"),
            style: TextStyle(
              fontSize: 18,
              color: Color(0xFF2C2C54),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: widget.onNext,
            child: Text(tr("goToHome")),
          ),
        ],
      ),
    );
  }
}