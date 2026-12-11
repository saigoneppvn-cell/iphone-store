# Báo cáo kiểm thử iSTORE

Cập nhật: 12/12/2026
Nhánh: `feature/full-commerce-foundation`

## Đã triển khai trong nhánh này

- Storefront có bộ lọc danh mục, tìm kiếm và sắp xếp sản phẩm.
- Thẻ sản phẩm có thể bấm toàn bộ để mở `product.html?id=...`; nút Chi tiết cũng mở trang chi tiết riêng.
- Trang chi tiết hiển thị ảnh, tên, giá, SKU, danh mục, mô tả, tồn kho và nút thêm vào giỏ.
- Trang chi tiết đọc cùng danh sách sản phẩm thử nghiệm từ `localStorage.istore_products_v1` khi mở trên cùng trình duyệt/origin với Admin; nếu không có thì dùng dữ liệu mẫu.
- Admin có liên kết mở storefront và Content Studio; Content Studio có liên kết quay lại storefront và dashboard.
- Giỏ hàng vẫn dùng `localStorage.istore_cart_v1`.

## Kiểm tra tự động đã chạy

GitHub Actions run `48881371106` — job `syntax`: **success**. Workflow trích xuất JavaScript inline từ `index.html`, `admin.html`, `content-studio.html` và chạy `node --check`.

Đây chỉ là kiểm tra cú pháp JavaScript. Chưa phải kiểm thử trình duyệt end-to-end, kiểm tra điều hướng trên thiết bị thật hoặc kiểm tra API.

## Những phần chưa phải chức năng production

- Admin vẫn lưu sản phẩm/đơn hàng trong localStorage; chỉ chia sẻ trong cùng trình duyệt và cùng origin.
- Content Studio vẫn lưu bản nháp riêng trong localStorage; thay đổi nội dung/ảnh/bố cục ở đây chưa xuất hiện trên storefront.
- Chưa có backend/API, đăng nhập quản trị, phân quyền hoặc database dùng chung.
- Chưa kết nối Google Sheets. Tài khoản Google hiện tại đã được chọn làm chủ sở hữu dữ liệu, nhưng quyền truy cập Google Drive/Sheets chưa được cấp cho phiên làm việc này.
- Upload ảnh bền vững, lưu nháp server-side, preview theo dữ liệu nháp và publish thật chưa có.
- Đơn checkout vẫn là demo cục bộ; chưa ghi vào hệ thống cửa hàng, chưa xác nhận đơn và chưa trừ tồn kho phía server.
- Giá, hình ảnh và thông tin sản phẩm mẫu chưa được xác minh là hàng hóa thực tế.
- GitHub Pages hiện chỉ deploy nhánh `main`; các sửa đổi trên nhánh feature chưa được đưa lên website live.

## Điều kiện bắt buộc trước khi gọi là hoạt động thật

1. Có backend runtime và cấu hình secrets ở server.
2. Cấp quyền Google Sheets/Drive hoặc cấu hình thông tin xác thực an toàn cho backend.
3. Kết nối Admin, Content Studio, storefront và checkout vào cùng API/dữ liệu dùng chung.
4. Thực hiện đăng nhập/phân quyền thật, validate giá/tồn kho/đơn hàng ở server.
5. Hoàn tất upload media, draft → preview → publish và lịch sử phiên bản.
6. Kiểm thử end-to-end trên Android/PC, sau đó mới triển khai production.

Không được coi bản hiện tại là website thương mại điện tử production.
