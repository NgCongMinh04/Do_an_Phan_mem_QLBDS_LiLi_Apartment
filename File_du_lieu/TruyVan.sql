Use test 
-- Trigger 1: Tạo tài khoản 
CREATE OR ALTER TRIGGER trg_Auto_IDTaiKhoan
ON QuanLyTaiKhoan
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    ----------------------------------------------------
    -- 1) Lấy ID_TK_INT lớn nhất hiện tại
    ----------------------------------------------------
    DECLARE @MaxID INT;

    SELECT @MaxID = ISNULL(MAX(ID_TK_INT), 0)
    FROM QuanLyTaiKhoan;

    ----------------------------------------------------
    -- 2) Đánh số tăng dần cho các dòng mới insert
    ----------------------------------------------------
    ;WITH NewRows AS (
        SELECT 
            i.TenTK,
            i.MatKhau,
            ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS rn
        FROM inserted i
    )
    ----------------------------------------------------
    -- 3) Cập nhật ID_TK_INT + ID_TaiKhoan + mặc định PQ002
    ----------------------------------------------------
    UPDATE tk
    SET 
        tk.ID_TK_INT   = @MaxID + nr.rn,
        tk.ID_TaiKhoan = 'TK' + RIGHT('000000' + CAST(@MaxID + nr.rn AS VARCHAR(10)), 6),
        tk.ID_PhanQuyen = 'PQ002'
    FROM QuanLyTaiKhoan tk
    INNER JOIN inserted i 
        ON tk.TenTK = i.TenTK   -- Key phù hợp vì TenTK UNIQUE
    INNER JOIN NewRows nr
        ON nr.TenTK = i.TenTK;
END;
GO
-- sửa bảng tài khoản 
ALTER TABLE QuanLyTaiKhoan
ALTER COLUMN MatKhau VARCHAR(500) NOT NULL;
-- Kiểm tra tài khoản 
SELECT * FROM QuanLyTaiKhoan;

Insert QuanLyTaiKhoan (ID_TaiKhoan, TenTK , MatKhau ,ID_PhanQuyen ) 
Values ('011s','suphu112','pass1111','PQ002')

-- Ngày 19 / 11 / 2025 
ALTER TABLE Du_An
ADD ID_Nhanvien char(10) null
FOREIGN KEY (ID_Nhanvien) REFERENCES NhanVien(MaNV);

-- Ngày 20/ 11 / 2025 
ALTER TABLE LichSuCoc
ADD SoTienThanhToan BIGINT NULL;
ALTER TABLE LichSuCoc
ADD CONSTRAINT CK_LSC_SoTienThanhToan CHECK (SoTienThanhToan >= 0);
-- Tạo bảng view dữ liệu 
Select year(ls.HanThanhToan) as 'Nam',month(ls.HanThanhToan) as 'Thang', 
Sum( case when ls.TrangThaiCoc = N'Hoàn tất' then bds.Gia * bds.HoaHong 
	 else ls.SoTienThanhToan end) /1000000  as 'Tongdoanhthu'

from dbo.LichSuCoc ls
join dbo.BatDongSan bds on bds.ID_BatDongSan = ls.ID_BatDongSan
join dbo.NhanVien nv on nv.MaNV = ls.MaNV
join dbo.KhachHang kh on kh.ID_KhachHang = ls.ID_KhachHang
where ls.TrangThaiCoc = N'Hoàn tất' or ls.TrangThaiCoc = N'Hủy'
group by year(ls.HanThanhToan),month(ls.HanThanhToan)
-- ham chon doanh thu cao 
SELECT TOP 3 nv.Full_name,
       SUM(
            CASE 
                WHEN ls.TrangThaiCoc = N'Hoàn tất' THEN bds.Gia * bds.HoaHong
                ELSE ls.SoTienThanhToan 
            END
          ) / 1000000 AS TongDoanhThu -- tính theo triệu
