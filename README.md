# iSTORE — Website bán iPhone

Dự án website cửa hàng iPhone, đang trong giai đoạn hoàn thiện giao diện và nền tảng quản trị.

## Nhánh triển khai
- Bản demo tĩnh: nhánh `main`, GitHub Pages.
- Bản thương mại đang phát triển: `feature/full-commerce-foundation`.

## Giao diện cửa hàng và quản trị
- `index.html`: trang chủ, tìm kiếm, lọc/sắp xếp sản phẩm và giỏ hàng.
- `product.html`: trang chi tiết gồm thư viện ảnh, video, mô tả, điểm nổi bật, thông số kỹ thuật và đánh giá có kiểm duyệt.
- `admin.html`: quản lý sản phẩm; biên tập mô tả, thông số, gallery, video và duyệt đánh giá.

## Giao diện quản trị
- `admin.html`: dashboard quản trị cửa hàng.
- `content-studio.html`: CMS / Website Builder responsive, chỉnh sửa nội dung trang chủ, header, menu, banner, khu vực sản phẩm, footer, trang/bài viết, thư viện media và màu giao diện.
- Hướng dẫn CMS: `docs/CONTENT_STUDIO.md`.

Mở [Content Studio](content-studio.html) trên nhánh `feature/full-commerce-foundation`.

**Lưu ý:** Content Studio hiện là giao diện biên tập và xem trước. Bản nháp và trạng thái áp dụng nội dung hiện lưu trong localStorage của trình duyệt. Xem trước có thể đọc bản nháp; áp dụng chỉ thay đổi trang chủ trên cùng trình duyệt/origin, không phải xuất bản online. Upload ảnh mới hiện chỉ xem trước trong phiên, chưa lưu file lên máy chủ.

## Kiến trúc dữ liệu mục tiêu
Website và trang quản trị → backend xác thực/phân quyền → Google Sheets của chủ cửa hàng. Hình ảnh lưu ở dịch vụ lưu trữ file riêng; Google Sheets lưu URL và metadata. Không đưa thông tin xác thực Google hoặc khóa bí mật vào mã JavaScript chạy trên trình duyệt.

## Việc còn cần cấu hình trước bàn giao
1. Chốt tài khoản Google sở hữu bảng tính.
2. Tạo Google Sheet và cấu hình quyền truy cập.
3. Triển khai backend an toàn, xác thực quản trị viên.
4. Kết nối CMS, CRUD sản phẩm, đơn hàng, khách hàng với backend/Sheets.
5. Bổ sung upload ảnh bền vững, draft/preview/publish và lịch sử phiên bản.
6. Kiểm thử responsive, phân quyền, lỗi mạng và sao lưu.
7. Triển khai website trên hosting có hỗ trợ backend (GitHub Pages chỉ phục vụ nội dung tĩnh).

Xem `docs/GOOGLE_SHEETS_HANDOFF.md`, `docs/CONTENT_STUDIO.md` và `docs/TEST_REPORT.md` để biết chi tiết chức năng, giới hạn và các bước còn lại.
