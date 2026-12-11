# Kế hoạch Google Sheets và bàn giao iSTORE

## Quyết định kiến trúc
Google Sheets là nơi lưu dữ liệu vận hành theo yêu cầu hiện tại. Không dùng Supabase làm cơ sở dữ liệu chính cho luồng mới. Các migration Supabase cũ trong thư mục `supabase/` là tài liệu thử nghiệm từ phương án trước, chưa được chạy và không thuộc kiến trúc bàn giao.

Luồng production dự kiến:

```
Website khách hàng / Trang quản trị
             |
             v
Backend có xác thực và phân quyền
             |
             v
Google Sheets thuộc chủ cửa hàng
```

Không cho trình duyệt truy cập Google Sheets bằng service-account key, OAuth refresh token hoặc secret. Không đặt mật khẩu quản trị trong HTML/JavaScript.

## Trạng thái mã nguồn hiện tại

| Hạng mục | Trạng thái |
|---|---|
| Giao diện dashboard quản trị | Đã có bản xem trước |
| Màn hình danh sách sản phẩm/đơn hàng | Đã có bản xem trước |
| Thêm/sửa/xóa dữ liệu trong bản xem trước | Có, chỉ lưu localStorage trên thiết bị |
| Đăng nhập quản trị production | Chưa có |
| Backend/API production | Chưa có |
| Đồng bộ Google Sheets | Chưa có |
| Kiểm thử end-to-end | Chưa thực hiện |
| Bàn giao production | Chưa đủ điều kiện |

## Cần chốt trước khi kết nối dữ liệu thật

**Tài khoản Google sở hữu dữ liệu:** nên là tài khoản Google của khách hàng/chủ cửa hàng. Chủ cửa hàng cần tạo hoặc chỉ định một Google Sheet và cấp quyền triển khai phù hợp. Không gửi mật khẩu Google hoặc mã xác thực qua chat.

Sau khi có quyết định về chủ sở hữu dữ liệu, triển khai theo thứ tự:
1. Tạo cấu trúc sheet: Products, Variants, Orders, OrderItems, Customers, Coupons, Settings, AuditLog.
2. Xây backend với xác thực quản trị viên, session bảo mật, kiểm tra quyền ở server và validate dữ liệu.
3. Tạo API chỉ cho phép các thao tác cần thiết; mọi thay đổi giá, tồn kho và trạng thái đơn được kiểm tra ở server.
4. Kết nối giao diện quản trị và storefront qua API; bỏ dữ liệu mẫu/localStorage khỏi production.
5. Kiểm thử tạo đơn, cập nhật trạng thái, đồng bộ hai chiều cần thiết, dữ liệu thiếu/sai, quyền truy cập, lỗi mạng và sao lưu.
6. Triển khai trên nền tảng có server runtime. GitHub Pages không chạy được backend động.

## Lưu ý vận hành
Google Sheets phù hợp cửa hàng quy mô nhỏ và lượng giao dịch vừa phải; nó không thay thế database giao dịch khi hệ thống tăng tải. Cần có bản sao lưu định kỳ và giới hạn quyền truy cập. Không đưa dữ liệu thẻ thanh toán vào Sheets.
