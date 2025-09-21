import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_html/flutter_html.dart';
import 'dart:ui' as ui;

class InfoPage extends StatelessWidget {
  final String titleKey;
  final String bodyKey;
  final String? body2Key; // For about/privacy with extra content
  final IconData? icon;
  const InfoPage({
    required this.titleKey,
    required this.bodyKey,
    this.body2Key,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 400;
    final padding = isSmall ? 12.0 : 24.0;
    String title = tr(titleKey);
    String body = tr(bodyKey);
    String? body2 = body2Key != null ? tr(body2Key!) : null;
    final isArabic = context.locale.languageCode == 'ar';
    final align = isArabic ? TextAlign.right : TextAlign.left;
    final textDirection = isArabic
        ? ui.TextDirection.rtl
        : ui.TextDirection.ltr;

  

    // If tr() returns the key itself, treat as missing and show a friendly message
    if (title == titleKey) {
      title = isArabic ? 'لا يوجد محتوى متاح' : 'No content available';
    }
    if (body == bodyKey) {
      body = isArabic ? 'لا يوجد محتوى متاح' : 'No content available';
    }
    if (body2Key != null && body2 == body2Key) body2 = null;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2C2C54),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Hero(
            tag: 'info_page_title_$titleKey',
            child: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF2C2C54),
                fontWeight: FontWeight.bold,
                fontSize: 22,
                fontFamily: 'Tajawal',
              ),
              textAlign: align,
            ),
          ),
          centerTitle: true,
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, anim) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(anim),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: SingleChildScrollView(
            key: ValueKey(titleKey),
            padding: EdgeInsets.symmetric(
              horizontal: padding,
              vertical: padding + 8,
            ),
            child: Column(
              crossAxisAlignment: isArabic
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Html(
                  data: body2 ?? body,
                  style: {
                    'body': Style(
                      fontSize: FontSize(17),
                      direction: textDirection,
                      textAlign: align,
                      fontFamily: 'Tajawal',
                      color: Colors.black87,
                    ),
                    'li': Style(
                      fontSize: FontSize(17),
                      direction: textDirection,
                      textAlign: align,
                      fontFamily: 'Tajawal',
                      color: Colors.black87,
                    ),
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
