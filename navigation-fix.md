# Navigation Fix - Logout Error

## 🐛 **Vấn đề:**
Lỗi khi đăng xuất: `Could not find a generator for route RouteSettings("/login", null)`

## 🔍 **Nguyên nhân:**
- App không có routes được định nghĩa trong MaterialApp
- Code cố gắng navigate đến route `/login` không tồn tại
- Chỉ có `home: SplashScreen()` được định nghĩa

## ✅ **Giải pháp đã áp dụng:**

### **1. Tạo NavigationHelper:**
```dart
// lib/utils/navigation_helper.dart
class NavigationHelper {
  static void navigateToSplash(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const SplashScreen()),
      (route) => false,
    );
  }
  
  static void navigateToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
  
  static void navigateToMain(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const MainLayout()),
      (route) => false,
    );
  }
}
```

### **2. Cập nhật SettingsScreen:**
```dart
// Trước (❌ Lỗi)
Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);

// Sau (✅ Đúng)
NavigationHelper.navigateToSplash(context);
```

### **3. Cập nhật tất cả screens:**
- **SplashScreen**: Sử dụng NavigationHelper
- **LoginScreen**: Sử dụng NavigationHelper  
- **RegisterScreen**: Sử dụng NavigationHelper
- **ForgotPasswordScreen**: Sử dụng NavigationHelper

## 🚀 **Kết quả:**

### **Luồng navigation đúng:**
1. **Đăng xuất** → SplashScreen
2. **SplashScreen** → Kiểm tra auth → LoginScreen hoặc MainLayout
3. **Đăng nhập thành công** → MainLayout
4. **Đăng ký thành công** → MainLayout

### **Lợi ích:**
- ✅ Không còn lỗi navigation
- ✅ Code dễ maintain
- ✅ Navigation logic tập trung
- ✅ Consistent navigation pattern

## 📱 **Test:**
```bash
cd /Users/minhmac/expense_management
flutter run
```

**Đăng xuất sẽ hoạt động bình thường!** 🎉

## 🔄 **Alternative Solutions:**

### **Option 1: Define Routes (Nếu muốn dùng named routes)**
```dart
MaterialApp(
  routes: {
    '/': (context) => const SplashScreen(),
    '/login': (context) => const LoginScreen(),
    '/register': (context) => const RegisterScreen(),
    '/main': (context) => const MainLayout(),
  },
)
```

### **Option 2: Use go_router (Advanced)**
```dart
// Sử dụng go_router package đã có trong dependencies
final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    // ...
  ],
);
```

**Current solution với NavigationHelper là đơn giản và hiệu quả nhất!** 👍
