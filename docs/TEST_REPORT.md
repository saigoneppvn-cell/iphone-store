# Báo cáo kiểm thử iSTORE

Cập nhật: 12/12/2026
Nhánh: feature/full-commerce-foundation

## Đã triển khai trong mã nguồn

- Google Apps Script API tại backend/apps-script/Code.gs.
- Tự khởi tạo Google Spreadsheet và các bảng Products, Orders, Reviews, Site, Media; tạo thư mục Drive cho media.
- API công khai đọc danh sách/chi tiết sản phẩm, đánh giá đã duyệt và nội dung website đã xuất bản.
- API quản trị có đăng nhập mật khẩu, token phiên trong Script Cache, CRUD sản phẩm, cập nhật trạng thái đơn, duyệt/xóa đánh giá, lưu nháp/xuất bản CMS và upload ảnh Drive.
- Trang chủ tải sản phẩm và cấu hình website đã xuất bản từ API.
- Trang chi tiết tải sản phẩm và đánh giá đã duyệt từ API; gửi đánh giá mới lên API.
- Admin đăng nhập, tải dữ liệu sản phẩm/đơn/review từ API; ghi sửa/xóa sản phẩm, cập nhật trạng thái đơn và duyệt/xóa review qua API.
- Admin có thể upload ảnh sản phẩm lên Drive và tự điền URL vào ảnh đại diện/thư viện ảnh.
- Content Studio tải nháp từ API, lưu nháp/xuất bản và upload media qua API.
- Checkout gửi SKU/số lượng; backend tự tính lại giá, kiểm tra tồn kho và trừ kho trong vùng Script Lock.
- Cart vẫn là dữ liệu tạm localStorage trên trình duyệt.

## Kiểm tra mã nguồn

Đã dùng JavaScript parser để kiểm tra trực tiếp tất cả inline scripts và file JS/Apps Script:
- index.html
- product.html
- admin.html (2 script blocks)
- content-studio.html
- assets/js/api-client.js
- assets/js/api-config.js
- backend/apps-script/Code.gs

Kết quả: tất cả các khối đều qua kiểm tra cú pháp sau lần sửa cuối. Chưa chạy browser end-to-end.

## Chưa thể xác nhận hoạt động online

- Chưa tạo Apps Script project trong tài khoản Google hiện tại.
- Chưa chạy setupStore(), nên Google Sheets và thư mục Drive thực tế chưa được tạo.
- Chưa deploy Web App; assets/js/api-config.js vẫn để URL trống.
- Chưa chạy smoke test qua URL API thật; chưa kiểm tra chính sách chia sẻ Anyone trên tài khoản.
- Nhánh feature chưa được deploy lên GitHub Pages; Pages vẫn theo cấu hình nhánh main.
- Chưa kiểm thử trên thiết bị Android/PC, chưa kiểm tra backup/restore, quota hoặc tải đồng thời.
- Nút tạo đơn thủ công trong Admin và nút lưu cài đặt cửa hàng chưa được bật; đơn mới đi qua checkout. Coupons, customers, thanh toán online, xác minh đơn mua cho review, chống spam nâng cao và audit log chưa hoàn thiện.

## Cần hoàn tất bằng tài khoản Google chủ sở hữu

Làm theo backend/README.md: tạo Apps Script project, dán Code.gs, chạy setupStore(), lưu mật khẩu admin an toàn, deploy Web App (Execute as Me; Anyone nếu được phép), rồi đặt URL /exec vào assets/js/api-config.js.

Sau khi có URL /exec mới có thể chạy kiểm thử thật cho Admin → Sheets → Storefront/Product detail, checkout → Orders/stock, Review → moderation, CMS draft → publish, và Drive upload.

Không coi mã nguồn đã nối là bằng chứng backend đã deploy hoặc website đã production-ready.
