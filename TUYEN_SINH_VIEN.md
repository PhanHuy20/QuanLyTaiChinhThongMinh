# 📱 ĐỒ ÁN FLUTTER: HỆ THỐNG QUẢN LÝ CHI TIÊU THÔNG MINH

## 🎯 THÔNG TIN CHUNG

**Tiêu đề:** Phát triển ứng dụng quản lý chi tiêu cá nhân trên nền tảng Flutter với tích hợp Firebase Backend

**Mô tả ngắn gọn (70-200 ký tự):**
Ứng dụng quản lý chi tiêu cá nhân đầy đủ tính năng với Firebase backend. Hỗ trợ theo dõi chi tiêu, quản lý ngân sách theo danh mục, thống kê báo cáo trực quan, chuyển số dư tháng trước, thông báo thông minh, upload ảnh hóa đơn. Giao diện hiện đại Material Design 3, hỗ trợ Dark/Light mode, responsive đa nền tảng.

---

## 📋 MÔ TẢ CHI TIẾT DỰ ÁN

### **Tổng quan:**
Đây là một dự án đồ án Flutter hoàn chỉnh với kiến trúc MVVM rõ ràng, sử dụng Provider cho state management. Ứng dụng hỗ trợ đa người dùng với Firebase Authentication, Cloud Firestore database, và tích hợp Cloudinary để lưu trữ ảnh hóa đơn. Hệ thống thông báo thông minh với WorkManager cho background tasks, hỗ trợ cả Android và iOS.

### **Kiến trúc & Công nghệ:**
- **Frontend:** Flutter 3.9.2+, Dart 3.0.0+
- **State Management:** Provider pattern (ChangeNotifier)
- **Navigation:** MaterialApp với custom NavigationHelper
- **Backend:** Firebase (Auth, Firestore, Messaging)
- **Cloud Storage:** Cloudinary API
- **UI/UX:** Material Design 3, flutter_screenutil responsive
- **Biểu đồ:** fl_chart
- **Local Storage:** SharedPreferences
- **Notifications:** flutter_local_notifications + WorkManager
- **Image Handling:** image_picker, dio

---

## 🚀 TÍNH NĂNG CHÍNH

### **1. Authentication (Xác thực người dùng)**
- ✅ Đăng ký/Đăng nhập với Email & Password
- ✅ Quên mật khẩu (Email reset)
- ✅ Quản lý profile cá nhân
- ✅ Multi-user support (mỗi user dữ liệu riêng biệt)

### **2. Quản lý Chi tiêu**
- ✅ Thêm/Sửa/Xóa chi tiêu với validation đầy đủ
- ✅ Phân loại theo danh mục tùy chỉnh
- ✅ Upload nhiều ảnh hóa đơn (Cloudinary)
- ✅ Tìm kiếm và lọc chi tiêu theo nhiều tiêu chí
- ✅ Lịch sử chi tiêu real-time với Firestore stream
- ✅ Quick add menu với categories phổ biến

### **3. Quản lý Ngân sách**
- ✅ Tạo ngân sách theo danh mục và theo tháng
- ✅ Theo dõi chi tiêu vs ngân sách real-time
- ✅ Cảnh báo khi sắp hết hoặc vượt ngân sách
- ✅ Chuyển số dư tháng trước tự động sang tháng mới
- ✅ Thu nhập bổ sung
- ✅ Tích hợp số dư tháng trước vào tổng ngân sách hiển thị

### **4. Dashboard & Thống kê**
- ✅ Dashboard tổng quan với Quick Actions
- ✅ Biểu đồ chi tiêu theo tháng/năm (fl_chart)
- ✅ Thống kê chi tiêu theo danh mục
- ✅ So sánh chi tiêu các tháng
- ✅ Smart Insights tự động
- ✅ Báo cáo xuất dữ liệu

### **5. Thông báo Thông minh**
- ✅ Chào buổi sáng hàng ngày lúc 7:00 AM
- ✅ Nhắc nhở ghi chi tiêu tối 8:00 PM
- ✅ Cảnh báo ngân sách khi chi tiêu vượt ngưỡng
- ✅ Tóm tắt tuần tự động Chủ nhật
- ✅ Background tasks với WorkManager
- ✅ Cá nhân hóa thông báo dựa trên hành vi người dùng

### **6. Settings & Personalization**
- ✅ Dark/Light mode
- ✅ Cài đặt thông báo chi tiết (giờ nhắc nhở, ngưỡng cảnh báo)
- ✅ Quản lý danh mục tùy chỉnh
- ✅ Sao lưu & khôi phục dữ liệu
- ✅ Responsive design đa nền tảng

