Create database DuLieuBDS_1
Use test
-- Bang 1: Loai hinh bat dong san 
CREATE TABLE Loai_hinh_BDS (
  ID_Loai_Bat_Dong_San CHAR(10) NOT NULL,
  TenLoai              NVARCHAR(100)  NULL,
  GhiChu               NVARCHAR(256) NULL,
  CONSTRAINT PK_Loai_hinh_BDS PRIMARY KEY (ID_Loai_Bat_Dong_San),
  CONSTRAINT UQ_TenLoai UNIQUE (TenLoai)
);
-- Bang 2: Chu Dau Tu 
CREATE TABLE Chu_Dau_Tu 
(
  ID_Chu_Dau_Tu CHAR(10)  NOT NULL, -- Cách 2
  Full_name_CDT NVARCHAR(50)  NULL,
  Phone_CDT NVARCHAR(13) CHECK ( LEN(Phone_CDT) BETWEEN 9 AND 11 AND Phone_CDT NOT LIKE '%[^0-9]%' ), -- không chứa ký tự ngoài số 
  Email_CDT NVARCHAR(50) CHECK ( Email_CDT LIKE '_%@_%._%' ),   -- Có ít nhất 1 ký tự trước @, 1 sau @ và có dấu chấm sau,
  CCCD_CDT NVARCHAR(50)          NULL,
  GioiTinh Nvarchar(50) CHECK (GioiTinh IN (N'Nam', N'Nữ', N'Giới Tính Khác')),
  Dia_Chi Nvarchar(100) Null , 
  GhiChu NVARCHAR(256)  NULL,
  Nganhangck_CDT Nvarchar(100) Null,
  STK_ChuyenKhoan Varchar(50) Null 
  CONSTRAINT PK_Chu_Dau_Tu PRIMARY KEY (ID_Chu_Dau_Tu)
);
-- Bang 3: Khu Vuc 
CREATE TABLE Khu_Vuc (
  ID_Khu_Vuc CHAR(10)     NOT NULL,
  TenQuan NVARCHAR(50)   NULL, -- có thử coi như tĩnh 
  TenPhuong NVARCHAR(50)   NULL, -- có thể coi như xã 
  Dia_Chi_Chi_Tiet Nvarchar(200) Null, -- Dia Chi Đường & Nhà 
  GhiChu NVARCHAR(256)     NULL, 
  CONSTRAINT PK_Khu_Vuc PRIMARY KEY (ID_Khu_Vuc)
);
-- Bang 5: Du An
-- Bang 10: Phong Ban 
CREATE TABLE PhongBan (
    MaPB CHAR(10) NOT NULL,
    TenPhongBan NVARCHAR(100) NOT NULL,
    SoLuongChucVu INT NULL,
    GhiChu NVARCHAR(150) NULL,
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Hoạt động',  -- Hoạt động / Ngưng
    NgayTao DATETIME NOT NULL DEFAULT GETDATE(),           -- Giúp theo dõi
	CONSTRAINT PK_PhongBan PRIMARY KEY (MaPB),
	CONSTRAINT UQ_PhongBan_Ten UNIQUE (TenPhongBan),
	CONSTRAINT CK_PB_SoLuong CHECK (SoLuongChucVu IS NULL OR SoLuongChucVu >= 0),
	CONSTRAINT CK_PB_Ten_NotEmpty CHECK (LEN(LTRIM(RTRIM(TenPhongBan))) > 0),
	CONSTRAINT CK_PB_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Ngưng'))
)
-- Bang 11: Nhan Vien 
CREATE TABLE NhanVien (
    MaNV           CHAR(10)      NOT NULL,
    MaPB           CHAR(10)      NULL,
    ID_TaiKhoan    CHAR(10)      NULL,
    Full_name      NVARCHAR(100) NOT NULL,
    NgaySinh       DATETIME      NULL,
    Ngayvaolam     DATETIME      NULL,
    Ngaynghilam    DATETIME      NULL,
    GioiTinh_NV    NVARCHAR(10)  NULL,
    SDT_NV VARCHAR(15) NULL CONSTRAINT CK_NV_SDT CHECK (LEN(SDT_NV) BETWEEN 9 AND 11 AND SDT_NV NOT LIKE '%[^0-9]%'),
    Email_NV VARCHAR(100) NULL CONSTRAINT CK_NV_Email CHECK (Email_NV LIKE '_%@_%._%'),
    ChucVu        NVARCHAR(50) NULL,
    LuongCung     BIGINT       NULL,
    NganHangck    NVARCHAR(100) NULL,
    STK_chuyenkhoan VARCHAR(50) NULL,
    CCCD_NV       VARCHAR(50) NULL,
    ID_NV_INT     INT NULL,
	CONSTRAINT PK_NhanVien PRIMARY KEY (MaNV),
	CONSTRAINT FK_NV_TaiKhoan 
        FOREIGN KEY (ID_TaiKhoan) 
        REFERENCES QuanLyTaiKhoan(ID_TaiKhoan),
	CONSTRAINT FK_NV_PhongBan 
        FOREIGN KEY (MaPB) 
        REFERENCES dbo.PhongBan(MaPB),
	-- Ngày sinh không vượt quá hiện tại
    CONSTRAINT CK_NV_NgaySinh 
        CHECK (NgaySinh IS NULL OR NgaySinh <= GETDATE()),
	-- Ngày vào làm phải sau ngày sinh và không lớn hơn hiện tại
    CONSTRAINT CK_NV_NgayVaoLam
        CHECK (
            Ngayvaolam IS NULL
            OR (NgaySinh IS NULL OR Ngayvaolam >= NgaySinh)
               AND Ngayvaolam <= GETDATE()
        ),
	-- Ngày nghỉ làm (nếu có) phải ≥ ngày vào làm
    CONSTRAINT CK_NV_NgayNghiLam
        CHECK (
            Ngaynghilam IS NULL
            OR (Ngayvaolam IS NULL OR Ngaynghilam >= Ngayvaolam)
        ),
	-- Giới tính hợp lệ
    CONSTRAINT CK_NV_GioiTinh 
        CHECK (GioiTinh_NV IN (N'Nam', N'Nữ', N'Giới Tính Khác')),
	-- Lương ≥ 0
    CONSTRAINT CK_NV_LuongCung 
        CHECK (LuongCung IS NULL OR LuongCung >= 0),
	CONSTRAINT UQ_NV_IDNVINT UNIQUE (ID_NV_INT),
    CONSTRAINT UQ_NV_SDT     UNIQUE (SDT_NV),
    CONSTRAINT UQ_NV_Email   UNIQUE (Email_NV),
    CONSTRAINT UQ_NV_CCCD    UNIQUE (CCCD_NV)
);
-- Bang 4: du an 
CREATE TABLE Du_An 
(
  ID_Du_An CHAR(10)    NOT NULL,
  ID_Khu_Vuc Char(10) Null,
  ID_Chu_Dau_Tu Char(10) Null,
  ID_Nhanvien char(10) null, 
  Ten_Du_An NVARCHAR(100)  NULL,
  Mo_ta Nvarchar(256) Null, 
  Loai_Du_An Nvarchar(256) Null, 
  Hinh_anh_du_an VARBINARY(MAX) NULL , 
  TG_Khoi_Cong datetime Null , 
  TG_Ket_Thuc datetime Null , 
  Ngay_Cap_Nhat_DA datetime Null, 
  Tong_von_dau_tu DECIMAL(18,2) Null CHECK (Tong_von_dau_tu >= 0), 
  Tong_dien_tich DECIMAL(18,4) null CHECK (Tong_dien_tich > 0),
  So_Luong_CH INTEGER null CHECK (So_Luong_CH >= 0),
  TTPhap_Ly_TQ Nvarchar(256) null ,  
  CONSTRAINT PK_Du_An PRIMARY KEY (ID_Du_An),
  CONSTRAINT FK_Khu_Vuc FOREIGN KEY (ID_Khu_Vuc) REFERENCES dbo.Khu_Vuc(ID_Khu_Vuc),
  CONSTRAINT FK_NhanVien FOREIGN KEY (ID_NhanVien) REFERENCES dbo.NhanVien(MaNV),
  CONSTRAINT FK_Chu_Dau_Tu FOREIGN KEY (ID_Chu_Dau_Tu) REFERENCES dbo.Chu_Dau_Tu(ID_Chu_Dau_Tu),
  CONSTRAINT CK_TG CHECK (TG_Ket_Thuc IS NULL OR TG_Ket_Thuc > TG_Khoi_Cong)
);
-- Bang 5: Bat Dong San 
CREATE TABLE BatDongSan (
  ID_BatDongSan CHAR(10) NOT NULL, -- 1
  ID_Loai_Bat_Dong_San CHAR(10) NULL, -- 2
  ID_Du_An CHAR(10) NULL, -- 3
  GhiChu NVARCHAR(256) NULL, -- 4
  Dien NVARCHAR(100) NULL, -- 5 
  Nuoc NVARCHAR(100) NULL, -- 6
  PhiDichVu NVARCHAR(100) NULL, -- 7
  PhiXe NVARCHAR(100) NULL, -- 8 
  Gia BIGINT NULL CHECK (Gia >= 0 ), -- 9
  Hoahong DECIMAL(10,2) NULL, -- 10
  ThoiGianTrong datetime NULL, -- 11 
  Capnhattinhtrang Varchar (50) NULL, -- 12  
  CONSTRAINT PK_BatDongSan PRIMARY KEY (ID_BatDongSan),
  CONSTRAINT FK_Loai_Bat_Dong_San FOREIGN KEY (ID_Loai_Bat_Dong_San) REFERENCES Loai_hinh_BDS(ID_Loai_Bat_Dong_San),
  CONSTRAINT FK_Du_An FOREIGN KEY (ID_Du_An) REFERENCES Du_An(ID_Du_An),
  CONSTRAINT CK_Capnhattinhtrang CHECK (Capnhattinhtrang IN (N'Yes', N'No'))
);
-- Bang 6 hinhanh
CREATE TABLE HinhAnh_BDS (
    ID_HinhAnh    INT IDENTITY(1,1) PRIMARY KEY,   -- Khóa chính tự tăng
    ID_BatDongSan CHAR(10) NOT NULL,              -- Khóa ngoại về BĐS
    TenFile       NVARCHAR(255) NULL,             -- Tên file (tùy)
    MoTa          NVARCHAR(255) NULL,             -- Mô tả ảnh (tùy)
    ThuTu         INT NULL,                       -- Thứ tự hiển thị (1,2,3,...)
    LaAnhChinh    BIT NOT NULL DEFAULT 0,         -- 1 = ảnh đại diện, 0 = ảnh phụ
    HinhAnh       VARBINARY(MAX) NULL,            -- Dữ liệu nhị phân ảnh (giống cột hiện tại)
    NgayTao       DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT FK_HinhAnh_BDS_BatDongSan 
        FOREIGN KEY (ID_BatDongSan) 
        REFERENCES BatDongSan(ID_BatDongSan)
        ON DELETE CASCADE     -- Xóa BĐS thì xóa luôn tất cả ảnh
);
-- Bảng 7: Phân Quyền 
CREATE TABLE dbo.PhanQuyen (
    ID_PhanQuyen CHAR(10) NOT NULL,        -- PK (ví dụ: PQ001, PQ002)
    TenQuyen     NVARCHAR(255) NULL,   
	CONSTRAINT PK_PhanQuyen PRIMARY KEY (ID_PhanQuyen),
	CONSTRAINT UQ_PhanQuyen_TenQuyen UNIQUE (TenQuyen),
);
-- Bảng 8: Quản lý tài khoản 
CREATE TABLE dbo.QuanLyTaiKhoan (
    TenTK VARCHAR(30) NOT NULL,           -- tên đăng nhập
    MatKhau VARCHAR(200) NOT NULL,         -- mật khẩu
    ID_TaiKhoan CHAR(10) NOT NULL,        -- PK (TK000001)
    ID_PhanQuyen CHAR(10) NOT NULL,       -- FK -> PhanQuyen
    ID_TK_INT INT NULL, 
	CONSTRAINT PK_QuanLyTaiKhoan PRIMARY KEY (ID_TaiKhoan),
	CONSTRAINT UQ_QLTK_TenTK UNIQUE (TenTK),
	CONSTRAINT CK_QLTK_TenTK_Valid  CHECK (TenTK NOT LIKE '%[^a-zA-Z0-9]%' ),
	CONSTRAINT CK_QLTK_Password_Length  CHECK (LEN(MatKhau) >= 6),
	CONSTRAINT FK_QLTK_PhanQuyen FOREIGN KEY (ID_PhanQuyen) REFERENCES dbo.PhanQuyen(ID_PhanQuyen)
);
-- Bang 9: Khách Hàng 
CREATE TABLE KhachHang (
  ID_KhachHang CHAR(10) NOT NULL,
  Full_name_KH NVARCHAR(100) NULL,
  SDT_KH VARCHAR(15) NULL CHECK ( LEN(SDT_KH) BETWEEN 9 AND 11 AND SDT_KH NOT LIKE '%[^0-9]%' ), -- không chứa ký tự ngoài số
  Email_KH VARCHAR(100) CHECK ( Email_KH  LIKE '_%@_%._%' ),   -- Có ít nhất 1 ký tự trước @, 1 sau @ và có dấu chấm sau
  Ten_NH_KH NVARCHAR(50) NULL,
  SoTKH VARCHAR(50) NULL,
  CCCD_KH Varchar(50) Null, 
  DiaChi NVARCHAR(100) NULL,
  NgaySinh DATETIME NULL,
  Gioi_Tinh NVARCHAR(10) Null,
  LoaiKhachHang Nvarchar(50) null CONSTRAINT DF_KH_LoaiKH DEFAULT N'Thường', 
  ID_KH_INT INT NULL,
  CONSTRAINT PK_KhachHang PRIMARY KEY (ID_KhachHang),
  CONSTRAINT CK_LoaiKhachHang CHECK  ( LoaiKhachHang IN (N'Thường', N'Vip') ) ,
  CONSTRAINT UQ_KhachHang_IDKHINT UNIQUE (ID_KH_INT), 
  CONSTRAINT CK_KH_NgaySinh CHECK (NgaySinh IS NULL OR NgaySinh <= GETDATE()),
  CONSTRAINT CK_KH_GioiTinh CHECK (Gioi_Tinh IN (N'Nam', N'Nữ', N'Khác')), 
  CONSTRAINT UQ_KH_SDT UNIQUE (SDT_KH),
  CONSTRAINT UQ_KH_Email UNIQUE (Email_KH),
  CONSTRAINT UQ_KH_CMND UNIQUE (CCCD_KH)
);
-- Bang 12 PTTT 
CREATE TABLE PhuongThucTT (
    ID_PTTT CHAR(10) PRIMARY KEY,
    TenPTTT NVARCHAR(100) NULL,
    GhiChu NVARCHAR(100) NULL,
	CONSTRAINT UQ_TenPTTT UNIQUE (TenPTTT), 
);
-- Bang 13 LS Coc 
CREATE TABLE LichSuCoc (
    ID_PhieuCoc CHAR(10) NOT NULL, -- tự động 
	ID_BatDongSan CHAR(10) NOT NULL, -- tự nhập 
	ID_KhachHang CHAR(10) NOT NULL, -- tự nhập 
	MaNV CHAR(10) NULL, -- tự nhập 
	ID_PTTT CHAR(10) NOT NULL, -- tự động 
	NgayLapPhieu  DATETIME  NOT NULL -- tự động 
      CONSTRAINT DF_LSC_NgayLapPhieu DEFAULT GETDATE(),
	NgayCoc DATETIME  NULL, -- nhập 
	SoTienCoc BIGINT   NOT NULL -- nhập 
	  CONSTRAINT CK_LSC_SoTienCoc CHECK (SoTienCoc > 0),
	TongGiaTri BIGINT  NULL, -- nhập 
	HanThanhToan DATETIME  NULL, -- nhập 
	TrangThaiCoc NVARCHAR(50)  NOT NULL  -- tự động 
      CONSTRAINT DF_LSC_TrangThaiCoc DEFAULT N'Đang cọc',
	GhiChu  NVARCHAR(255) NULL, -- tự nhập ( thông tin địa chỉ ) 
	SoTienThanhToan BIGINT NULL, -- -- tự nhập 
	ID_PhieuCoc_INT  INT  NULL, -- tự động 
	CONSTRAINT PK_LichSuCoc PRIMARY KEY (ID_PhieuCoc),
	CONSTRAINT FK_LSC_BDS FOREIGN KEY (ID_BatDongSan) REFERENCES BatDongSan(ID_BatDongSan),
	CONSTRAINT FK_LSC_KH FOREIGN KEY (ID_KhachHang) REFERENCES KhachHang(ID_KhachHang),
	CONSTRAINT FK_LSC_NV FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV),
	CONSTRAINT FK_LSC_PTTT FOREIGN KEY (ID_PTTT) REFERENCES PhuongThucTT(ID_PTTT),
	CONSTRAINT UQ_LSC_IDINT UNIQUE (ID_PhieuCoc_INT),
	CONSTRAINT CK_LSC_TrangThaiCoc CHECK (TrangThaiCoc IN (N'Đang cọc', N'Hoàn tất', N'Hủy')),
	CONSTRAINT CK_LSC_Ngay CHECK (HanThanhToan IS NULL OR HanThanhToan >= NgayCoc),
	CONSTRAINT CK_LSC_TongGiaTri CHECK (TongGiaTri IS NULL OR TongGiaTri >= SoTienCoc), 
	ADD CONSTRAINT CK_LSC_SoTienThanhToan CHECK (SoTienThanhToan >= 0)
);
-- Bang 14 Loại Tin Tuc 
CREATE TABLE dbo.LoaiTinTuc (
    ID_LoaiTin   CHAR(10)      NOT NULL,           -- LT0001, LT0002...
    TenLoaiTin   NVARCHAR(100) NOT NULL,           -- Tin chung, Tin riêng, Tin khuyến mãi...
    MoTa         NVARCHAR(255) NULL,
    TrangThai    BIT           NOT NULL CONSTRAINT DF_LTT_TrangThai DEFAULT 1,  -- 1 = đang dùng, 0 = ẩn
    CONSTRAINT PK_LoaiTinTuc PRIMARY KEY (ID_LoaiTin),
    CONSTRAINT UQ_LTT_TenLoaiTin UNIQUE (TenLoaiTin)
);
-- Bang 15 Tin Tức 
CREATE TABLE dbo.TinTuc (
    ID_TinTuc CHAR(10) NOT NULL,                    -- TT0001...    
    ID_LoaiTin CHAR(10) NOT NULL,                    -- FK -> LoaiTinTuc
	TieuDe NVARCHAR(200)  NOT NULL,
    NoiDung NVARCHAR(MAX)  NOT NULL,                   
    HinhAnh VARBINARY(MAX) NULL,                        
    NgayDang DATETIME NOT NULL 
      CONSTRAINT DF_TT_NgayDang DEFAULT GETDATE(),
    GhiChu NVARCHAR(256) NULL,
	CONSTRAINT PK_TinTuc PRIMARY KEY (ID_TinTuc),
    CONSTRAINT FK_TinTuc_LoaiTin FOREIGN KEY (ID_LoaiTin) REFERENCES dbo.LoaiTinTuc(ID_LoaiTin),
    CONSTRAINT CK_TT_NgayDang CHECK (NgayDang <= GETDATE()),
);
select * from dbo.TinTuc


 SELECT TongLuong
 FROM dbo.fn_BangLuong_TheoThoiGian('2025-12-1', '2025-12-15')
 WHERE MaNV = 'NV00001'
 SELECT DoanhThuTong
 FROM dbo.fn_DoanhThuTong_TheoNhanVien('TK000004', '2025-12-1', '2025-12-15');

 CREATE FUNCTION fn_BaoCaoLuongNV_TheoThoiGian