FROM dbo.LichSuCoc ls
JOIN dbo.BatDongSan bds ON bds.ID_BatDongSan = ls.ID_BatDongSan
JOIN dbo.NhanVien nv ON nv.MaNV = ls.MaNV
JOIN dbo.KhachHang kh ON kh.ID_KhachHang = ls.ID_KhachHang
WHERE ls.TrangThaiCoc = N'Hoàn tất' OR ls.TrangThaiCoc = N'Hủy'
GROUP BY nv.Full_name;
-- ham 
Select nv.Full_name, ls.NgayCoc , ls.HanThanhToan , ls.SoTienCoc , ls.TongGiaTri ,  bds.ID_BatDongSan , bds.Gia , ls.TrangThaiCoc
from dbo.LichSuCoc ls
JOIN dbo.NhanVien nv ON nv.MaNV = ls.MaNV
JOIN dbo.BatDongSan bds ON bds.ID_BatDongSan = ls.ID_BatDongSan 
order by ls.NgayCoc desc 

Select nv.MaNV , nv.Full_name , nv.LuongCung 
from dbo.LichSuCoc ls
join dbo.BatDongSan bds on bds.ID_BatDongSan = ls.ID_BatDongSan
join dbo.NhanVien nv on nv.MaNV = ls.MaNV
group by nv.MaNV , nv.Full_name , nv.LuongCung

Sum( case when ls.TrangThaiCoc = N'Hoàn tất' then bds.Gia * bds.HoaHong 
	 else ls.SoTienThanhToan end) /1000000  as 'Tongdoanhthu'

-- 1) Doanh thu cho NHÂN VIÊN QUẢN LÝ DỰ ÁN
WITH DoanhThuQL AS (
    SELECT
        da.ID_NhanVien AS MaNV,
        SUM(
            CASE 
                WHEN ls.TrangThaiCoc = N'Hoàn tất' 
                    THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)
                WHEN ls.TrangThaiCoc = N'Hủy'
                    THEN ISNULL(ls.SoTienThanhToan,0)
                ELSE 0
            END
        ) AS DoanhThuDuAn
    FROM Du_An da
    LEFT JOIN BatDongSan bds ON da.ID_Du_An = bds.ID_Du_An
    LEFT JOIN LichSuCoc ls ON ls.ID_BatDongSan = bds.ID_BatDongSan
    GROUP BY da.ID_NhanVien
),

-- 2) Doanh thu cho NHÂN VIÊN BÁN (nhân viên có trong LSC)
DoanhThuBan AS (
    SELECT
        ls.MaNV,
        SUM(
            CASE 
                WHEN ls.TrangThaiCoc = N'Hoàn tất'
                    THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)
                WHEN ls.TrangThaiCoc = N'Hủy'
                    THEN ISNULL(ls.SoTienThanhToan,0)
                ELSE 0
            END
        ) AS DoanhThuBanHang
    FROM LichSuCoc ls
    JOIN BatDongSan bds ON bds.ID_BatDongSan = ls.ID_BatDongSan
    WHERE ls.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
    GROUP BY ls.MaNV
)

-- 3) GHÉP 2 LOẠI DOANH THU VÀ LƯƠNG
SELECT
    nv.MaNV,
    nv.Full_name,
    ISNULL(nv.LuongCung,0) AS LuongCung,

    -- LƯƠNG HOA HỒNG DỰ ÁN (CHỈ NV QUẢN LÝ)
    ISNULL(dtql.DoanhThuDuAn,0) * 0.05 AS LuongHoaHong_QuanLy,

    -- LƯƠNG DOANH THU TỪ BÁN HÀNG (CHỈ NV BÁN)
    ISNULL(dtb.DoanhThuBanHang,0) * 0.6 AS LuongDoanhThu_BanHang,

    -- TỔNG LƯƠNG = lương cứng + hoa hồng quản lý + doanh thu bán
    ISNULL(nv.LuongCung,0)
        + (ISNULL(dtql.DoanhThuDuAn,0) * 0.05)
        + ISNULL(dtb.DoanhThuBanHang,0) * 0.6  AS TongLuong,

    -- Tổng doanh thu theo quản lý dự án
    ISNULL(dtql.DoanhThuDuAn,0) AS DoanhThu_QuanLyDuAn,

    -- Tổng doanh thu theo bán hàng
    ISNULL(dtb.DoanhThuBanHang,0) AS DoanhThu_BanHang

FROM NhanVien nv
LEFT JOIN DoanhThuQL dtql ON nv.MaNV = dtql.MaNV
LEFT JOIN DoanhThuBan dtb ON nv.MaNV = dtb.MaNV
ORDER BY nv.MaNV;

