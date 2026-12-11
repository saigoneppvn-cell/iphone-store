# iSTORE — kế hoạch hoàn thiện để bàn giao

## Mục tiêu
Chuyển bản demo tĩnh hiện tại thành cửa hàng iPhone có thể vận hành, có khu vực khách hàng và trang quản trị riêng.

## Kiến trúc đề xuất
- Frontend: Next.js + TypeScript, triển khai trên Vercel.
- Backend/data/auth: Supabase (PostgreSQL, Auth, Storage, Row Level Security).
- Source of truth: repository GitHub này.
- Thanh toán: COD trước; tích hợp cổng thanh toán sau khi khách hàng cung cấp tài khoản merchant hợp lệ.
- Không lưu thông tin thẻ; không đưa Supabase service-role key vào trình duyệt.

## Phân hệ
1. Storefront: trang chủ, danh mục, tìm kiếm/lọc/sắp xếp, trang chi tiết, ảnh, biến thể/dung lượng/màu, tồn kho, giỏ hàng, checkout, mã giảm giá, trang tra cứu đơn.
2. Admin: đăng nhập, dashboard, CRUD sản phẩm/danh mục/ảnh/biến thể, tồn kho, đơn hàng và trạng thái, khách hàng, coupon, banner/nội dung, cấu hình cửa hàng, nhân viên/phân quyền, audit log.
3. Vận hành: validate dữ liệu phía server, chống đặt hàng giá giả từ client, quản lý secrets bằng environment variables, sao lưu và tài liệu khôi phục.
4. Bàn giao: README, sơ đồ dữ liệu, hướng dẫn deploy, tạo admin đầu tiên, cấu hình domain/email/thanh toán, checklist nghiệm thu.

## Quy tắc bảo mật bắt buộc
- Không có mật khẩu admin mặc định được hard-code.
- Tạo tài khoản qua Supabase Auth; nâng role admin bằng thao tác chủ sở hữu trong SQL Editor.
- Bật RLS cho mọi bảng; khách chỉ đọc/sửa dữ liệu thuộc quyền của họ.
- Tạo đơn và tính giá ở server; trình duyệt không được tự quyết định tổng tiền hoặc trạng thái thanh toán.
- Service-role key chỉ dùng ở server, tuyệt đối không commit lên GitHub.
- Các thao tác quản trị quan trọng ghi audit log.

## Trạng thái
- [x] Kiểm tra repo và giữ nguyên bản demo hiện tại trên main.
- [x] Tạo nhánh triển khai riêng: feature/full-commerce-foundation.
- [x] Tạo schema nền tảng có RLS, roles, products, variants, inventory, orders, coupons, settings, audit logs.
- [ ] Xây storefront ứng dụng.
- [ ] Xây admin dashboard và auth.
- [ ] Xây server checkout, tra cứu đơn, quy trình COD.
- [ ] Kết nối Supabase project và Storage.
- [ ] Kiểm thử bảo mật, responsive, luồng đặt hàng.
- [ ] Triển khai staging/production và bàn giao.

## Các cấu hình cần chủ cửa hàng cung cấp ở giai đoạn kết nối
- Supabase project URL và anon/publishable key (có thể đặt trực tiếp trong Vercel env; không gửi service-role key qua chat).
- Tên miền và tài khoản Vercel thuộc quyền khách hàng.
- Hotline, email, địa chỉ, chính sách giao hàng/đổi trả/bảo hành.
- Thông tin merchant của VNPay/MoMo nếu muốn thanh toán trực tuyến.
