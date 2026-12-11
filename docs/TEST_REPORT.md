# Báo cáo kiểm thử iSTORE

Cập nhật: 12/12/2026
Nhánh: `feature/full-commerce-foundation`

## Các phần giao diện đã triển khai

- Trang chủ: tìm kiếm, lọc danh mục, sắp xếp, giỏ hàng và điều hướng sang trang chi tiết theo SKU.
- Trang chi tiết: thư viện ảnh có ảnh đại diện và ảnh phụ; video YouTube/MP4/WebM; mô tả; điểm nổi bật; bảng thông số kỹ thuật; giá, SKU, tồn kho; đánh giá sao và nhận xét.
- Admin: biểu mẫu sản phẩm có thể sửa mô tả dài, điểm nổi bật, thông số kỹ thuật, gallery, URL video, giá niêm yết, giá bán, tồn kho và chính sách bảo hành.
- Admin có liên kết xem trang chi tiết sản phẩm.
- Đánh giá mới ở trạng thái chờ duyệt; Admin có thể duyệt hoặc xóa trước khi đánh giá xuất hiện công khai.
- Giỏ hàng từ trang chi tiết dùng cùng chỉ số sản phẩm với storefront.

## Kiểm tra tự động

Workflow `.github/workflows/validate.yml` kiểm tra cú pháp JavaScript inline của `index.html`, `product.html`, `admin.html`, `content-studio.html` bằng `node --check`.

Các lần kiểm tra trước đã xác nhận cú pháp của storefront/Admin/CMS. Bản cập nhật có thêm trang chi tiết và luồng đánh giá; cần đợi run mới của GitHub Actions để xác nhận trạng thái cuối. Đây vẫn chỉ là kiểm tra cú pháp, không phải browser end-to-end.

## Giới hạn quan trọng — chưa production

- Admin vẫn dùng `localStorage`; dữ liệu chỉ tồn tại trong browser và origin hiện tại.
- Trang chi tiết và trang chủ đọc dữ liệu sản phẩm từ cùng localStorage; không đồng bộ sang thiết bị khác.
- Đánh giá và duyệt đánh giá cũng lưu localStorage, không phải cơ sở dữ liệu tập trung; chưa xác minh người mua.
- Content Studio vẫn có bản nháp riêng, chưa kết nối nội dung đã xuất bản với trang chủ.
- Chưa có backend/API, xác thực quản trị, phân quyền, chống sửa giá/tồn kho ở server.
- Chưa có Google Sheets/Drive integration. Google Drive connector không khả dụng trong môi trường hiện tại; chưa có quyền truy cập tài khoản Google để tạo Sheet/Drive.
- Upload ảnh hiện chưa lưu bền vững lên storage.
- Đơn checkout chưa ghi vào hệ thống cửa hàng và chưa có kiểm tra tồn kho server-side.
- Chưa có thanh toán, email/SMS xác nhận, sao lưu/khôi phục hoặc nhật ký kiểm toán hoạt động.
- GitHub Pages chỉ deploy nhánh `main`; nhánh feature chưa xuất bản lên site chính.

## Điều kiện để xuất bản thương mại

1. Triển khai backend runtime và cấu hình secrets.
2. Tạo Google Sheet thuộc tài khoản chủ cửa hàng, cấp quyền cho backend.
3. Kết nối tất cả giao diện với cùng API và dữ liệu.
4. Hoàn thiện đăng nhập, phân quyền, upload media, draft/preview/publish.
5. Hoàn thiện đơn hàng và xác thực tồn kho/giá ở server.
6. Kiểm thử end-to-end trên Android và PC.
7. Chỉ sau đó mới merge và deploy production.

Bản hiện tại là bản giao diện chức năng thử nghiệm, không được quảng cáo là website thương mại điện tử production.