select * from dbo.Du_an
where  ID_nhanvien = 'NV00043' 

CREATE VIEW v_BaoCaoLuongNhanVien
AS
    -- 1) Doanh thu cho NHÂN VIÊN QUẢN LÝ DỰ ÁN
    WITH DoanhThuQL AS (
        SELECT
            da.ID_NhanVien AS MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất' 
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)
                    WHEN ls.TrangThaiCoc = N'Hủy'
                        THEN ISNULL(ls.SoTienThanhToan,0)
                    ELSE 0
                END
            ) AS DoanhThuDuAn
        FROM Du_An da
        LEFT JOIN BatDongSan bds 
            ON da.ID_Du_An = bds.ID_Du_An
        LEFT JOIN LichSuCoc ls 
            ON ls.ID_BatDongSan = bds.ID_BatDongSan
        GROUP BY da.ID_NhanVien
    ),

    -- 2) Doanh thu cho NHÂN VIÊN BÁN (nhân viên có trong LSC)
    DoanhThuBan AS (
        SELECT
            ls.MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất'
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)
                    WHEN ls.TrangThaiCoc = N'Hủy'
                        THEN ISNULL(ls.SoTienThanhToan,0)
                    ELSE 0
                END
            ) AS DoanhThuBanHang
        FROM LichSuCoc ls
        JOIN BatDongSan bds 
            ON bds.ID_BatDongSan = ls.ID_BatDongSan
        WHERE ls.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
        GROUP BY ls.MaNV
    )

    -- 3) GHÉP 2 LOẠI DOANH THU VÀ LƯƠNG
    SELECT
        nv.MaNV,
        nv.Full_name,
        ISNULL(nv.LuongCung,0) AS LuongCung,

        -- LƯƠNG HOA HỒNG DỰ ÁN (CHỈ NV QUẢN LÝ)
        ISNULL(dtql.DoanhThuDuAn,0) * 0.05 AS LuongHoaHong_QuanLy,

        -- LƯƠNG DOANH THU TỪ BÁN HÀNG (CHỈ NV BÁN)
        ISNULL(dtb.DoanhThuBanHang,0) * 0.6 AS LuongDoanhThu_BanHang,

        -- TỔNG LƯƠNG = lương cứng + hoa hồng quản lý + doanh thu bán
        ISNULL(nv.LuongCung,0)
            + (ISNULL(dtql.DoanhThuDuAn,0) * 0.05)
            + (ISNULL(dtb.DoanhThuBanHang,0) * 0.6) AS TongLuong,

        -- Tổng doanh thu theo quản lý dự án
        ISNULL(dtql.DoanhThuDuAn,0) AS DoanhThu_QuanLyDuAn,

        -- Tổng doanh thu theo bán hàng
        ISNULL(dtb.DoanhThuBanHang,0) AS DoanhThu_BanHang
    FROM NhanVien nv
    LEFT JOIN DoanhThuQL dtql 
        ON nv.MaNV = dtql.MaNV
    LEFT JOIN DoanhThuBan dtb 
        ON nv.MaNV = dtb.MaNV;
GO

select * from v_BaoCaoLuongNhanVien

