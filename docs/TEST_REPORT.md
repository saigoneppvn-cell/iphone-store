# Báo cáo kiểm thử iSTORE

Cập nhật: 12/12/2026
Nhánh: `feature/full-commerce-foundation`

## Đã triển khai

- Trang chủ có tìm kiếm, lọc danh mục, sắp xếp và giỏ hàng.
- Thẻ sản phẩm mở trang chi tiết theo SKU.
- Trang chi tiết có thư viện ảnh, video YouTube/MP4/WebM, mô tả, điểm nổi bật, bảng thông số kỹ thuật, giá, SKU và tồn kho.
- Admin cho phép biên tập tên, SKU, mô tả ngắn/dài, điểm nổi bật, thông số kỹ thuật, ảnh đại diện, gallery, video, giá, tồn kho và bảo hành.
- Admin có liên kết mở xem trang chi tiết.
- Đánh giá khách gửi lên ở trạng thái chờ duyệt; Admin có thể duyệt/xóa. Chỉ đánh giá được duyệt mới hiển thị trên trang sản phẩm.
- CMS có xem trước bản nháp và áp dụng cấu hình lên trang chủ trên cùng trình duyệt/origin.

## Kiểm tra tự động

Workflow `.github/workflows/validate.yml` kiểm tra JavaScript inline của `index.html`, `product.html`, `admin.html`, `content-studio.html` bằng `node --check`.

Run gần nhất: `48882811304`, trạng thái đang chạy tại thời điểm cập nhật tài liệu. Chỉ kết luận pass khi GitHub Actions trả về `success`. Kiểm tra cú pháp không thay thế kiểm thử browser end-to-end.

## Chưa phải production — các giới hạn còn lại

- Admin, storefront, product detail và CMS vẫn dùng localStorage; dữ liệu không đồng bộ giữa thiết bị/trình duyệt và có thể mất khi xóa dữ liệu web.
- CMS "áp dụng" chỉ lưu cấu hình cục bộ, không xuất bản lên website công khai.
- Đánh giá và trạng thái duyệt lưu cục bộ, chưa có database trung tâm, chống spam hoặc xác minh người mua.
- Chưa có backend/API, đăng nhập quản trị thật, phân quyền và nhật ký hoạt động.
- Chưa kết nối Google Sheets/Drive. Tài khoản Google hiện tại được chọn làm chủ dữ liệu nhưng môi trường này chưa được cấp quyền Google Drive/Sheets.
- Ảnh/video chỉ nhận URL công khai; upload media chưa lưu bền vững.
- Checkout chưa ghi đơn tập trung, chưa xác thực giá/tồn kho ở server, chưa có thanh toán hoặc thông báo đơn.
- GitHub Pages hiện chỉ deploy nhánh `main`; nhánh feature này chưa được xuất bản lên site chính.
- Chưa có kiểm thử trực tiếp trên Android/PC.

## Điều kiện bắt buộc trước khi xuất bản thương mại

1. Triển khai backend runtime và cấu hình secrets.
2. Tạo Google Sheet thuộc tài khoản chủ cửa hàng và cấp quyền backend.
3. Nối storefront, trang chi tiết, Admin, CMS, đánh giá và checkout vào cùng API/dữ liệu.
4. Hoàn thiện đăng nhập/phân quyền, media storage, draft/preview/publish, đơn hàng và kiểm tra tồn kho phía server.
5. Chạy kiểm thử end-to-end trên Android và PC.
6. Sau khi đạt các bước trên mới merge và deploy production.

Bản hiện tại là bản giao diện có một số luồng chức năng thử nghiệm; không được coi là website thương mại điện tử production.
