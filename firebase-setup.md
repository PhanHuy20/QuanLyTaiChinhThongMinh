# Firebase Setup Instructions

## 🔧 Cấu hình Firebase để fix lỗi permission-denied

### Bước 1: Cập nhật Firestore Security Rules

1. Mở [Firebase Console](https://console.firebase.google.com)
2. Chọn project `expense-management-54f2a`
3. Vào **Firestore Database** > **Rules**
4. Thay thế rules hiện tại bằng:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Expenses - users can only access their own expenses
    match /expenses/{expenseId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
    
    // Categories - users can only access their own categories
    match /categories/{categoryId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
    
    // Budgets - users can only access their own budgets
    match /budgets/{budgetId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && 
        request.resource.data.userId == request.auth.uid;
    }
  }
}
```

5. Nhấn **Publish**

### Bước 2: Kiểm tra Authentication Settings

1. Vào **Authentication** > **Sign-in method**
2. Đảm bảo **Email/Password** được enable
3. Kiểm tra **Authorized domains** có chứa domain của bạn

### Bước 3: Test lại ứng dụng

Sau khi cập nhật rules, test lại chức năng đăng ký:

```bash
cd /Users/minhmac/expense_management
flutter run
```

### Bước 4: Debug nếu vẫn lỗi

Nếu vẫn gặp lỗi, check Firebase Console logs:

1. Vào **Functions** > **Logs**
2. Hoặc vào **Firestore** > **Usage** để xem requests

### Alternative: Temporary Open Rules (CHỈ DÙNG ĐỂ TEST)

Nếu muốn test nhanh, có thể dùng rules tạm thời:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

**⚠️ Lưu ý: Rules này cho phép tất cả authenticated users truy cập mọi document. CHỈ dùng để test!**

## 🔍 Troubleshooting

### Lỗi "permission-denied"
- Kiểm tra user đã được authenticate chưa
- Kiểm tra Firestore rules có đúng không
- Kiểm tra collection và document ID

### Lỗi "user-not-found"
- Kiểm tra Firebase Auth settings
- Kiểm tra email verification nếu cần

### Lỗi network
- Kiểm tra internet connection
- Kiểm tra Firebase project settings
