# Báo cáo hoàn thiện chức năng danh mục iSTORE

Cập nhật: 12/12/2026
Nhánh: `feature/full-commerce-foundation`

## Đã bổ sung trong bản xem trước
- Storefront render danh sách sản phẩm từ dữ liệu demo hoặc danh sách được trang quản trị ghi vào localStorage cùng origin.
- Bộ lọc danh mục: Tất cả, iPhone 17, Dòng Pro, Dòng tiêu chuẩn, iPhone 16, Phụ kiện.
- Tìm kiếm sản phẩm phối hợp với bộ lọc danh mục.
- Sắp xếp theo giá tăng/giảm và tên.
- Mở bảng chi tiết sản phẩm, thông tin mô tả, màu sắc, dung lượng, tình trạng kho.
- Thêm vào giỏ, tăng/giảm số lượng, xóa mặt hàng bằng cách giảm về 0; giỏ hàng giữ lại sau tải lại trang trên cùng trình duyệt.
- Luồng checkout demo thu thập tên, điện thoại, địa chỉ và ghi đơn demo vào localStorage; giao diện thông báo rõ đơn chưa được gửi đến cửa hàng.
- Admin: thêm trường danh mục và URL ảnh cho sản phẩm; tìm kiếm/lọc danh mục; hiển thị thumbnail; CRUD sản phẩm và cập nhật đơn hàng hiện lưu localStorage.
- Đồng bộ thử nghiệm giữa admin và storefront qua cùng-origin localStorage.

## Giới hạn quan trọng
Đây chưa phải hệ thống bán hàng production:
- localStorage chỉ nằm trên một trình duyệt/thiết bị; không đồng bộ qua điện thoại và PC.
- Khách có thể sửa dữ liệu localStorage; không dùng dữ liệu này làm nguồn giá/tồn kho chính thức.
- Đơn checkout demo chưa gửi tới cửa hàng, chưa có xác nhận đơn, email/SMS, thanh toán hoặc trừ tồn kho phía server.
- Danh sách sản phẩm mẫu, giá và hình ảnh mang tính minh họa.
- Đăng nhập quản trị, API backend, Google Sheets và upload ảnh bền vững chưa được cấu hình.
- Nội dung CMS chưa xuất bản thật; bản nháp CMS đang lưu localStorage riêng.
- Không bật website này làm cửa hàng thật trước khi hoàn tất backend, bảo mật và kiểm thử.

## Kiểm thử tự động
Đã thêm workflow `.github/workflows/validate.yml` để trích xuất các script inline và chạy `node --check` cho index.html, admin.html, content-studio.html. Lần chạy đầu thất bại do regex trích script; đã sửa regex. Các lần chạy sau, bao gồm commit `1b772ba`, đều thành công. Đây mới là kiểm tra cú pháp JavaScript; chưa thay thế kiểm thử tương tác trên trình duyệt thật.

## Cần hoàn tất để bàn giao
1. Chủ cửa hàng xác nhận tài khoản Google sở hữu Google Sheet.
2. Chọn hosting có backend runtime; GitHub Pages chỉ phục vụ file tĩnh.
3. Hoàn thiện backend, đăng nhập, phân quyền, CRUD và tích hợp Google Sheets.
4. Upload ảnh lên kho lưu trữ bền vững, ghi URL/metadata vào Sheets.
5. Nối CMS draft/preview/publish với dữ liệu server và lịch sử phiên bản.
6. Kiểm thử end-to-end trên điện thoại và PC, sau đó mới triển khai production.