(
    @TuNgay  DATE,
    @DenNgay DATE
)
RETURNS TABLE
AS
RETURN
(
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
        WHERE ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
          AND ls.TrangThaiCoc IN (N'Hoàn tất', N'Hủy')
        GROUP BY da.ID_NhanVien
    ),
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
          AND ls.HanThanhToan BETWEEN @TuNgay AND @DenNgay
        GROUP BY ls.MaNV
    )
    SELECT
        @TuNgay  AS TuNgay,      -- ✅ biến thành cột
        @DenNgay AS DenNgay,     -- ✅ biến thành cột
        nv.MaNV,
        nv.Full_name,
        ISNULL(nv.LuongCung,0) AS LuongCung,
        ISNULL(dtql.DoanhThuDuAn,0) * 0.05 AS LuongHoaHong_QuanLy,
        ISNULL(dtb.DoanhThuBanHang,0) * 0.6 AS LuongDoanhThu_BanHang,
        ISNULL(nv.LuongCung,0)
          + ISNULL(dtql.DoanhThuDuAn,0) * 0.05
          + ISNULL(dtb.DoanhThuBanHang,0) * 0.6 AS TongLuong,
        ISNULL(dtql.DoanhThuDuAn,0)   AS DoanhThu_QuanLyDuAn,
        ISNULL(dtb.DoanhThuBanHang,0) AS DoanhThu_BanHang
    FROM NhanVien nv
    LEFT JOIN DoanhThuQL dtql ON nv.MaNV = dtql.MaNV
    LEFT JOIN DoanhThuBan dtb ON nv.MaNV = dtb.MaNV
);
GO