# Capstone Flutter - Fiverr Clone Project

Dự án Capstone Flutter mô phỏng ứng dụng Fiverr, kết nối giữa người dùng (khách hàng) và các lập trình viên/nhà thiết kế (freelancers) để thuê và cung cấp dịch vụ. 

---

## 📌 Các Tính Năng Nổi Bật
- **Đăng ký & Đăng nhập**: Quản lý tài khoản người dùng và xác thực qua token JWT.
- **Trang chủ & Danh mục**: Duyệt danh sách các ngành nghề, tìm kiếm dịch vụ theo tên, theo nhóm hoặc theo từng danh mục con.
- **Chi tiết dịch vụ**: Xem thông tin chi tiết dịch vụ, chi phí, thời gian hoàn thành, xem và viết bình luận đánh giá.
- **Đặt thuê công việc**: Đăng ký thuê các dịch vụ mong muốn từ đối tác.
- **Quản lý đơn hàng**: Theo dõi trạng thái (Đang thực hiện, Hoàn thành, Đã hủy) và tiến độ các đơn hàng đã đặt thuê.
- **Hộp thư & Trò chuyện**: Nhắn tin trao đổi trực tiếp với các freelancer, mô phỏng trò chuyện tương tác thời gian thực.
- **Quản lý Hồ sơ cá nhân**: Cập nhật ảnh đại diện trực tiếp từ máy ảnh/thư viện, cập nhật thông tin cá nhân (Họ tên, Sđt, Ngày sinh, Giới tính, Kỹ năng, Chứng chỉ).

---

## 🔌 Chi Tiết API & Thao Tác Trực Quan Trên Màn Hình

Dưới đây là sơ đồ chi tiết các API được tích hợp trong dự án và các hành động tương tác của người dùng trên ứng dụng:

### 1. Màn hình Đăng Nhập (`LoginScreen`)
- **API sử dụng**: `POST /api/auth/signin`
- **Cách thao tác**:
  - Nhập **Email** và **Mật khẩu**.
  - Bấm nút **ĐĂNG NHẬP** để tiến hành xác thực. Hệ thống sẽ lưu thông tin đăng nhập và chuyển sang giao diện chính (`MainLayout`).
  - Bấm nút **Đăng ký ngay** ở phía dưới để chuyển sang màn hình Đăng ký.

### 2. Màn hình Đăng Ký (`SignupScreen`)
- **API sử dụng**: `POST /api/auth/signup`
- **Cách thao tác**:
  - Điền đầy đủ các thông tin cá nhân bắt buộc (Email, Mật khẩu, Họ tên, Số điện thoại, Ngày sinh, Giới tính).
  - Bấm nút **ĐĂNG KHÝ** để gửi thông tin tạo tài khoản mới lên máy chủ.

### 3. Màn hình Trang Chủ (`HomeScreen`) & Danh Mục (`CategoriesScreen`)
- **API sử dụng**:
  - `GET /api/cong-viec/lay-menu-loai-cong-viec` (Tải danh sách danh mục lớn).
  - `GET /api/cong-viec/lay-danh-sach-cong-viec-theo-ten?tenCongViec={query}` (Tìm kiếm công việc).
- **Cách thao tác**:
  - **Duyệt danh mục**: Nhấp chọn các ô danh mục lớn (như Graphics, Programming...) để chuyển sang xem danh mục con.
  - **Tìm kiếm**: Nhập từ khóa vào thanh tìm kiếm ở đầu trang và nhấn phím **Enter** trên bàn phím để xem danh sách kết quả.

### 4. Màn hình Nhóm Danh Mục Con (`SubcategoriesScreen`)
- **Dữ liệu hiển thị**: Phân tích dữ liệu danh mục con được nhận từ danh mục lớn.
- **Cách thao tác**:
  - Nhấn chọn các danh mục chi tiết cụ thể để mở màn hình danh sách công việc (`JobListScreen`).

### 5. Màn hình Danh Sách Công Việc (`JobListScreen`)
- **API sử dụng**:
  - `GET /api/cong-viec/lay-cong-viec-theo-chi-tiet-loai/{id}` (Nếu mở từ danh mục con).
  - `GET /api/cong-viec/lay-danh-sach-cong-viec-theo-ten?tenCongViec={query}` (Nếu tìm kiếm).
