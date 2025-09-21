# 🔥 Firebase Setup Instructions for Flutter App

## 📋 **What's Already Done:**

✅ **Dependencies added** to `pubspec.yaml`:
- `firebase_core: ^2.24.2`
- `firebase_messaging: ^14.7.10`
- `firebase_analytics: ^10.8.0`
- `flutter_local_notifications: ^16.3.2`

✅ **Code implemented**:
- Firebase initialization in `main.dart`
- Comprehensive notification service
- Promotion support added
- Navigation routes configured
- Placeholder pages created

## 🔧 **What You Need to Do:**

### **Step 1: Get Firebase Configuration Files**

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Create/Select your project**
3. **Add your app**:
   - Click "Add app" → Select Android
   - Package name: `com.example.ecommerce_mobile`
   - Download `google-services.json`
4. **Add iOS app**:
   - Click "Add app" → Select iOS
   - Bundle ID: `com.example.ecommerceMobile`
   - Download `GoogleService-Info.plist`

### **Step 2: Replace Configuration Files**

**For Android:**
- Replace `android/app/google-services.json` with your downloaded file

**For iOS:**
- Replace `ios/Runner/GoogleService-Info.plist` with your downloaded file

### **Step 3: Install Dependencies**

Run in your Flutter project directory:
```bash
flutter pub get
```

### **Step 4: Test the Setup**

1. **Run the app**:
   ```bash
   flutter run
   ```

2. **Check Firebase initialization**:
   - Look for "FCM Token: [token]" in console
   - Check if "FCM token sent to server successfully" appears

3. **Test notifications**:
   - Send a test notification from Firebase Console
   - Or use your backend notification API

## 🎯 **Notification Features Added:**

### **✅ Promotion Support:**
- `subscribeToPromotions()` - Subscribe to promotion notifications
- `subscribeToUserNotifications(userId)` - User-specific notifications
- `subscribeToCategory(categoryId)` - Category-specific notifications

### **✅ Navigation Support:**
- Order details: `/order-details`
- Promotions: `/promotions`
- Delivery tracking: `/delivery-tracking`
- Product details: `/product-details`
- Product reviews: `/product-reviews`
- Category: `/category`

### **✅ Notification Types Handled:**
- `order` - Navigate to order details
- `promotion` - Navigate to promotions page
- `delivery` - Navigate to delivery tracking
- `review` - Navigate to product reviews
- `product` - Navigate to product details
- `category` - Navigate to category page

## 🚀 **How to Use:**

### **Subscribe to Notifications:**
```dart
// Subscribe to promotions
await NotificationService().subscribeToPromotions();

// Subscribe to user notifications
await NotificationService().subscribeToUserNotifications('user123');

// Subscribe to category notifications
await NotificationService().subscribeToCategory('electronics');
```

### **Send Test Notifications:**
From your backend, send notifications with:
```json
{
  "type": "promotion",
  "title": "Special Offer!",
  "body": "Get 20% off on electronics",
  "data": {
    "type": "promotion",
    "related_id": "promo123"
  }
}
```

## 🔍 **Troubleshooting:**

### **If notifications don't work:**
1. Check Firebase Console for correct configuration
2. Verify FCM token is being generated
3. Check server logs for token registration
4. Ensure app has notification permissions

### **If navigation doesn't work:**
1. Check if routes are properly defined
2. Verify navigator key is set correctly
3. Check notification data structure

## 📱 **Platform-Specific Notes:**

### **Android:**
- Google Services plugin added to build.gradle.kts
- Notification channel configured
- Background message handling implemented

### **iOS:**
- Firebase initialization added to AppDelegate.swift
- Permission requests configured
- Background message handling implemented

## ✅ **Verification Checklist:**

- [ ] Firebase project created
- [ ] `google-services.json` added to `android/app/`
- [ ] `GoogleService-Info.plist` added to `ios/Runner/`
- [ ] Dependencies installed (`flutter pub get`)
- [ ] App runs without errors
- [ ] FCM token generated and sent to server
- [ ] Test notification received
- [ ] Navigation works when tapping notifications

## 🎉 **You're Ready!**

Once you complete these steps, your Flutter app will be fully configured to receive and handle Firebase notifications, including promotions and other notification types! 