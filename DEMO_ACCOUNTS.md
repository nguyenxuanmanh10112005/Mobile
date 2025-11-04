# Tài khoản Demo - Hệ thống Quản lý Học sinh THPT

## 🔑 Thông tin Đăng nhập

### 👨‍💼 Admin (Quản trị viên)
- **Username**: `admin`
- **Password**: `admin123`
- **Quyền**: Quản lý toàn bộ hệ thống

### 👨‍🏫 Teacher (Giáo viên)
- **Username**: `teacher1`
- **Password**: `teacher123`
- **Quyền**: Quản lý học sinh, nhập điểm, xem lớp học

### 👨‍🎓 Student (Học sinh)
- **Username**: `student1`
- **Password**: `student123`
- **Quyền**: Xem điểm, xem thời khóa biểu

### 👨‍💼 Principal (Hiệu trưởng)
- **Username**: `principal`
- **Password**: `principal123`
- **Quyền**: Xem báo cáo, thống kê tổng quan

## 🚀 Hướng dẫn Sử dụng

1. **Khởi động app**: Giao diện login sẽ hiện ra
2. **Chọn tài khoản**: Sử dụng một trong các tài khoản trên
3. **Đăng nhập**: Nhập username/password và nhấn "Đăng nhập"
4. **Khám phá**: Mỗi vai trò có dashboard và chức năng riêng

## 📱 Chạy trên Android Studio

```bash
# Mở terminal trong Android Studio
flutter clean
flutter pub get
flutter run
```

## 🎯 Tính năng theo Vai trò

### Admin
- Quản lý học sinh (CRUD)
- Quản lý giáo viên (CRUD)
- Quản lý lớp học (CRUD)
- Xem tất cả báo cáo

### Teacher
- Xem danh sách học sinh
- Nhập và chỉnh sửa điểm
- Quản lý lớp được phân công

### Student
- Xem điểm số cá nhân
- Xem thời khóa biểu
- Xem thông tin lớp học

### Principal
- Xem dashboard tổng quan
- Báo cáo thống kê
- Giám sát hoạt động hệ thống