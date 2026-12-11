# iSTORE Google Sheets Backend — triển khai miễn phí

## Kiến trúc

- GitHub Pages: giao diện cửa hàng.
- Google Apps Script Web App: backend/API chạy dưới tài khoản Google hiện tại.
- Google Sheets: Products, Orders, Reviews, Site, Media.
- Google Drive: thư mục ảnh do Apps Script tạo.
- assets/js/api-client.js: client API dùng chung cho trang chủ, trang chi tiết, Admin và Content Studio.
- Không đặt mật khẩu Google, OAuth token hoặc thông tin đăng nhập trong mã frontend.

Google Apps Script có hạn mức miễn phí theo tài khoản và giới hạn thời gian chạy 6 phút/lần thực thi. Hạn mức có thể thay đổi; không phù hợp làm backend cho lượng truy cập lớn hoặc xử lý đơn hàng quy mô cao. Tham khảo: https://developers.google.com/apps-script/guides/services/quotas

## Cài đặt bằng điện thoại Android

1. Mở Chrome và truy cập https://script.google.com/home/projects/create bằng tài khoản Google hiện tại.
2. Đổi tên dự án thành iSTORE Backend.
3. Xóa nội dung Code.gs mặc định.
4. Mở file backend/apps-script/Code.gs trong repo này, sao chép toàn bộ nội dung và dán vào Apps Script.
5. Nhấn Save.
6. Trong danh sách hàm, chọn setupStore rồi nhấn Run. Chấp thuận các quyền Google Sheets và Google Drive khi Google hỏi.
7. Mở Execution log của lần chạy setupStore. Ghi lại URL Google Sheets và mật khẩu quản trị được tạo một lần. Lưu mật khẩu ở nơi riêng tư; không gửi vào chat, không commit vào GitHub.
8. Trong Apps Script, chọn Deploy → New deployment → loại Web app.
9. Chọn Execute as: Me. Chọn quyền truy cập Anyone nếu tùy chọn này được Google cung cấp cho tài khoản. Đây là API công khai cho dữ liệu sản phẩm/website; các thao tác quản trị vẫn yêu cầu mật khẩu quản trị.
10. Deploy, hoàn tất bước authorize nếu được yêu cầu, sao chép URL Web App kết thúc bằng /exec.
11. Mở assets/js/api-config.js trong GitHub và thay chuỗi rỗng của window.ISTORE_API_URL bằng URL /exec vừa nhận. Không thêm mật khẩu vào file này.
12. Chờ GitHub Pages deploy lại nhánh đang được cấu hình. Hiện workflow Pages của repo chỉ deploy main; nhánh feature cần được merge sau khi kiểm thử, không merge chỉ để bỏ qua bước xác minh.
13. Mở trang Admin. Nhập mật khẩu quản trị một lần trong phiên trình duyệt. Cùng phiên đăng nhập có thể dùng cho Content Studio trên cùng trình duyệt/origin.

Nếu Google không cho chọn quyền truy cập Anyone, không hạ thấp bảo mật tài khoản hoặc chia sẻ mật khẩu. Dừng ở bước deploy và chọn backend khác có chính sách truy cập phù hợp.

## API hiện có

Public GET (JSONP):
- ?action=health
- ?action=bootstrap
- ?action=products
- ?action=product&sku=...
- ?action=reviews&sku=...
- ?action=site

POST (form iframe, không yêu cầu CORS preflight):
- login
- adminBootstrap
- saveProduct, deleteProduct
- createOrder, updateOrder
- submitReview, moderateReview
- saveSiteDraft, publishSite
- uploadMedia

## Quy tắc dữ liệu và bảo mật

- Giá và tồn kho của đơn hàng được đọc lại từ Sheets phía server; client không được tự quyết định tổng tiền.
- Tạo đơn dùng Script Lock để kiểm tra và trừ tồn kho trong cùng vùng khóa.
- Đánh giá mới ở trạng thái pending; chỉ admin được duyệt.
- Các thao tác admin yêu cầu token phiên ngắn hạn được lưu trong Script Cache.
- Mật khẩu quản trị được lưu trong Script Properties, không nằm trong Sheets hoặc frontend.
- Ảnh upload giới hạn 8 MB và được lưu vào Drive; URL được ghi vào bảng Media.
- URL ảnh Drive chia sẻ theo chế độ anyone-with-link để hiển thị trên storefront. Không upload tài liệu riêng tư.
- Cart vẫn được lưu tạm trong trình duyệt; dữ liệu sản phẩm, đơn hàng, đánh giá và nội dung xuất bản nằm trong Sheets.

## Lưu ý về giai đoạn hiện tại

Mã backend và client đã được thêm vào nhánh phát triển, nhưng chưa có Web App URL, chưa được cấp quyền tài khoản Google, chưa tạo Sheet/Drive thực tế và chưa chạy smoke test với backend đã deploy. Vì vậy API chưa hoạt động trực tuyến cho đến khi hoàn tất các bước 1–11. Không được coi website là production trước khi kiểm tra thực tế trên Android và PC.