---

## 🗂️ CẤU TRÚC DỰ ÁN

```
lib/
├── core/
│   ├── constants/              # App constants
│   ├── providers/              # State management (Auth, Expense, Notification)
│   ├── services/               # Business logic
│   │   ├── auth_service.dart
│   │   ├── expense_service.dart
│   │   ├── budget_service.dart
│   │   ├── category_service.dart
│   │   ├── cloudinary_service.dart
│   │   ├── notification_service.dart
│   │   └── smart_notification_service.dart
│   └── utils/                  # Helper functions
├── data/
│   └── models/                 # Data models
│       ├── expense_model.dart
│       ├── budget_model.dart
│       ├── category_model.dart
│       └── notification_settings.dart
├── presentation/
│   ├── screens/                # UI Screens
│   │   ├── auth/              # Login, Register, Forgot Password
│   │   ├── budget/            # Budget management
│   │   ├── expense/           # Expense CRUD
│   │   └── main/              # Home, Reports, Settings
│   └── widgets/               # Reusable components
│       ├── budget/            # Budget cards
│       └── expense/           # Expense cards
└── main.dart                  # Entry point
```

---

## ⚙️ HƯỚNG DẪN CẤU HÌNH

### **1. Cấu hình Firebase**

#### **A. Tạo Firebase Project**
1. Truy cập [Firebase Console](https://console.firebase.google.com)
2. Tạo project mới và đặt tên
3. Bật Authentication → Email/Password method
4. Tạo Cloud Firestore Database (mode: Production)
5. Tạo Firebase Messaging (nếu cần push notifications)

#### **B. Thêm ứng dụng vào Firebase**
- **Android:** Thêm Android app → Package name: `com.example.expense_management` → Tải `google-services.json` → Đặt vào `android/app/`
- **iOS:** Thêm iOS app → Bundle ID → Tải `GoogleService-Info.plist` → Đặt vào `ios/Runner/`

#### **C. Cấu hình Firestore Security Rules**
Trong Firebase Console → Firestore Database → Rules, paste:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /expenses/{expenseId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
    match /categories/{categoryId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.auth.uid == request.resource.data.userId;
    }
    match /notification_settings/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

#### **D. Tạo Firestore Indexes** (nếu cần)
Firebase tự động suggest indexes khi query, hoặc tạo thủ công:
- `expenses`: Collection → Indexes
- Compound indexes nếu query nhiều field

---

### **2. Cấu hình Cloudinary**

#### **A. Tạo tài khoản Cloudinary**
1. Truy cập [Cloudinary](https://cloudinary.com)
2. Đăng ký tài khoản miễn phí
3. Lấy `Cloud Name` từ Dashboard

#### **B. Tạo Upload Preset**
1. Cloudinary Console → Settings → Upload → Upload presets
2. Tạo preset mới:
   - **Preset name:** `expense_management`
   - **Signing mode:** Unsigned (hoặc Signed nếu muốn bảo mật cao)
   - **Folder:** `expense_management/` (optional)
   - **Allowed formats:** Image (jpg, png, webp)
   - **Max file size:** 5MB

#### **C. Cập nhật code**
Mở file `lib/core/services/cloudinary_service.dart`:

```dart
class CloudinaryService {
  // THAY ĐỔI 2 DÒNG NÀY:
  static const String _cloudName = 'YOUR_CLOUD_NAME';  // ← Thay bằng Cloud Name của bạn
  static const String _uploadPreset = 'YOUR_PRESET_NAME';  // ← Thay bằng Preset name của bạn
  
  static const String _baseUrl = 'https://api.cloudinary.com/v1_1/$_cloudName/image/upload';
  // ...rest of code
}
```

**Lưu ý:** 
- `_cloudName`: Lấy từ Cloudinary Dashboard
- `_uploadPreset`: Tên preset bạn vừa tạo (ví dụ: `expense_management`)
- Không cần API key vì dùng unsigned upload

---

### **3. Cài đặt & Chạy ứng dụng**

#### **A. Requirements**
- Flutter SDK >= 3.9.2
- Dart >= 3.0.0
- Android Studio / Xcode (cho iOS)
- Firebase account
- Cloudinary account (optional - có thể comment code upload ảnh nếu không dùng)

#### **B. Setup**
```bash
# Clone hoặc extract project
cd expense_management

# Install dependencies
flutter pub get

# Generate Firebase options (nếu chưa có)
flutter pub run firebase_core:setup

# Run app
flutter run
```

#### **C. Build Production**
```bash
# Android APK
flutter build apk --release

# iOS (cần Mac + Xcode)
flutter build ios --release
```

---

## 📊 THÔNG TIN FIREBASE COLLECTIONS

### **1. users** (Collection)
```
users/{userId}
├── email: string
├── displayName: string
├── createdAt: timestamp
└── preferences: map (optional)
```

### **2. expenses** (Collection)
```
expenses/{expenseId}
├── userId: string
├── title: string
├── amount: number
├── description: string
├── categoryId: string
├── categoryName: string
├── date: timestamp
├── receiptImages: array[string]
└── createdAt: timestamp
```

### **3. budgets** (Collection)
```
budgets/{budgetId}
├── userId: string
├── totalAmount: number
├── spentAmount: number
├── savedAmount: number
├── month: timestamp
├── categoryBudgets: array[CategoryBudget]
├── additionalIncomes: array[AdditionalIncome]
├── isActive: boolean
└── createdAt: timestamp
```

### **4. categories** (Collection)
```
categories/{categoryId}
├── userId: string
├── name: string
├── icon: string
├── color: number
└── createdAt: timestamp
```

---

## 🎨 TÍNH NĂNG ĐẶC BIỆT

### **1. Chuyển số dư tháng trước tự động**
- Khi sang tháng mới, số dư tháng trước tự động hiển thị trong ngân sách
- Tích hợp vào tổng ngân sách hiển thị trên trang chủ
- Logic: `remainingAmount = totalAmount - spentAmount + previousMonthBalance`

### **2. Thông báo thông minh**
- Sử dụng WorkManager cho background tasks
- Morning greeting: 7:00 AM hàng ngày với message khác nhau
- Daily reminder: 8:00 PM nhắc ghi chi tiêu
- Weekly summary: Chủ nhật 8:00 PM với dữ liệu thật
- Budget alerts: Tự động cảnh báo khi vượt 80% ngân sách

### **3. UI/UX hiện đại**
- Material Design 3 components
- Responsive với flutter_screenutil
- Dark/Light mode
- Smooth animations
- Pull-to-refresh
- Loading states

---

## 📝 GHI CHÚ CHO SINH VIÊN

### **Những thay đổi cần làm:**
1. **Firebase:** Tạo project mới, cấu hình rules, thêm file google-services.json và GoogleService-Info.plist
2. **Cloudinary:** Tạo tài khoản, preset mới, cập nhật `_cloudName` và `_uploadPreset`
3. **App Icons:** Thay icon trong `assets/icon/icon.png`, chạy `flutter pub run flutter_launcher_icons`
4. **Splash Screen:** Cấu hình trong `pubspec.yaml` phần `flutter_native_splash`
5. **Branding:** Thay tên app trong `android/app/build.gradle` và `ios/Runner/Info.plist`

### **Lưu ý khi sử dụng:**
- Code sử dụng Provider pattern, dễ hiểu và maintain
- All logic tách riêng trong services/, dễ test và mở rộng
- UI components tái sử dụng cao
- Firebase rules đảm bảo bảo mật user data
- Hỗ trợ offline với Firestore persistence

### **Tài liệu tham khảo:**
- Flutter Documentation: https://flutter.dev/docs
- Firebase Flutter: https://firebase.google.com/docs/flutter
- Provider Package: https://pub.dev/packages/provider
- Cloudinary API: https://cloudinary.com/documentation

---

## ✅ CHECKLIST HOÀN THIỆN

- [x] Authentication đầy đủ
- [x] CRUD chi tiêu với validation
- [x] CRUD ngân sách đa cấp
- [x] Upload ảnh Cloudinary
- [x] Dashboard với biểu đồ
- [x] Thống kê báo cáo
- [x] Thông báo thông minh
- [x] Dark/Light mode
- [x] Chuyển số dư tháng trước
- [x] Firebase Security Rules
- [x] Responsive UI
- [x] Error handling
- [x] Loading states
- [x] Navigation logic

---

## 💰 GIÁ TRỊ ĐỒ ÁN

Đây là một dự án Flutter thương mại chất lượng cao, có thể:
- ✅ Nộp đồ án tốt nghiệp
- ✅ Demo cho portfolio cá nhân
- ✅ Làm cơ sở phát triển app thực tế
- ✅ Học tập kiến trúc MVVM + Provider
- ✅ Hiểu Firebase integration
- ✅ Nắm vững Flutter best practices

**Ưu điểm:**
- Code clean, có comments
- Kiến trúc rõ ràng, dễ maintain
- Full features, không thiếu tính năng
- UI/UX professional
- Bảo mật với Firebase rules
- Ready to deploy

---

**Made with ❤️ for Students**


