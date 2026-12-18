USE QuanLyShopJOKAuthentic;
GO

-- Người dùng (5 thành viên nhóm No Name)
INSERT INTO NguoiDung (maND, hoTen, tenDangNhap, matKhau, vaiTro, soDienThoai) VALUES
('ND01', N'Nguyễn Văn Linh', 'linhnv', 'hash_123456', N'Quản lý', '0901000001'),
('ND02', N'Phạm Tuấn Phong', 'phongpt', 'hash_123456', N'Nhân viên', '0901000002'),
('ND03', N'Nguyễn Đăng Huy', 'huynd', 'hash_123456', N'Nhân viên', '0901000003'),
('ND04', N'Lương Hoàng Tùng', 'tunglh', 'hash_123456', N'Nhân viên', '0901000004'),
('ND05', N'Đỗ Thu Huyền', 'huyendt', 'hash_123456', N'Nhân viên', '0901000005');

-- Khách hàng
INSERT INTO KhachHang (maKH, hoTen, soDienThoai, diaChi, soDoChieuCaoCanNang, sizeThuongMac, phongCachSoThich) VALUES
('KH01', N'Trần Minh Anh', '0912345678', N'Cầu Giấy, Hà Nội', N'1m62 - 50kg', 'S', N'Đồ thể thao Nike/Adidas'),
('KH02', N'Lê Hoàng Nam', '0987654321', N'Đống Đa, Hà Nội', N'1m75 - 70kg', 'L', N'Áo khoác, quần jogger'),
('KH03', N'Nguyễn Thảo Vy', '0933445566', N'Hoàng Mai, Hà Nội', N'1m58 - 46kg', 'XS', N'Chân váy tennis, croptop');

-- Sản phẩm
INSERT INTO SanPham (maSP, tenSP, thuongHieu, danhMuc, loaiHang, size, mauSac, giaNhap, giaBan, soLuongTon, trangThai) VALUES
('SP01', N'Chân váy Tennis Nike Court', 'Nike', N'Váy thể thao', N'Có sẵn', 'S', N'Trắng', 950000, 1450000, 10, N'Còn hàng'),
('SP02', N'Bộ đồ thể thao Adidas Originals', 'Adidas', N'Set đồ', N'Có sẵn', 'M', N'Đen', 1600000, 2400000, 5, N'Còn hàng'),
('SP03', N'Áo khoác gió Adidas Windbreaker', 'Adidas', N'Áo khoác', N'Đặt trước', 'L', N'Xanh navy', 1800000, 2700000, 0, N'Hàng đặt trước');

-- Đơn hàng
INSERT INTO DonHang (maDH, loaiDon, tongTien, tienCoc30, daThanhToan, trangThaiDon, maKH, maND) VALUES
('DH01', N'Có sẵn', 1450000, 435000, 1450000, N'Hoàn thành', 'KH01', 'ND02'),
('DH02', N'Đặt trước', 2700000, 810000, 810000, N'Đã đặt cọc', 'KH02', 'ND03');

-- Chi tiết đơn hàng
INSERT INTO ChiTietDonHang (maDH, maSP, soLuong, donGia) VALUES
('DH01', 'SP01', 1, 1450000),
('DH02', 'SP03', 1, 2700000);

-- Phiếu kho
INSERT INTO PhieuKho (maPK, maSP, maND, loaiPhieu, soLuong, ghiChu) VALUES
('PK01', 'SP01', 'ND01', N'Nhập kho', 11, N'Nhập lô hàng Nike đầu tháng'),
('PK02', 'SP02', 'ND01', N'Nhập kho', 5, N'Nhập lô hàng Adidas');

-- Chi phí
INSERT INTO ChiPhi (tenKhoanChi, soTien, ghiChu, maND) VALUES
(N'Phí vận chuyển nhập hàng', 350000, N'Ship nội địa', 'ND01'),
(N'Túi gói hàng & hộp JOK Authentic', 200000, N'Vật tư đóng gói', 'ND01');
GO
