# iSTORE — Website bán iPhone

Website bán iPhone responsive, dùng chung một nguồn dữ liệu Supabase cho cửa hàng, quản trị và CMS.

## Website đã xuất bản

https://saigoneppvn-cell.github.io/iphone-store/

## Các giao diện
- `index.html`: trang cửa hàng, tìm kiếm, danh mục động, giỏ hàng, checkout COD và mã giảm giá.
- `product.html`: chi tiết sản phẩm, gallery, video, thông số kỹ thuật, đánh giá.
- `admin.html`: đăng nhập, dashboard dữ liệu thật, CRUD sản phẩm/danh mục/coupon, quản lý đơn hàng, khách hàng, đánh giá và cài đặt cửa hàng.
- `content-studio.html`: CMS chỉnh logo, banner, menu, nội dung trang chủ, ưu đãi, màu sắc, trang/bài viết; lưu nháp và xuất bản.
- `page.html`: hiển thị trang/bài viết do CMS xuất bản.

## Backend
- Supabase project: Singapore.
- PostgreSQL: sản phẩm, danh mục, đơn hàng, order items, coupon, review, site content, profiles, store settings.
- Supabase Auth: đăng nhập Admin/CMS.
- Supabase Storage: bucket `istore-media`, ảnh công khai đọc được; upload chỉ dành cho staff/admin; giới hạn 8 MB.
- RLS: kiểm soát truy cập theo vai trò.
- Checkout: RPC `create_store_order` khóa tồn kho, xác thực số lượng, tự tính giá, áp dụng coupon và ghi đơn trong một transaction.
- Frontend chỉ sử dụng publishable key. Không bao giờ đưa service-role/secret key vào trình duyệt hoặc GitHub.

## Nhánh và xuất bản
- `main`: bản GitHub Pages hiện tại, không tự động thay đổi trong quá trình phát triển.
- `feature/full-commerce-foundation`: nhánh đang hoàn thiện tích hợp Supabase.
- Chỉ đưa feature lên main sau khi kiểm thử và xác nhận bản phát hành.

## Cấu hình
Xem [backend/README.md](backend/README.md) để biết cách đăng nhập, cấu hình Supabase, CMS và triển khai.

## Lưu ý vận hành
- Supabase Free không thay thế sao lưu độc lập. Cần xuất dữ liệu định kỳ.
- Cửa hàng cần cập nhật giá, tồn kho, hình ảnh, hotline, email, địa chỉ và chính sách trước khi nhận đơn thật.
- Thanh toán hiện là COD. Chưa tích hợp cổng thanh toán trực tuyến.
- Không có chức năng tự động vận chuyển hoặc đồng bộ hãng vận chuyển.