GRANT SELECT ON dbo.fn_BangLuong_TheoThoiGian TO [sa];
CREATE FUNCTION fn_BangLuong_TheoThoiGian
(
    @TuNgay DATE,
    @DenNgay DATE
)
RETURNS TABLE
AS
RETURN
(

    -- 1) Doanh thu cho NHÂN VIÊN QUẢN LÝ DỰ ÁN
    WITH DoanhThuQL AS (
        SELECT
            da.ID_NhanVien AS MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)

                    WHEN ls.TrangThaiCoc = N'Hủy'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(ls.SoTienThanhToan,0)

                    ELSE 0
                END
            ) AS DoanhThuDuAn
        FROM Du_An da
        LEFT JOIN BatDongSan bds ON da.ID_Du_An = bds.ID_Du_An
        LEFT JOIN LichSuCoc ls ON ls.ID_BatDongSan = bds.ID_BatDongSan
        GROUP BY da.ID_NhanVien
    ),

    -- 2) Doanh thu theo NHÂN VIÊN BÁN
    DoanhThuBan AS (
        SELECT
            ls.MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)

                    WHEN ls.TrangThaiCoc = N'Hủy'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(ls.SoTienThanhToan,0)

                    ELSE 0
                END
            ) AS DoanhThuBanHang
        FROM LichSuCoc ls
        JOIN BatDongSan bds 
            ON bds.ID_BatDongSan = ls.ID_BatDongSan
        WHERE ls.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
        GROUP BY ls.MaNV
    )

    -- 3) GHÉP BẢNG LƯƠNG
    SELECT
        nv.MaNV,
        nv.Full_name,
        ISNULL(nv.LuongCung,0) AS LuongCung,

        ISNULL(dtql.DoanhThuDuAn,0) * 0.05 AS LuongHoaHong_QuanLy,

        ISNULL(dtb.DoanhThuBanHang,0) * 0.6 AS LuongDoanhThu_BanHang,

        (ISNULL(nv.LuongCung,0)
        + ISNULL(dtql.DoanhThuDuAn,0) * 0.05
        + ISNULL(dtb.DoanhThuBanHang,0) * 0.6) AS TongLuong,

        ISNULL(dtql.DoanhThuDuAn,0) AS DoanhThu_QuanLyDuAn,
        ISNULL(dtb.DoanhThuBanHang,0) AS DoanhThu_BanHang
    FROM NhanVien nv
    LEFT JOIN DoanhThuQL dtql ON nv.MaNV = dtql.MaNV
    LEFT JOIN DoanhThuBan dtb ON nv.MaNV = dtb.MaNV
);
GO

SELECT *
FROM fn_BangLuong_TheoThoiGian('2025-11-01', '2025-11-30')
ORDER BY MaNV;

SELECT 
                           ls.ID_PhieuCoc,
                           kh.Full_name_KH AS TenKhach,
                           kh.Email_KH ,
                           kh.SDT_KH,
						   ls.GhiChu as diachi,
                           bds.ID_BatDongSan,
                           ls.NgayCoc,
                           ls.HanThanhToan,
                           ls.SoTienCoc,
                           ls.TongGiaTri,
                           ls.TrangThaiCoc,
                           nv.Full_name AS NhanVienLapPhieu
                       FROM LichSuCoc ls
                       JOIN KhachHang kh ON kh.ID_KhachHang = ls.ID_KhachHang
                       JOIN BatDongSan bds ON bds.ID_BatDongSan = ls.ID_BatDongSan
                       JOIN NhanVien nv ON nv.MaNV = ls.MaNV

CREATE FUNCTION dbo.fn_PhieuCoc_ByID
(
    @ID_PhieuCoc CHAR(10)
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        ls.ID_PhieuCoc,
        kh.Full_name_KH AS TenKhach,
        kh.Email_KH,
        kh.SDT_KH,
        ls.GhiChu AS DiaChi,
        bds.ID_BatDongSan,
        ls.NgayCoc,
        ls.HanThanhToan,
        ls.SoTienCoc,
        ls.TongGiaTri,
        ls.TrangThaiCoc,
        nv.Full_name AS NhanVienLapPhieu
    FROM LichSuCoc ls
    JOIN KhachHang kh 
        ON kh.ID_KhachHang = ls.ID_KhachHang
    JOIN BatDongSan bds 
        ON bds.ID_BatDongSan = ls.ID_BatDongSan
    JOIN NhanVien nv 
        ON nv.MaNV = ls.MaNV
    WHERE ls.ID_PhieuCoc = @ID_PhieuCoc
);
GO
SELECT *
FROM dbo.fn_PhieuCoc_ByID('PC0000001 ');


create view v_phieucoc as
SELECT 
                           ls.ID_PhieuCoc,
                           kh.Full_name_KH AS TenKhach,
                           kh.Email_KH ,
                           kh.SDT_KH,
						   ls.GhiChu as diachi,
                           bds.ID_BatDongSan,
                           ls.NgayCoc,
                           ls.HanThanhToan,
                           ls.SoTienCoc,
                           ls.TongGiaTri,
                           ls.TrangThaiCoc,
                           nv.Full_name AS NhanVienLapPhieu
                       FROM LichSuCoc ls
                       JOIN KhachHang kh ON kh.ID_KhachHang = ls.ID_KhachHang
                       JOIN BatDongSan bds ON bds.ID_BatDongSan = ls.ID_BatDongSan
                       JOIN NhanVien nv ON nv.MaNV = ls.MaNV

