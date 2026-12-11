# iSTORE — Website bán iPhone

Dự án website bán iPhone, đang triển khai nền tảng dữ liệu dùng chung.

## Nhánh
- Bản demo tĩnh: main (GitHub Pages).
- Bản tích hợp backend: feature/full-commerce-foundation.

## Giao diện
- index.html: storefront, tìm kiếm, lọc/sắp xếp, giỏ hàng và checkout.
- product.html: chi tiết sản phẩm, thư viện ảnh, video, thông số kỹ thuật, đánh giá.
- admin.html: quản lý sản phẩm, đơn hàng và duyệt đánh giá.
- content-studio.html: CMS, lưu nháp, xem trước, xuất bản nội dung và upload media.

## Backend và dữ liệu
- backend/apps-script/Code.gs: Google Apps Script Web App API.
- Google Sheets: Products, Orders, Reviews, Site, Media.
- Google Drive: thư mục lưu ảnh upload.
- assets/js/api-client.js: client API dùng chung.
- assets/js/api-config.js: URL Web App; hiện để trống cho đến khi chủ tài khoản Google triển khai backend.

Hướng dẫn triển khai backend bằng tài khoản Google hiện tại: [backend/README.md](backend/README.md).

## Trạng thái thực tế

Mã backend và kết nối giao diện đã được thêm trên nhánh feature. Chưa thể gọi là live vì Apps Script Web App chưa được tạo/deploy, Google Sheet/Drive chưa được cấp quyền, và URL /exec chưa được nhập vào api-config.js. Khi API chưa cấu hình, admin sẽ khóa thao tác lưu; checkout và gửi đánh giá không giả vờ ghi nhận đơn/đánh giá.

Giỏ hàng vẫn lưu cục bộ trong trình duyệt. Dữ liệu sản phẩm, đơn hàng, đánh giá và nội dung xuất bản sẽ dùng Google Sheets khi backend được triển khai và URL API được cấu hình.

## Quy trình đưa lên production
1. Làm theo backend/README.md để tạo Sheets/Drive và deploy Apps Script Web App.
2. Cập nhật assets/js/api-config.js bằng URL /exec.
3. Kiểm tra health, đăng nhập Admin, tạo/sửa sản phẩm, xem trang chi tiết, duyệt review, tạo đơn và publish CMS.
4. Kiểm thử trên Android và PC, kiểm tra quota, quyền Drive và khôi phục dữ liệu.
5. Sau khi đạt kiểm thử mới merge feature branch vào main và deploy GitHub Pages.

Không đưa mật khẩu, token quản trị hoặc Google credentials vào GitHub.