- **Cách thao tác**:
  - Bấm vào bất kỳ thẻ công việc nào để mở trang chi tiết dịch vụ (`JobDetailScreen`).

### 6. Màn hình Chi Tiết Công Việc (`JobDetailScreen`)
- **API sử dụng**:
  - `GET /api/cong-viec/lay-cong-viec-chi-tiet/{id}` (Tải nội dung chi tiết công việc).
  - `GET /api/binh-luan/lay-binh-luan-theo-cong-viec/{id}` (Tải danh sách bình luận/đánh giá).
  - `POST /api/binh-luan` (Thêm bình luận mới).
  - `POST /api/thue-cong-viec` (Đăng ký thuê dịch vụ này).
- **Cách thao tác**:
  - **Thuê công việc**: Bấm vào nút **THUÊ CÔNG VIỆC NÀY** ở góc dưới màn hình.
  - **Viết bình luận**: Nhập nội dung bình luận vào ô nhập liệu ở phần đánh giá, sau đó bấm vào biểu tượng nút **Gửi** bên phải.

### 7. Màn hình Đơn Hàng Đã Thuê (`OrdersScreen`)
- **API sử dụng**: `GET /api/thue-cong-viec/lay-danh-sach-da-thue` (Tải danh sách công việc bạn đang thuê).
- **Cách thao tác**:
  - Chuyển sang Tab **Đơn hàng** (biểu tượng kẹp tài liệu ở thanh điều hướng dưới cùng).
  - Chuyển đổi giữa các Tab **Tất cả**, **Đang làm**, **Hoàn thành** để lọc đơn hàng.
  - Bấm nút **Tải lại** (icon Refresh ở góc trên bên phải AppBar) để cập nhật mới trạng thái đơn hàng.

### 8. Màn hình Hộp Thư Chat (`InboxScreen`)
- **Dữ liệu**: Mô phỏng các cuộc hội thoại trực tiếp.
- **Cách thao tác**:
  - Chuyển sang Tab **Hộp thư** (biểu tượng phong bì ở thanh điều hướng dưới cùng).
  - Bấm chọn một cuộc hội thoại bất kỳ để mở phòng chat chi tiết (`ChatRoomScreen`).
  - Trong phòng chat: Nhập tin nhắn và bấm icon **Gửi** để trò chuyện.

### 9. Màn hình Trang Cá Nhân (`ProfileScreen`)
- **API sử dụng**:
  - `GET /api/users/{id}` (Tải thông tin tài khoản hiện tại).
  - `PUT /api/users/{id}` (Cập nhật thông tin cá nhân, kỹ năng, chứng chỉ).
  - `POST /api/users/upload-avatar` (Tải ảnh đại diện mới dạng Multipart `formFile`).
  - `GET /api/skill` (Lấy danh sách các kỹ năng hệ thống để người dùng chọn).
- **Cách thao tác**:
  - **Đổi ảnh đại diện**: Bấm vào biểu tượng camera nhỏ nằm trên avatar -> Chọn **Chụp ảnh mới** hoặc **Chọn từ thư viện** để tự động tải lên máy chủ.
  - **Sửa thông tin cá nhân**: Bấm nút **Edit** tại khung **Description** -> Thay đổi Họ tên, Sđt, ngày sinh (bằng thanh trượt xoay kéo dễ dùng) hoặc giới tính -> Bấm **Save Changes**.
  - **Cập nhật kỹ năng**: Bấm nút **Edit** tại khung **Skills** -> Chọn từ danh sách gợi ý của hệ thống hoặc nhập từ khóa để lọc -> Nhấn nút **Save**.
  - **Cập nhật chứng chỉ**: Bấm nút **Edit** tại khung **Certifications** -> Thêm/xóa chứng chỉ của bạn -> Nhấn **Save**.
  - **Đăng xuất**: Bấm vào biểu tượng đăng xuất (Logout) ở góc trên bên phải AppBar để lập tức thoát ra màn hình Login.

---

## 🛠 Hướng dẫn chạy dự án

1. **Cài đặt các gói thư viện phụ thuộc**:
   ```bash
   flutter pub get
   ```
2. **Khởi chạy ứng dụng**:
   ```bash
   flutter run
   ```