create view v_doanhthu as
SELECT 
    lsc.ID_PhieuCoc,
    nv.MaNV,
    nv.Full_name,
    kh.Full_name_KH,
    pttt.TenPTTT,
    bds.ID_BatDongSan,
    CASE 
        WHEN lsc.TrangThaiCoc = N'Hoàn tất' 
            THEN (bds.Gia * bds.HoaHong) / 1000000.0      -- doanh thu khi hoàn tất
        ELSE lsc.SoTienThanhToan / 1000000.0              -- doanh thu (tạm tính) khi hủy
    END AS DoanhThu,
    lsc.TrangThaiCoc , 
	lsc.HanThanhToan 
FROM dbo.LichSuCoc lsc
JOIN dbo.BatDongSan   bds  ON lsc.ID_BatDongSan  = bds.ID_BatDongSan
JOIN dbo.NhanVien     nv   ON nv.MaNV           = lsc.MaNV 
JOIN dbo.KhachHang    kh   ON kh.ID_KhachHang   = lsc.ID_KhachHang
JOIN dbo.PhuongThucTT pttt ON pttt.ID_PTTT      = lsc.ID_PTTT 
WHERE lsc.TrangThaiCoc IN (N'Hoàn tất', N'Hủy');


CREATE FUNCTION dbo.fn_LocTheoHanThanhToan
(
    @TuNgay   DATE,
    @DenNgay  DATE
)
RETURNS TABLE
AS
RETURN
(
    WITH BaseData AS
    (
        SELECT 
            lsc.ID_PhieuCoc,
            nv.MaNV,
            nv.Full_name,
            kh.Full_name_KH,
            pttt.TenPTTT,
            bds.ID_BatDongSan,
            CASE 
                WHEN lsc.TrangThaiCoc = N'Hoàn tất' 
                    THEN (bds.Gia * bds.HoaHong) / 1000000.0
                ELSE lsc.SoTienThanhToan / 1000000.0
            END AS DoanhThu,
            lsc.TrangThaiCoc, 
            lsc.HanThanhToan
        FROM dbo.LichSuCoc     lsc
        JOIN dbo.BatDongSan    bds  ON lsc.ID_BatDongSan = bds.ID_BatDongSan
        JOIN dbo.NhanVien      nv   ON nv.MaNV           = lsc.MaNV 
        JOIN dbo.KhachHang     kh   ON kh.ID_KhachHang   = lsc.ID_KhachHang
        JOIN dbo.PhuongThucTT  pttt ON pttt.ID_PTTT      = lsc.ID_PTTT 
        WHERE 
            lsc.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
            AND lsc.HanThanhToan BETWEEN @TuNgay AND @DenNgay
    )
    SELECT
        b.*,
        @TuNgay  AS TuNgay,
        @DenNgay AS DenNgay,

        -- Tổng số phiếu trong kết quả
        COUNT(*) OVER() AS TongSoPhieu,

        -- Số phiếu có trạng thái Hoàn tất
        SUM(CASE WHEN b.TrangThaiCoc = N'Hoàn tất' THEN 1 ELSE 0 END) OVER() AS SoPhieuHoanThanh
    FROM BaseData b
);

CREATE TRIGGER trg_AutoMaNhanVien
ON NhanVien
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NewMaNV CHAR(10);

    -- Lấy mã lớn nhất hiện tại
    SELECT @NewMaNV = 
        'NV' + RIGHT('00000' + 
            CAST(
                ISNULL(
                    (SELECT MAX(CAST(SUBSTRING(MaNV, 3, 10) AS INT)) FROM NhanVien), 
                    0
                ) + 1 AS VARCHAR(10)
            ), 5);

    -- Chèn dữ liệu mới vào bảng NhanVien
    INSERT INTO NhanVien
    (
        MaNV, MaPB, ID_TaiKhoan, Full_name, NgaySinh, Ngayvaolam, Ngaynghilam,
        GioiTinh_NV, SDT_NV, Email_NV, ChucVu, LuongCung, NganHangck,
        STK_chuyenkhoan, CCCD_NV, ID_NV_INT
    )
    SELECT 
        @NewMaNV, MaPB, ID_TaiKhoan, Full_name, NgaySinh, Ngayvaolam, Ngaynghilam,
        GioiTinh_NV, SDT_NV, Email_NV, ChucVu, LuongCung, NganHangck,
        STK_chuyenkhoan, CCCD_NV, ID_NV_INT
    FROM inserted;
