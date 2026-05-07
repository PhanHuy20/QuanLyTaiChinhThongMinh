# Firestore Indexes Setup

## 🔧 Cách khắc phục lỗi "The query requires an index"

### ✅ **Giải pháp đã áp dụng:**
Tôi đã sửa code để **tránh cần composite indexes** bằng cách:
- Bỏ `orderBy()` trong Firestore queries
- Sort dữ liệu trong memory thay vì database
- Giảm số lượng field trong query

### 📋 **Nếu vẫn cần tạo indexes:**

#### **1. Expenses Collection Indexes:**
```
Collection: expenses
Fields:
- userId (Ascending)
- date (Descending)
```

#### **2. Budgets Collection Indexes:**
```
Collection: budgets
Fields:
- userId (Ascending) 
- isActive (Ascending)
- createdAt (Descending)
```

#### **3. Categories Collection Indexes:**
```
Collection: categories
Fields:
- userId (Ascending)
- name (Ascending)
```

### 🚀 **Cách tạo indexes:**

#### **Tự động (Khuyến nghị):**
1. Chạy ứng dụng
2. Khi gặp lỗi index, click vào link trong console
3. Firebase sẽ tự động tạo index cần thiết

#### **Thủ công:**
1. Mở [Firebase Console](https://console.firebase.google.com)
2. Chọn project `expense-management-54f2a`
3. Vào **Firestore Database** > **Indexes**
4. Click **Create Index**
5. Nhập thông tin theo bảng trên

### ⚡ **Performance Notes:**

- **Single field queries** không cần index
- **Composite queries** (nhiều field) cần index
- **Sorting in memory** tốt cho dataset nhỏ (<1000 records)
- **Database sorting** tốt cho dataset lớn

### 🔍 **Kiểm tra indexes hiện tại:**
1. Firebase Console > Firestore > Indexes
2. Xem danh sách indexes đã tạo
3. Monitor usage trong tab "Usage"

### 📊 **Monitoring:**
- Theo dõi query performance
- Xem số lượng reads/writes
- Optimize queries nếu cần
