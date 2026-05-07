# Quản Lý Chi Tiêu Cá nhân (Multi-user)

Ứng dụng Flutter quản lý chi tiêu cá nhân với Firebase backend, hỗ trợ đa người dùng và nhiều tính năng thông minh.

## 🚀 Tính năng chính

### 🔐 Authentication
- Đăng nhập/Đăng ký bằng Email & Password
- Quên mật khẩu với email reset
- Quản lý profile người dùng

### 💰 Quản lý Chi tiêu
- Thêm/Sửa/Xóa chi tiêu
- Phân loại theo danh mục
- Upload ảnh hóa đơn (Cloudinary)
- Tìm kiếm và lọc chi tiêu

### 📊 Báo cáo & Thống kê
- Dashboard tổng quan
- Biểu đồ chi tiêu theo tháng/năm
- Thống kê theo danh mục
- Báo cáo xuất dữ liệu

### 🎯 Quản lý Ngân sách
- Tạo ngân sách theo danh mục
- Theo dõi chi tiêu vs ngân sách
- Cảnh báo khi sắp hết ngân sách

### ⚙️ Cài đặt
- Dark/Light mode
- Thông báo nhắc nhở
- Quản lý dữ liệu
- Sao lưu & khôi phục

## 🛠️ Công nghệ sử dụng

### Frontend (Flutter)
- **Flutter SDK** - Phát triển ứng dụng đa nền tảng
- **Provider** - State management
- **go_router** - Navigation (Google recommend)
- **flutter_screenutil** - Responsive UI
- **fl_chart** - Biểu đồ và thống kê
- **intl** - Format số & ngày
- **image_picker** - Chụp/chọn ảnh
- **dio** - Upload Cloudinary
- **shared_preferences** - Local storage
- **flutter_local_notifications** - Thông báo

### Backend (Firebase)
- **Firebase Authentication** - Đăng nhập/đăng ký
- **Cloud Firestore** - Database NoSQL
- **Firebase Messaging** - Push notifications

### Cloud Services
- **Cloudinary** - Lưu trữ và xử lý ảnh

## 📱 Cấu trúc ứng dụng

```
lib/
├── constants/          # Constants và cấu hình
├── models/            # Data models
├── providers/         # State management (Provider)
├── screens/           # UI Screens
│   ├── auth/         # Authentication screens
│   └── main/         # Main app screens
├── services/          # Business logic & API calls
├── utils/            # Utilities & helpers
└── widgets/          # Reusable UI components
```

## 🚀 Cài đặt và Chạy

### Yêu cầu
- Flutter SDK >= 3.9.2
- Dart >= 3.0.0
- Firebase project
- Cloudinary account (optional)

### Bước 1: Clone repository
```bash
git clone <repository-url>
cd expense_management
```

### Bước 2: Cài đặt dependencies
```bash
flutter pub get
```

### Bước 3: Cấu hình Firebase
1. Tạo Firebase project tại [Firebase Console](https://console.firebase.google.com)
2. Thêm Android/iOS app vào project
3. Tải `google-services.json` (Android) và `GoogleService-Info.plist` (iOS)
4. Đặt vào thư mục tương ứng:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

### Bước 4: Cấu hình Cloudinary (Optional)
1. Tạo tài khoản tại [Cloudinary](https://cloudinary.com)
2. Cập nhật thông tin trong `lib/services/cloudinary_service.dart`:
   ```dart
   static const String _cloudName = 'your_cloud_name';
   static const String _uploadPreset = 'your_upload_preset';
   ```

### Bước 5: Chạy ứng dụng
```bash
flutter run
```

## 📋 Cấu hình Firebase

### Firestore Collections
```
users/              # Thông tin người dùng
├── {userId}/
    ├── email: string
    ├── displayName: string
    ├── createdAt: timestamp
    └── preferences: object

expenses/           # Chi tiêu
├── {expenseId}/
    ├── userId: string
    ├── title: string
    ├── amount: number
    ├── categoryId: string
    ├── date: timestamp
    └── receiptImageUrl: string

categories/         # Danh mục tùy chỉnh
├── {categoryId}/
    ├── name: string
    ├── icon: string
    ├── color: number
    └── userId: string

budgets/            # Ngân sách
├── {budgetId}/
    ├── userId: string
    ├── categoryId: string
    ├── amount: number
    ├── spentAmount: number
    ├── startDate: timestamp
    ├── endDate: timestamp
    └── isActive: boolean
```

### Firebase Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Expenses
    match /expenses/{expenseId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Categories
    match /categories/{categoryId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Budgets
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## 🎨 UI/UX Features

### Responsive Design
- Hỗ trợ nhiều kích thước màn hình
- Adaptive layout cho tablet và phone
- Dark/Light mode

### Material Design 3
- Modern UI components
- Consistent color scheme
- Smooth animations

### Accessibility
- Screen reader support
- High contrast mode
- Large text support

## 📈 Performance

### Optimization
- Lazy loading cho danh sách lớn
- Image caching với Cloudinary
- Offline support với Firestore
- Efficient state management

### Caching
- Local caching cho user preferences
- Image caching
- Offline data synchronization

## 🔒 Security

### Authentication
- Secure Firebase Authentication
- Email verification
- Password reset functionality

### Data Protection
- User data isolation
- Secure API calls
- Image upload security

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 📦 Build & Deploy

### Android
```bash
flutter build apk --release
# hoặc
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

Nếu bạn gặp vấn đề hoặc có câu hỏi:

- Tạo issue trên GitHub
- Email: support@example.com
- Documentation: [Wiki](https://github.com/your-repo/wiki)

## 🎯 Roadmap

### Version 2.0
- [ ] Multi-currency support
- [ ] Recurring expenses
- [ ] Export to Excel/PDF
- [ ] Advanced analytics
- [ ] Budget templates

### Version 2.1
- [ ] Expense sharing
- [ ] Family accounts
- [ ] Bill reminders
- [ ] Investment tracking

---

**Made with ❤️ by Flutter Developer**