END;
GO

CREATE TRIGGER trg_AutoIDKhachHang
ON KhachHang
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NextNumber INT;
    DECLARE @NewID CHAR(10);

    -- Lấy số lớn nhất hiện có, cắt bỏ 'KH'
    SELECT @NextNumber = ISNULL(MAX(CAST(SUBSTRING(ID_KhachHang, 3, 10) AS INT)), 0) + 1
    FROM KhachHang;

    -- Tạo mã mới dạng KH00001
    SET @NewID = 'KH' + RIGHT('00000' + CAST(@NextNumber AS VARCHAR(5)), 5);

    INSERT INTO KhachHang
    (
        ID_KhachHang, Full_name_KH, SDT_KH, Email_KH, Ten_NH_KH, SoTKH,
        CCCD_KH, DiaChi, NgaySinh, Gioi_Tinh, LoaiKhachHang, ID_KH_INT
    )
    SELECT
        @NewID,
        Full_name_KH,
        SDT_KH,
        Email_KH,
        Ten_NH_KH,
        SoTKH,
        CCCD_KH,
        DiaChi,
        NgaySinh,
        Gioi_Tinh,
        LoaiKhachHang,
        ID_KH_INT
    FROM inserted;
END;
GO

ALTER TRIGGER trg_AutoIDKhachHang
ON KhachHang
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NextKHNumber INT;   -- cho ID_KhachHang (KH00001...)
    DECLARE @NextINT      INT;   -- cho ID_KH_INT
    DECLARE @NewID        CHAR(10);

    -- Lấy số lớn nhất cho mã KH (KH00001, KH00002,...)
    SELECT @NextKHNumber = ISNULL(MAX(CAST(SUBSTRING(ID_KhachHang, 3, 10) AS INT)), 0)
    FROM KhachHang;

    -- Lấy số lớn nhất cho ID_KH_INT
    SELECT @NextINT = ISNULL(MAX(ID_KH_INT), 0)
    FROM KhachHang;

    ;WITH src AS (
        SELECT 
            ROW_NUMBER() OVER (ORDER BY (SELECT 1)) AS rn,
            Full_name_KH,
            SDT_KH,
            Email_KH,
            Ten_NH_KH,
            SoTKH,
            CCCD_KH,
            DiaChi,
            NgaySinh,
            Gioi_Tinh,
            LoaiKhachHang
        FROM inserted
    )
    INSERT INTO KhachHang
    (
        ID_KhachHang,
        Full_name_KH, SDT_KH, Email_KH, Ten_NH_KH, SoTKH,
        CCCD_KH, DiaChi, NgaySinh, Gioi_Tinh, LoaiKhachHang, ID_KH_INT
    )
    SELECT
        'KH' + RIGHT('00000' + CAST(@NextKHNumber + rn AS VARCHAR(5)), 5) AS ID_KhachHang,
        Full_name_KH,
        SDT_KH,
        Email_KH,
        Ten_NH_KH,
        SoTKH,
        CCCD_KH,
        DiaChi,
        NgaySinh,
        Gioi_Tinh,
        LoaiKhachHang,
        @NextINT + rn AS ID_KH_INT
    FROM src;
END;
GO
-- còn nâng cấp được 
CREATE TRIGGER trg_AutoID_PhieuCoc_INT
ON dbo.LichSuCoc
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Khai báo biến
    DECLARE @NextID INT;

    -- Lấy ID nội bộ tự tăng (tăng từ giá trị 1000)
    SELECT @NextID = ISNULL(MAX(ID_PhieuCoc_INT), 1000) + 1
    FROM dbo.LichSuCoc;

    -- Cập nhật ID_PhieuCoc_INT cho các bản ghi vừa được chèn
    UPDATE dbo.LichSuCoc
    SET ID_PhieuCoc_INT = @NextID
    WHERE ID_PhieuCoc_INT IS NULL;

END;
GO
ALTER TABLE dbo.LichSuCoc
ALTER COLUMN ID_PhieuCoc CHAR(12); 

