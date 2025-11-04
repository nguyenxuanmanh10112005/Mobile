# Hướng dẫn Chạy App trên Android Studio

## 🚀 Cách chạy App

### 1. Mở Project trong Android Studio
```bash
# Mở Android Studio
# File -> Open -> Chọn thư mục project_management_students
```

### 2. Cài đặt Dependencies
```bash
# Trong Terminal của Android Studio
flutter clean
flutter pub get
```

### 3. Chạy App
```bash
# Chọn device (Android Emulator hoặc thiết bị thật)
# Nhấn Run button (▶️) hoặc Shift+F10
# Hoặc dùng lệnh:
flutter run
```

## 📱 Giao diện Mặc định

Khi app khởi động, bạn sẽ thấy **Trang Login** ngay lập tức (không còn test interface).

## 🔑 Tài khoản Demo

### Admin (Quản trị viên)
- **Username**: `admin`
- **Password**: `admin123`

### Teacher (Giáo viên)  
- **Username**: `teacher1`
- **Password**: `teacher123`

### Student (Học sinh)
- **Username**: `student1`
- **Password**: `student123`

### Principal (Hiệu trưởng)
- **Username**: `principal`
- **Password**: `principal123`

## 🛠️ Troubleshooting

### Lỗi Build
```bash
flutter clean
flutter pub get
flutter build apk --debug
```

### Lỗi Database
- Database sẽ tự động khởi tạo khi app chạy lần đầu
- Dữ liệu demo sẽ được tạo tự động
- Hỗ trợ cả Android và Desktop

### Lỗi Dependencies
```bash
flutter pub upgrade
flutter pub get
```

## 📂 Cấu trúc Project

```
lib/
├── main.dart              # Entry point - hiển thị LoginScreen
├── models/                # Data models
├── services/              # Business logic & database
├── screens/               # UI screens
├── utils/                 # Utilities & themes
└── widgets/               # Reusable widgets
```

## 🎯 Tính năng Chính

- ✅ **Login System**: 4 vai trò khác nhau
- ✅ **Student Management**: CRUD học sinh
- ✅ **Teacher Management**: CRUD giáo viên
- ✅ **Class Management**: CRUD lớp học
- ✅ **Score Management**: Quản lý điểm số
- ✅ **Dashboard**: Giao diện riêng cho từng vai trò
- ✅ **SQLite Database**: Lưu trữ dữ liệu vĩnh viễn

## 🔄 Development Workflow

1. **Code Changes**: Sửa code trong Android Studio
2. **Hot Reload**: Ctrl+\ hoặc nhấn ⚡ để reload
3. **Debug**: Sử dụng breakpoints và debug tools
4. **Test**: `flutter test` để chạy unit tests
5. **Build**: `flutter build apk` để tạo APK

Chúc bạn phát triển thành công! 🎉