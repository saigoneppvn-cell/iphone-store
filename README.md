# iSTORE — Website bán iPhone

Dự án website cửa hàng iPhone, đang trong giai đoạn hoàn thiện giao diện và nền tảng quản trị.

## Nhánh triển khai
- Bản demo tĩnh: nhánh `main`, GitHub Pages.
- Bản thương mại đang phát triển: `feature/full-commerce-foundation`.

## Giao diện quản trị
Mở `admin.html` trên nhánh `feature/full-commerce-foundation` để xem dashboard và các màn hình quản trị.

**Lưu ý:** Dữ liệu hiện là dữ liệu mẫu lưu trên trình duyệt (localStorage). Chưa phải dữ liệu Google Sheets; chưa có đăng nhập bảo mật hoặc backend production.

## Kiến trúc dữ liệu mục tiêu
Website và trang quản trị → backend xác thực/phân quyền → Google Sheets của chủ cửa hàng. Không đưa thông tin xác thực Google hoặc khóa bí mật vào mã JavaScript chạy trên trình duyệt.

## Việc còn cần cấu hình trước bàn giao
1. Chốt tài khoản Google sở hữu bảng tính.
2. Tạo Google Sheet và cấu hình quyền truy cập.
3. Triển khai backend an toàn, xác thực quản trị viên.
4. Kết nối CRUD sản phẩm, đơn hàng, khách hàng với Sheets.
5. Kiểm thử luồng đặt hàng, phân quyền, lỗi mạng và sao lưu.
6. Triển khai website trên hosting có hỗ trợ backend (GitHub Pages chỉ phục vụ nội dung tĩnh).

Xem `docs/GOOGLE_SHEETS_HANDOFF.md` để biết các bước cần hoàn tất.
