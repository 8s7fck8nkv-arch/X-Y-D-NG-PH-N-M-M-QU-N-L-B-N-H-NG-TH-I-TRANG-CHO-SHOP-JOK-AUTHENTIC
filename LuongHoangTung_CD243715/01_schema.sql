CREATE DATABASE QuanLyShopJOKAuthentic;
GO
USE QuanLyShopJOKAuthentic;
GO

-- 1. Bảng Người dùng (Quản lý & Nhân viên)
CREATE TABLE NguoiDung (
    maND VARCHAR(20) PRIMARY KEY,
    hoTen NVARCHAR(100) NOT NULL,
    tenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    matKhau VARCHAR(255) NOT NULL,
    vaiTro NVARCHAR(20) NOT NULL CHECK (vaiTro IN (N'Quản lý', N'Nhân viên')),
    soDienThoai VARCHAR(15),
    trangThai NVARCHAR(20) DEFAULT N'Hoạt động' CHECK (trangThai IN (N'Hoạt động', N'Đã khóa'))
);

-- 2. Bảng Khách hàng
CREATE TABLE KhachHang (
    maKH VARCHAR(20) PRIMARY KEY,
    hoTen NVARCHAR(100) NOT NULL,
    soDienThoai VARCHAR(15) NOT NULL UNIQUE,
    diaChi NVARCHAR(255),
    soDoChieuCaoCanNang NVARCHAR(100),
    sizeThuongMac VARCHAR(20),
    phongCachSoThich NVARCHAR(255),
    ngayTao DATETIME DEFAULT GETDATE()
);

-- 3. Bảng Sản phẩm
CREATE TABLE SanPham (
    maSP VARCHAR(20) PRIMARY KEY,
    tenSP NVARCHAR(150) NOT NULL,
    thuongHieu NVARCHAR(50) NOT NULL,
    danhMuc NVARCHAR(50),
    loaiHang NVARCHAR(30) NOT NULL CHECK (loaiHang IN (N'Có sẵn', N'Đặt trước')),
    size VARCHAR(20) NOT NULL,
    mauSac NVARCHAR(50),
    giaNhap DECIMAL(18,2) NOT NULL CHECK (giaNhap >= 0),
    giaBan DECIMAL(18,2) NOT NULL CHECK (giaBan >= 0),
    soLuongTon INT NOT NULL DEFAULT 0 CHECK (soLuongTon >= 0),
    trangThai NVARCHAR(30) NOT NULL DEFAULT N'Còn hàng' 
        CHECK (trangThai IN (N'Còn hàng', N'Hết hàng', N'Hàng đặt trước'))
);

-- 4. Bảng Đơn hàng
CREATE TABLE DonHang (
    maDH VARCHAR(20) PRIMARY KEY,
    ngayTao DATETIME DEFAULT GETDATE(),
    loaiDon NVARCHAR(30) NOT NULL CHECK (loaiDon IN (N'Có sẵn', N'Đặt trước')),
    tongTien DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tongTien >= 0),
    tienCoc30 DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (tienCoc30 >= 0),
    daThanhToan DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (daThanhToan >= 0),
    conLai AS (tongTien - daThanhToan),
    trangThaiDon NVARCHAR(30) NOT NULL DEFAULT N'Chờ xác nhận'
        CHECK (trangThaiDon IN (N'Chờ xác nhận', N'Đã đặt cọc', N'Đang chờ hàng', N'Đã về hàng', N'Đang giao', N'Hoàn thành', N'Hủy', N'Đổi trả')),
    maKH VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES KhachHang(maKH),
    maND VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES NguoiDung(maND)
);

-- 5. Bảng Chi tiết đơn hàng
CREATE TABLE ChiTietDonHang (
    maCTDH INT IDENTITY(1,1) PRIMARY KEY,
    maDH VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES DonHang(maDH),
    maSP VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES SanPham(maSP),
    soLuong INT NOT NULL CHECK (soLuong > 0),
    donGia DECIMAL(18,2) NOT NULL CHECK (donGia >= 0),
    thanhTien AS (soLuong * donGia)
);

-- 6. Bảng Phiếu đổi trả
CREATE TABLE PhieuDoiTra (
    maPDT VARCHAR(20) PRIMARY KEY,
    maDH VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES DonHang(maDH),
    maND VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES NguoiDung(maND),
    ngayDoiTra DATETIME DEFAULT GETDATE(),
    loaiDoiTra NVARCHAR(30) NOT NULL CHECK (loaiDoiTra IN (N'Đổi size/mẫu', N'Trả hàng hoàn tiền')),
    lyDo NVARCHAR(255) NOT NULL,
    trangThaiXuLy NVARCHAR(30) DEFAULT N'Chờ xử lý' CHECK (trangThaiXuLy IN (N'Chờ xử lý', N'Đã xử lý', N'Từ chối'))
);

-- 7. Bảng Lịch sử nhập xuất kho
CREATE TABLE PhieuKho (
    maPK VARCHAR(20) PRIMARY KEY,
    maSP VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES SanPham(maSP),
    maND VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES NguoiDung(maND),
    loaiPhieu NVARCHAR(20) NOT NULL CHECK (loaiPhieu IN (N'Nhập kho', N'Xuất kho')),
    soLuong INT NOT NULL CHECK (soLuong > 0),
    ngayLap DATETIME DEFAULT GETDATE(),
    ghiChu NVARCHAR(255)
);

-- 8. Bảng Chi phí kinh doanh
CREATE TABLE ChiPhi (
    maCP INT IDENTITY(1,1) PRIMARY KEY,
    tenKhoanChi NVARCHAR(150) NOT NULL,
    soTien DECIMAL(18,2) NOT NULL CHECK (soTien >= 0),
    ngayPhatSinh DATETIME DEFAULT GETDATE(),
    ghiChu NVARCHAR(255),
    maND VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES NguoiDung(maND)
);

-- 9. Bảng Lịch sử thay đổi & Phê duyệt sửa/xóa (Audit Log)
CREATE TABLE LichSuThayDoi (
    maLog INT IDENTITY(1,1) PRIMARY KEY,
    maND VARCHAR(20) NOT NULL FOREIGN KEY REFERENCES NguoiDung(maND),
    nguoiDuyet VARCHAR(20) NULL FOREIGN KEY REFERENCES NguoiDung(maND),
    tenBang NVARCHAR(50) NOT NULL,
    maBanGhi VARCHAR(50) NOT NULL,
    loaiTacDong NVARCHAR(20) NOT NULL CHECK (loaiTacDong IN (N'Thêm', N'Sửa', N'Xóa')),
    noiDungCu NVARCHAR(MAX),
    noiDungMoi NVARCHAR(MAX),
    lyDo NVARCHAR(255),
    trangThaiDuyet NVARCHAR(30) DEFAULT N'Chờ phê duyệt' 
        CHECK (trangThaiDuyet IN (N'Chờ phê duyệt', N'Đã duyệt', N'Từ chối')),
    thoiGian DATETIME DEFAULT GETDATE()
);
GO
