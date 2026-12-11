# iSTORE Content Studio

## Mục tiêu
`content-studio.html` là giao diện trình tùy biến website responsive, bổ sung cho dashboard quản trị hiện tại. Hỗ trợ bố cục desktop/mobile, chọn khu vực website và sửa nội dung xem trước trực tiếp.

## Khu vực hiện có
- Trang chủ / banner chính: tiêu đề, mô tả, CTA, URL banner.
- Header: tên thương hiệu, menu, URL logo.
- Khu vực sản phẩm: tiêu đề và mô tả.
- Footer: nội dung chân trang.
- Trang/bài viết: tiêu đề, nội dung, slug.
- Thư viện media: chọn ảnh từ thiết bị để xem trước và áp dụng banner trong phiên hiện tại.
- Theme: màu chủ đạo và màu nền banner.

## Trạng thái lưu và xuất bản
- Lưu bản nháp hiện dùng `localStorage` trên chính trình duyệt/thiết bị. Đây không phải lưu trữ dùng chung và không tự đồng bộ giữa PC/điện thoại.
- Ảnh chọn từ thiết bị dùng object URL để xem trước; URL này không phải file đã upload và không thể dùng bền vững ở thiết bị khác.
- Nút Xuất bản cố ý thông báo chưa khả dụng. Không được xem đây là chức năng xuất bản thật.
- Chưa có xác thực quản trị, API CMS, upload media bền vững, lịch sử phiên bản phía server, phân quyền hay kết nối Google Sheets.

## Điều kiện để vận hành thật
1. Hoàn thiện backend/API và xác thực quản trị.
2. Thiết kế cấu trúc dữ liệu cho pages, sections, navigation, theme, media, products và settings.
3. Lưu nội dung vào Google Sheets theo yêu cầu dự án; dùng dịch vụ lưu trữ file ảnh riêng và ghi URL/metadata vào Sheets.
4. Tạo luồng draft → preview bằng dữ liệu server → publish có kiểm tra quyền và ghi lịch sử.
5. Cho website storefront đọc nội dung đã publish; không để trình duyệt khách hàng ghi trực tiếp vào Google Sheets.
6. Kiểm thử responsive, quyền truy cập, validate dữ liệu, upload ảnh, khôi phục phiên bản và xuất bản.

## Mở giao diện
Mở `content-studio.html` trong trình duyệt. Có thể mở trực tiếp qua GitHub Pages sau khi deploy branch phù hợp, hoặc tải file về để xem thử.