-- Ham thong tin nhan vien 
CREATE FUNCTION dbo.fn_DoanhThuTong_TheoNhanVien
(
    @ID_TaiKhoan   CHAR(10),   
    @TuNgay DATETIME,       
    @DenNgay DATETIME       
)
RETURNS TABLE
AS
RETURN
(
    WITH 
    -- LẤY MÃ NHÂN VIÊN TỪ MÃ TÀI KHOẢN
    NV AS (
        SELECT MaNV, Full_name
        FROM NhanVien
        WHERE ID_TaiKhoan = @ID_TaiKhoan
    ),

    -- 1) Doanh thu QUẢN LÝ DỰ ÁN
    DoanhThuQL AS (
        SELECT
            da.ID_NhanVien AS MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)

                    WHEN ls.TrangThaiCoc = N'Hủy'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(ls.SoTienThanhToan,0)
                    ELSE 0
                END
            ) AS DoanhThuDuAn
        FROM Du_An da
        LEFT JOIN BatDongSan bds ON da.ID_Du_An = bds.ID_Du_An
        LEFT JOIN LichSuCoc ls   ON ls.ID_BatDongSan = bds.ID_BatDongSan
        WHERE da.ID_NhanVien IN (SELECT MaNV FROM NV)
        GROUP BY da.ID_NhanVien
    ),

    -- 2) Doanh thu BÁN HÀNG
    DoanhThuBan AS (
        SELECT
            ls.MaNV,
            SUM(
                CASE 
                    WHEN ls.TrangThaiCoc = N'Hoàn tất'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(bds.Gia,0) * ISNULL(bds.HoaHong,0)

                    WHEN ls.TrangThaiCoc = N'Hủy'
                         AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
                        THEN ISNULL(ls.SoTienThanhToan,0)

                    ELSE 0
                END
            ) AS DoanhThuBanHang
        FROM LichSuCoc ls
        JOIN BatDongSan bds 
            ON bds.ID_BatDongSan = ls.ID_BatDongSan
        WHERE ls.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
          AND ls.MaNV IN (SELECT MaNV FROM NV)
        GROUP BY ls.MaNV
    )

    -- 3) TRẢ VỀ TỔNG HỢP
    SELECT
        nv.MaNV,
        nv.Full_name,
        ISNULL(dtql.DoanhThuDuAn, 0)      AS DoanhThuDuAn,
        ISNULL(dtb.DoanhThuBanHang, 0)    AS DoanhThuBanHang,
        ISNULL(dtql.DoanhThuDuAn, 0)
        + ISNULL(dtb.DoanhThuBanHang, 0)  AS DoanhThuTong
    FROM NV nv
    LEFT JOIN DoanhThuQL dtql ON nv.MaNV = dtql.MaNV
    LEFT JOIN DoanhThuBan dtb ON nv.MaNV = dtb.MaNV
);
GO
SELECT *
FROM dbo.fn_DoanhThuTong_TheoNhanVien('TK000004', '2024-07-01', GETDATE());

CREATE VIEW dbo.v_ThongTinBatDongSan as 
SELECT
 -- Khóa chính BĐS (giữ lại để dùng cho WinForm / WHERE / JOIN)
    bds.ID_BatDongSan,

    -- Loại hình BĐS
    lh.TenLoai AS TenLoai_BDS,

    -- Thông tin dự án
    da.Ten_Du_An,
    da.So_Luong_CH,
    da.TTPhap_Ly_TQ,

    -- Chủ đầu tư
    cdt.Full_name_CDT,
    cdt.Phone_CDT,
    cdt.Email_CDT,
    cdt.GioiTinh,
    cdt.Dia_Chi       AS DiaChi_CDT,

    -- Khu vực
    kv.TenQuan,
    kv.TenPhuong,
    kv.Dia_Chi_Chi_Tiet,

    -- Thông tin chi tiết BĐS (lấy hết trừ các ID)
    bds.GhiChu,
    bds.Dien,
    bds.Nuoc,
    bds.PhiDichVu,
    bds.PhiXe,
    bds.Gia,
    bds.Hoahong,
    bds.ThoiGianTrong,
    bds.Capnhattinhtrang,

    -- Ảnh (chỉ TenFile, ThuTu, HinhAnh)
    ha.TenFile,
    ha.ThuTu,
    ha.HinhAnh
