USE QuanLyShopJOKAuthentic;
GO

-- =============================================
-- 1. VIEW: Thống kê doanh thu & công nợ đơn hàng
-- =============================================
CREATE VIEW vw_BaoCaoDonHang AS
SELECT 
    dh.maDH,
    dh.ngayTao,
    kh.hoTen AS tenKhachHang,
    kh.soDienThoai,
    nd.hoTen AS nhanVienPhuTrach,
    dh.loaiDon,
    dh.tongTien,
    dh.tienCoc30,
    dh.daThanhToan,
    dh.conLai,
    dh.trangThaiDon
FROM DonHang dh
JOIN KhachHang kh ON dh.maKH = kh.maKH
JOIN NguoiDung nd ON dh.maND = nd.maND;
GO

-- =============================================
-- 2. FUNCTION: Tính tiền đặt cọc 30% mặc định
-- =============================================
CREATE FUNCTION fn_TinhTienCoc30 (@TongTien DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN ROUND(@TongTien * 0.30, 0);
END;
GO

-- =============================================
-- 3. STORED PROCEDURE: Phê duyệt yêu cầu sửa/xóa
-- =============================================
CREATE PROCEDURE sp_PheDuyetYeuCau
    @maLog INT,
    @maQuanLy VARCHAR(20),
    @trangThai NVARCHAR(30) -- N'Đã duyệt' hoặc N'Từ chối'
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM NguoiDung WHERE maND = @maQuanLy AND vaiTro = N'Quản lý')
    BEGIN
        RAISERROR(N'Chỉ Quản lý mới có quyền phê duyệt!', 16, 1);
        RETURN;
    END

    UPDATE LichSuThayDoi
    SET trangThaiDuyet = @trangThai,
        nguoiDuyet = @maQuanLy
    WHERE maLog = @maLog;
END;
GO

-- =============================================
-- 4. TRIGGER: Tự động cập nhật tổng tiền & cọc 30% khi thêm chi tiết đơn
-- =============================================
CREATE TRIGGER trg_CapNhatTongTienDonHang
ON ChiTietDonHang
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dh
    SET dh.tongTien = ISNULL(t.Tong, 0),
        dh.tienCoc30 = dbo.fn_TinhTienCoc30(ISNULL(t.Tong, 0))
    FROM DonHang dh
    LEFT JOIN (
        SELECT maDH, SUM(soLuong * donGia) AS Tong
        FROM ChiTietDonHang
        GROUP BY maDH
    ) t ON dh.maDH = t.maDH
    WHERE dh.maDH IN (
        SELECT maDH FROM inserted
        UNION
        SELECT maDH FROM deleted
    );
END;
GO

-- =============================================
-- 5. TRIGGER: Tự động cập nhật tồn kho khi lập phiếu nhập/xuất
-- =============================================
CREATE TRIGGER trg_CapNhatTonKho
ON PhieuKho
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE sp
    SET sp.soLuongTon = sp.soLuongTon + 
        CASE WHEN i.loaiPhieu = N'Nhập kho' THEN i.soLuong ELSE -i.soLuong END,
        sp.trangThai = CASE 
            WHEN (sp.soLuongTon + CASE WHEN i.loaiPhieu = N'Nhập kho' THEN i.soLuong ELSE -i.soLuong END) > 0 
            THEN N'Còn hàng' ELSE N'Hết hàng' END
    FROM SanPham sp
    JOIN inserted i ON sp.maSP = i.maSP;
END;
GO