FROM BatDongSan bds
    LEFT JOIN Loai_hinh_BDS lh 
        ON bds.ID_Loai_Bat_Dong_San = lh.ID_Loai_Bat_Dong_San
    LEFT JOIN Du_An da
        ON bds.ID_Du_An = da.ID_Du_An
    LEFT JOIN Chu_Dau_Tu cdt
        ON da.ID_Chu_Dau_Tu = cdt.ID_Chu_Dau_Tu
    LEFT JOIN Khu_Vuc kv
        ON da.ID_Khu_Vuc = kv.ID_Khu_Vuc
    LEFT JOIN HinhAnh_BDS ha
        ON ha.ID_BatDongSan = bds.ID_BatDongSan;

delete HinhAnh_BDS


CREATE TRIGGER trg_LichSuCoc_Auto
ON LichSuCoc
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Lấy max ID_PhieuCoc_INT hiện có
    DECLARE @MaxID INT;
    SELECT @MaxID = ISNULL(MAX(ID_PhieuCoc_INT), 0)
    FROM LichSuCoc;

    ;WITH CTE_Inserted AS (
        SELECT  i.*,
                ROW_NUMBER() OVER (ORDER BY (SELECT 1)) AS rn
        FROM inserted i
    )
    INSERT INTO LichSuCoc (
          ID_PhieuCoc
        , ID_BatDongSan
        , ID_KhachHang
        , MaNV
        , ID_PTTT
        , NgayLapPhieu
        , NgayCoc
        , SoTienCoc
        , TongGiaTri
        , HanThanhToan
        , TrangThaiCoc
        , GhiChu
        , SoTienThanhToan
        , ID_PhieuCoc_INT
    )
    SELECT 
        -- LUÔN tự sinh mã phiếu, không dùng giá trị user truyền
          'PC' + RIGHT('00000000' + CAST(@MaxID + i.rn AS VARCHAR(8)), 8) AS ID_PhieuCoc

        , i.ID_BatDongSan
        , i.ID_KhachHang
        , i.MaNV

        -- ID_PTTT: nếu NULL thì set mặc định
        -- Nhớ sửa 'PTTT000001' thành mã PTTT mặc định thật trong DB của bạn
        , COALESCE(i.ID_PTTT, 'PTTT000001') AS ID_PTTT

        -- Ngày lập phiếu: nếu NULL thì GETDATE()
        , COALESCE(i.NgayLapPhieu, GETDATE()) AS NgayLapPhieu

        , i.NgayCoc
        , i.SoTienCoc
        , i.TongGiaTri
        , i.HanThanhToan

        -- Trạng thái cọc theo SoTienCoc & TongGiaTri
        , CASE 
            WHEN i.TongGiaTri IS NOT NULL 
                 AND i.SoTienCoc = i.TongGiaTri 
                THEN N'Hoàn tất'
            ELSE N'Đang cọc'
          END AS TrangThaiCoc

        , i.GhiChu
        , i.SoTienThanhToan

        -- ID_PhieuCoc_INT luôn tự tăng, bỏ qua giá trị user truyền
        , @MaxID + i.rn AS ID_PhieuCoc_INT
    FROM CTE_Inserted i;
END
GO
select *  from LichSuCoc
INSERT INTO LichSuCoc (ID_PhieuCoc,ID_PTTT,
    ID_BatDongSan, ID_KhachHang, NgayCoc,
    SoTienCoc, TongGiaTri
)
VALUES ('cccc','PTTT0001','BDS00001','KH00011',GETDATE(), 10000000, 10000000);

select nv.Full_name , nv.MaNV , lsc.ID_PhieuCoc , lsc.ID_BatDongSan , lsc.GhiChu , lsc.ID_KhachHang, 
kh.Full_name_KH , kh.Gioi_Tinh , kh.SDT_KH , lsc.ID_PTTT , pttt.TenPTTT , lsc.NgayLapPhieu ,
lsc.NgayCoc , lsc.SoTienCoc , lsc.TongGiaTri , lsc.HanThanhToan , lsc.TrangThaiCoc
from LichSuCoc lsc 
join NhanVien nv on nv.MaNV = lsc.MaNV 
join KhachHang kh on kh.ID_KhachHang = lsc.ID_KhachHang 
join PhuongThucTT pttt on pttt.ID_PTTT = lsc.ID_PTTT
where nv.MaNV = 