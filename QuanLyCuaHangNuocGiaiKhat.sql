-- Bước 1: Tạo database mới
CREATE DATABASE QuanLyCuaHangNuocGiaiKhat;
GO

-- Bước 2: Sử dụng database vừa tạo
USE QuanLyCuaHangNuocGiaiKhat;
GO

-- Bước 3: Tạo các bảng chính
-- Bảng NhanVien: Lưu thông tin nhân viên
CREATE TABLE NhanVien (
    MaNV INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    GioiTinh NVARCHAR(10),
    DienThoai VARCHAR(15),
    DiaChi NVARCHAR(255),
    ChucVu NVARCHAR(50) NOT NULL,
    NgayVaoLam DATE DEFAULT GETDATE()


);

-- Bảng KhachHang: Lưu thông tin khách hàng
CREATE TABLE KhachHang (
    MaKH INT IDENTITY(1,1) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    DienThoai VARCHAR(15),
    DiaChi NVARCHAR(255),
    Email VARCHAR(100),
    DiemTichLuy INT DEFAULT 0
);

-- Bảng DoUong: Lưu thông tin các loại đồ uống
CREATE TABLE DoUong (
    MaDU INT IDENTITY(1,1) PRIMARY KEY, 
    TenDU NVARCHAR(100) NOT NULL,
    GiaBan DECIMAL(10, 2) NOT NULL,
    MoTa NVARCHAR(500),
    TrangThai NVARCHAR(50) DEFAULT N'Còn hàng' -- Ví dụ: Còn hàng, Hết hàng
);

-- Bảng KhuyenMai: Lưu thông tin các chương trình khuyến mãi
CREATE TABLE KhuyenMai (
    MaKM INT IDENTITY(1,1) PRIMARY KEY,
    TenKM NVARCHAR(100) NOT NULL,
    LoaiKM NVARCHAR(50), -- Ví dụ: Giảm giá %, Giảm tiền mặt
    GiaTriKM DECIMAL(10, 2) NOT NULL,
    NgayBatDau DATE NOT NULL,
    NgayKetThuc DATE NOT NULL,
    MoTa NVARCHAR(500)
);

-- Bảng LoaiNguyenLieu: Phân loại nguyên liệu (ví dụ: siro, trái cây, sữa...)
CREATE TABLE LoaiNguyenLieu (
    MaLoaiNL INT IDENTITY(1,1) PRIMARY KEY,
    TenLoaiNL NVARCHAR(100) NOT NULL UNIQUE,
    MoTa NVARCHAR(255)
);
    
-- Bảng NguyenLieu: Thông tin chi tiết các loại nguyên liệu
CREATE TABLE NguyenLieu (
    MaNL INT IDENTITY(1,1) PRIMARY KEY,
    TenNL NVARCHAR(100) NOT NULL UNIQUE,
    MaLoaiNL INT NOT NULL,
    DonViTinh NVARCHAR(50) NOT NULL, -- Ví dụ: gram, ml, lít, cái
    GiaNhap DECIMAL(10, 2) NOT NULL CHECK (GiaNhap > 0),
    TonKho DECIMAL(10, 2) DEFAULT 0, -- Số lượng tồn kho hiện tại
    HanSuDung DATE,
    FOREIGN KEY (MaLoaiNL) REFERENCES LoaiNguyenLieu(MaLoaiNL)
);

-- Bảng NhaCungCap: Thông tin các nhà cung cấp nguyên liệu
CREATE TABLE NhaCungCap (
    MaNCC INT IDENTITY(1,1) PRIMARY KEY,
    TenNCC NVARCHAR(100) NOT NULL UNIQUE,
    DienThoai VARCHAR(15),
    DiaChi NVARCHAR(255),
    Email VARCHAR(100)
);

-- Bảng CaLamViec: Quản lý ca làm việc của nhân viên
CREATE TABLE CaLamViec (
    MaCa INT IDENTITY(1,1) PRIMARY KEY,
    TenCa NVARCHAR(50) NOT NULL UNIQUE, -- Ví dụ: Ca sáng, Ca chiều, Ca tối
    GioBatDau TIME NOT NULL,
    GioKetThuc TIME NOT NULL
);

-- Bước 4: Tạo các bảng liên quan đến khóa ngoại
-- Bảng HoaDon: Lưu thông tin hóa đơn bán hàng
CREATE TABLE HoaDon (
    MaHD INT IDENTITY(1,1) PRIMARY KEY,
    MaKH INT,
    MaNV INT NOT NULL,
    NgayLapHD DATETIME DEFAULT GETDATE(),
    TongTien DECIMAL(12, 2) NOT NULL,
    MaKM INT, -- Khóa ngoại tới bảng KhuyenMai, có thể NULL nếu không áp dụng KM
    GhiChu NVARCHAR(500),
    FOREIGN KEY (MaKH) REFERENCES KhachHang(MaKH),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV),
    FOREIGN KEY (MaKM) REFERENCES KhuyenMai(MaKM)
);

-- Bảng ChiTietHoaDon: Lưu chi tiết từng mặt hàng trong hóa đơn
CREATE TABLE ChiTietHoaDon (
    MaCTHD INT IDENTITY(1,1) PRIMARY KEY,
    MaHD INT NOT NULL,
    MaDU INT NOT NULL,
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia DECIMAL(10, 2) NOT NULL,
    ThanhTien AS (SoLuong * DonGia), -- Cột tính toán tự động
    FOREIGN KEY (MaHD) REFERENCES HoaDon(MaHD),
    FOREIGN KEY (MaDU) REFERENCES DoUong(MaDU)
);

-- Bảng DonDatHangNhap: Đơn đặt hàng nhập nguyên liệu từ nhà cung cấp
CREATE TABLE DonDatHangNhap (
    MaDDH INT IDENTITY(1,1) PRIMARY KEY,
    MaNCC INT NOT NULL,
    MaNV INT NOT NULL, -- Nhân viên lập đơn đặt hàng
    NgayDatHang DATETIME DEFAULT GETDATE(),
    NgayGiaoHangDuKien DATE,
    TongTienDonHang DECIMAL(12, 2) DEFAULT 0,
    TrangThaiDonHang NVARCHAR(50) DEFAULT N'Chờ duyệt', -- Ví dụ: Chờ duyệt, Đã duyệt, Đã nhập, Đã hủy
    GhiChu NVARCHAR(500),
    FOREIGN KEY (MaNCC) REFERENCES NhaCungCap(MaNCC),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);

-- Bảng ChiTietDonDatHangNhap: Chi tiết các nguyên liệu trong mỗi đơn đặt hàng nhập
CREATE TABLE ChiTietDonDatHangNhap (
    MaCTDDH INT IDENTITY(1,1) PRIMARY KEY,
    MaDDH INT NOT NULL,
    MaNL INT NOT NULL,
    SoLuongDat DECIMAL(10, 2) NOT NULL CHECK (SoLuongDat > 0),
    DonGiaNhap DECIMAL(10, 2) NOT NULL CHECK (DonGiaNhap > 0),
    ThanhTien AS (SoLuongDat * DonGiaNhap),
    FOREIGN KEY (MaDDH) REFERENCES DonDatHangNhap(MaDDH),
    FOREIGN KEY (MaNL) REFERENCES NguyenLieu(MaNL)
);

-- Bảng PhieuNhapKho: Phiếu nhập kho khi nguyên liệu về
CREATE TABLE PhieuNhapKho (
    MaPNK INT IDENTITY(1,1) PRIMARY KEY,
    MaDDH INT, -- Có thể liên kết với đơn đặt hàng, hoặc nhập lẻ không qua đơn đặt hàng
    MaNV INT NOT NULL, -- Nhân viên thực hiện nhập kho
    NgayNhap DATETIME DEFAULT GETDATE(),
    GhiChu NVARCHAR(500),
    FOREIGN KEY (MaDDH) REFERENCES DonDatHangNhap(MaDDH),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV)
);

-- Bảng ChiTietPhieuNhapKho: Chi tiết nguyên liệu trong phiếu nhập kho
CREATE TABLE ChiTietPhieuNhapKho (
    MaCTPNK INT IDENTITY(1,1) PRIMARY KEY,
    MaPNK INT NOT NULL,
    MaNL INT NOT NULL,
    SoLuongNhap DECIMAL(10, 2) NOT NULL CHECK (SoLuongNhap > 0),
    FOREIGN KEY (MaPNK) REFERENCES PhieuNhapKho(MaPNK),
    FOREIGN KEY (MaNL) REFERENCES NguyenLieu(MaNL)
);

-- Bảng CongThucPhaChe: Công thức pha chế từng loại đồ uống (để quản lý nguyên liệu tiêu hao)
CREATE TABLE CongThucPhaChe (
    MaCTPC INT IDENTITY(1,1) PRIMARY KEY,
    MaDU INT NOT NULL,
    MaNL INT NOT NULL,
    SoLuongCanDung DECIMAL(10, 2) NOT NULL CHECK (SoLuongCanDung > 0), -- Lượng nguyên liệu cần cho 1 đơn vị đồ uống
    GhiChu NVARCHAR(255),
    FOREIGN KEY (MaDU) REFERENCES DoUong(MaDU),
    FOREIGN KEY (MaNL) REFERENCES NguyenLieu(MaNL),
    CONSTRAINT UQ_CongThucPhaChe UNIQUE (MaDU, MaNL) -- Đảm bảo mỗi đồ uống chỉ có 1 công thức cho 1 loại nguyên liệu
);

-- Bảng PhanCongCaLam: Phân công ca làm việc cho nhân viên
CREATE TABLE PhanCongCaLam (
    MaPhanCong INT IDENTITY(1,1) PRIMARY KEY,
    MaNV INT NOT NULL,
    MaCa INT NOT NULL,
    NgayLamViec DATE NOT NULL,
    GhiChu NVARCHAR(255),
    FOREIGN KEY (MaNV) REFERENCES NhanVien(MaNV),
    FOREIGN KEY (MaCa) REFERENCES CaLamViec(MaCa),
    CONSTRAINT UQ_PhanCongCaLam UNIQUE (MaNV, NgayLamViec) -- Mỗi nhân viên chỉ có 1 ca làm việc trong 1 ngày
);

-- Bước 5: Thêm các ràng buộc và chỉ mục (tùy chọn nhưng nên có để tăng hiệu suất)
ALTER TABLE NhanVien ADD CONSTRAINT UQ_NhanVien_DienThoai UNIQUE (DienThoai);
ALTER TABLE KhachHang ADD CONSTRAINT UQ_KhachHang_DienThoai UNIQUE (DienThoai);
ALTER TABLE DoUong ADD CONSTRAINT CK_DoUong_GiaBan CHECK (GiaBan > 0);
ALTER TABLE NguyenLieu ADD CONSTRAINT CK_NguyenLieu_TonKho CHECK (TonKho >= 0);

CREATE INDEX IX_HoaDon_NgayLapHD ON HoaDon (NgayLapHD);
CREATE INDEX IX_ChiTietHoaDon_MaHD ON ChiTietHoaDon (MaHD);
CREATE INDEX IX_ChiTietHoaDon_MaDU ON ChiTietHoaDon (MaDU);
CREATE INDEX IX_NguyenLieu_MaLoaiNL ON NguyenLieu (MaLoaiNL);
CREATE INDEX IX_DonDatHangNhap_MaNCC ON DonDatHangNhap (MaNCC);
CREATE INDEX IX_ChiTietDonDatHangNhap_MaDDH ON ChiTietDonDatHangNhap (MaDDH);
CREATE INDEX IX_PhieuNhapKho_MaDDH ON PhieuNhapKho (MaDDH);
CREATE INDEX IX_CongThucPhaChe_MaDU ON CongThucPhaChe (MaDU);
CREATE INDEX IX_PhanCongCaLam_NgayLamViec ON PhanCongCaLam (NgayLamViec);


--- Bước 6: Thêm dữ liệu mẫu vào các bảng (20 bộ dữ liệu cho mỗi bảng)
-- Thêm dữ liệu vào bảng NhanVien
INSERT INTO NhanVien (HoTen, NgaySinh, GioiTinh, DienThoai, DiaChi, ChucVu, NgayVaoLam) VALUES
(N'Nguyễn Thị Thu Hà', '1990-05-15', N'Nữ', '0912345678', N'123 Đường Láng, Đống Đa, Hà Nội', N'Quản lý', '2018-01-01'),
(N'Trần Văn Long', '1992-11-20', N'Nam', '0987654321', N'456 Phố Huế, Hai Bà Trưng, Hà Nội', N'Pha chế', '2019-03-10'),
(N'Lê Thanh Bình', '1995-03-01', N'Nam', '0901122334', N'789 Cầu Giấy, Cầu Giấy, Hà Nội', N'Pha chế', '2020-06-15'),
(N'Phạm Thị Mai', '1998-07-25', N'Nữ', '0977889900', N'101 Minh Khai, Hoàng Mai, Hà Nội', N'Thu ngân', '2021-01-20'),
(N'Đỗ Quang Vinh', '1993-09-10', N'Nam', '0966554433', N'202 Nguyễn Trãi, Thanh Xuân, Hà Nội', N'Phục vụ', '2021-05-01'),
(N'Hoàng Thị Lan', '1991-01-30', N'Nữ', '0944332211', N'303 Trần Duy Hưng, Cầu Giấy, Hà Nội', N'Pha chế', '2020-09-01'),
(N'Vũ Minh Đức', '1994-04-05', N'Nam', '0933221100', N'404 Kim Mã, Ba Đình, Hà Nội', N'Thu ngân', '2022-02-14'),
(N'Ngô Thị Thúy', '1996-08-12', N'Nữ', '0922110099', N'505 Tây Sơn, Đống Đa, Hà Nội', N'Phục vụ', '2022-07-01'),
(N'Bùi Anh Tuấn', '1997-12-03', N'Nam', '0911009988', N'606 Giải Phóng, Hai Bà Trưng, Hà Nội', N'Pha chế', '2023-01-01'),
(N'Đặng Thu Trang', '1999-02-18', N'Nữ', '0900998877', N'707 Lạc Long Quân, Tây Hồ, Hà Nội', N'Phục vụ', '2023-03-10'),
(N'Phan Thanh Duy', '1990-06-20', N'Nam', '0898765432', N'808 Bà Triệu, Hoàn Kiếm, Hà Nội', N'Pha chế', '2019-10-05'),
(N'Trịnh Kiều Anh', '1995-09-07', N'Nữ', '0887654321', N'909 Hai Bà Trưng, Hoàn Kiếm, Hà Nội', N'Thu ngân', '2021-04-12'),
(N'Đinh Công Mạnh', '1993-03-17', 'Nam', '0876543210', N'111 Khâm Thiên, Đống Đa, Hà Nội', N'Phục vụ', '2022-08-20'),
(N'Lương Thị Huệ', '1998-05-22', N'Nữ', '0865432109', N'222 Lê Duẩn, Hai Bà Trưng, Hà Nội', N'Pha chế', '2023-05-01'),
(N'Cao Thanh Phong', '1991-10-08', N'Nam', '0854321098', N'333 Ngô Quyền, Hoàn Kiếm, Hà Nội', N'Pha chế', '2020-11-11'),
(N'Đào Thị Hạnh', '1994-01-14', N'Nữ', '0843210987', N'444 Quán Thánh, Ba Đình, Hà Nội', N'Thu ngân', '2021-06-25'),
(N'Nguyễn Duy Khánh', '1996-04-29', N'Nam', '0832109876', N'555 Hàng Bài, Hoàn Kiếm, Hà Nội', N'Phục vụ', '2022-09-10'),
(N'Vũ Thị Hồng', '1997-07-03', N'Nữ', '0821098765', N'666 Tràng Thi, Hoàn Kiếm, Hà Nội', N'Pha chế', '2023-02-28'),
(N'Lê Minh Quân', '1999-09-19', N'Nam', '0810987654', N'777 Trần Phú, Hà Đông, Hà Nội', N'Phục vụ', '2023-06-01'),
(N'Trần Thị Thảo', '1992-11-28', N'Nữ', '0809876543', N'888 Quang Trung, Hà Đông, Hà Nội', N'Pha chế', '2020-02-20');

-- Thêm dữ liệu vào bảng KhachHang
INSERT INTO KhachHang (HoTen, DienThoai, DiaChi, Email, DiemTichLuy) VALUES
(N'Nguyễn Văn A', '0912111222', N'Hà Nội', 'nva@example.com', 150),
(N'Trần Thị B', '0987222333', N'TP.HCM', 'ttb@example.com', 200),
(N'Lê Minh C', '0901333444', N'Đà Nẵng', 'lmc@example.com', 50),
(N'Phạm Thu D', '0977444555', N'Hải Phòng', 'ptd@example.com', 300),
(N'Hoàng Văn E', '0966555666', N'Cần Thơ', 'hve@example.com', 100),
(N'Nguyễn Thị F', '0944666777', N'Nghệ An', 'ntf@example.com', 250),
(N'Vũ Quang G', '0933777888', N'Thanh Hóa', 'vqg@example.com', 80),
(N'Đào Anh H', '0922888999', N'Quảng Ninh', 'dah@example.com', 120),
(N'Bùi Thị I', '0911999000', N'Bình Dương', 'bti@example.com', 180),
(N'Đinh Văn K', '0900000111', N'Đồng Nai', 'dvk@example.com', 70),
(N'Trần Minh L', '0898123456', N'Hà Nội', 'tml@example.com', 220),
(N'Phạm Thị M', '0887234567', N'TP.HCM', 'ptm@example.com', 90),
(N'Lê Văn N', '0876345678', N'Đà Nẵng', 'lvn@example.com', 160),
(N'Nguyễn Thị O', '0865456789', N'Hải Phòng', 'nto@example.com', 40),
(N'Hoàng Minh P', '0854567890', N'Cần Thơ', 'hmp@example.com', 280),
(N'Vũ Thị Q', '0843678901', N'Nghệ An', 'vtq@example.com', 110),
(N'Đào Văn R', '0832789012', N'Thanh Hóa', 'dvr@example.com', 60),
(N'Bùi Thị S', '0821890123', N'Quảng Ninh', 'bts@example.com', 190),
(N'Đinh Minh T', '0810901234', N'Bình Dương', 'dmt@example.com', 210),
(N'Trần Văn U', '0809012345', N'Đồng Nai', 'tvu@example.com', 130);

-- Thêm dữ liệu vào bảng DoUong
INSERT INTO DoUong (TenDU, GiaBan, MoTa, TrangThai) VALUES
(N'Trà Đào Cam Sả', 45000, N'Hương vị tươi mát của đào, cam và sả', N'Còn hàng'),
(N'Trà Vải Macchiato', 50000, N'Trà vải thơm ngon cùng lớp kem sữa béo ngậy', N'Còn hàng'),
(N'Cà Phê Sữa Đá', 30000, N'Cà phê đậm đà với sữa đặc truyền thống', N'Còn hàng'),
(N'Nước Cam Ép', 40000, N'Nước cam tươi 100%, giàu vitamin C', N'Còn hàng'),
(N'Sinh Tố Bơ', 55000, N'Sinh tố bơ sánh mịn, bổ dưỡng', N'Còn hàng'),
(N'Trà Xoài Nhiệt Đới', 48000, N'Sự kết hợp giữa xoài chín và trà thanh mát', N'Còn hàng'),
(N'Sữa Tươi Trân Châu Đường Đen', 45000, N'Sữa tươi thanh trùng cùng trân châu đường đen dẻo dai', N'Còn hàng'),
(N'Trà Sen Vàng', 42000, N'Trà hoa sen thanh khiết, hương thơm dịu nhẹ', N'Còn hàng'),
(N'Cà Phê Đen Đá', 25000, N'Cà phê rang xay nguyên chất, đậm vị', N'Còn hàng'),
(N'Nước Chanh Leo', 38000, N'Nước chanh leo tươi mát, giải khát', N'Còn hàng'),
(N'Sinh Tố Dâu', 52000, N'Sinh tố dâu tây tươi, chua ngọt hài hòa', N'Còn hàng'),
(N'Trà Sữa Matcha', 47000, N'Trà xanh matcha Nhật Bản kết hợp với sữa', N'Còn hàng'),
(N'Nước Dừa Tươi', 35000, N'Dừa tươi nguyên trái, thanh nhiệt', N'Còn hàng'),
(N'Americano Đá', 35000, N'Cà phê espresso pha loãng với đá', N'Còn hàng'),
(N'Latte Nóng', 45000, N'Cà phê latte béo ngậy, phù hợp ngày lạnh', N'Còn hàng'),
(N'Trà Gừng Mật Ong', 38000, N'Trà gừng ấm nóng, tốt cho sức khỏe', N'Còn hàng'),
(N'Soda Việt Quất', 42000, N'Soda thanh mát với hương việt quất', N'Còn hàng'),
(N'Cookie Đá Xay', 60000, N'Đồ uống đá xay với bánh quy Oreo', N'Hết hàng'),
(N'Nước Ép Dứa', 39000, N'Nước ép dứa tươi, nguyên chất', N'Còn hàng'),
(N'Trà Đào Lạnh', 43000, N'Trà đào giải khát, phù hợp mùa hè', N'Còn hàng');

-- Thêm dữ liệu vào bảng KhuyenMai
INSERT INTO KhuyenMai (TenKM, LoaiKM, GiaTriKM, NgayBatDau, NgayKetThuc, MoTa) VALUES
(N'Giảm 10% Tổng Hóa Đơn', N'Giảm giá %', 10, '2025-06-01', '2025-06-30', N'Giảm 10% cho tổng hóa đơn'),
(N'Mua 2 Tặng 1 Trà Đào', N'Mua X Tặng Y', 0, '2025-06-05', '2025-06-20', N'Mua 2 Trà Đào Cam Sả tặng 1 Trà Đào Lạnh'),
(N'Giảm 20K Cho Đơn Hàng Từ 100K', N'Giảm tiền mặt', 20000, '2025-06-10', '2025-07-10', N'Giảm 20.000 VNĐ khi mua từ 100.000 VNĐ'),
(N'Miễn Phí Vận Chuyển', N'Miễn phí', 0, '2025-06-01', '2025-07-31', N'Áp dụng cho đơn hàng giao hàng tận nơi'),
(N'Tích Điểm X2', N'Tích điểm', 2, '2025-06-15', '2025-06-30', N'Tích điểm gấp đôi cho thành viên'),
(N'Giảm 15% Cho Sinh Viên', N'Giảm giá %', 15, '2025-05-20', '2025-08-30', N'Áp dụng khi xuất trình thẻ sinh viên'),
(N'Giảm 5K Khi Thanh Toán Qua App', N'Giảm tiền mặt', 5000, '2025-06-01', '2025-07-15', N'Giảm 5.000 VNĐ khi thanh toán qua ứng dụng'),
(N'Happy Hour Giảm 20%', N'Giảm giá %', 20, '2025-06-01', '2025-06-30', N'Giảm 20% từ 14h - 17h hàng ngày'),
(N'Combo Đồ Uống + Bánh Ngọt', N'Combo', 0, '2025-06-01', '2025-07-31', N'Giảm giá khi mua kèm bánh ngọt'),
(N'Giảm 30% Cho Đồ Uống Mới', N'Giảm giá %', 30, '2025-06-10', '2025-06-25', N'Áp dụng cho các sản phẩm mới ra mắt'),
(N'Sinh Nhật Khách Hàng Giảm 25%', N'Giảm giá %', 25, '2025-01-01', '2025-12-31', N'Giảm 25% trong tháng sinh nhật khách hàng'),
(N'Ngày Hội Thành Viên', N'Giảm giá %', 18, '2025-07-01', '2025-07-07', N'Giảm 18% cho tất cả thành viên trong tuần lễ vàng'),
(N'Mua 3 Tặng 1 Bất Kỳ', N'Mua X Tặng Y', 0, '2025-06-12', '2025-06-19', N'Mua 3 đồ uống bất kỳ tặng 1 đồ uống có giá trị thấp hơn'),
(N'Ưu Đãi Cuối Tuần', N'Giảm giá %', 12, '2025-06-01', '2025-08-31', N'Giảm 12% vào các ngày thứ 7, Chủ Nhật'),
(N'Quay Số Trúng Thưởng', N'Quà tặng', 0, '2025-06-01', '2025-09-30', N'Tặng lượt quay số khi hóa đơn trên 150K'),
(N'Ưu Đãi Đặc Biệt Tháng 7', N'Giảm tiền mặt', 15000, '2025-07-01', '2025-07-31', N'Giảm 15.000 VNĐ cho mọi đơn hàng'),
(N'Giảm 10K Khi Mua Trà Sữa', N'Giảm tiền mặt', 10000, '2025-06-01', '2025-06-30', N'Áp dụng cho tất cả các loại trà sữa'),
(N'Giảm Giá Nhóm', N'Giảm giá %', 8, '2025-06-01', '2025-12-31', N'Giảm 8% khi mua từ 3 đồ uống trở lên'),
(N'Quà Tặng Sinh Nhật Quán', N'Quà tặng', 0, '2025-08-01', '2025-08-15', N'Tặng quà đặc biệt cho 100 khách hàng đầu tiên'),
(N'Ưu Đãi Khai Trương', N'Giảm giá %', 20, '2024-01-01', '2024-01-31', N'Khuyến mãi đặc biệt mừng khai trương');

-- Thêm dữ liệu vào bảng LoaiNguyenLieu
INSERT INTO LoaiNguyenLieu (TenLoaiNL, MoTa) VALUES
(N'Siro', N'Các loại siro hương vị'),
(N'Trái cây tươi', N'Các loại trái cây dùng để pha chế'),
(N'Sữa và Kem', N'Sữa tươi, sữa đặc, kem béo...'),
(N'Trà', N'Các loại trà khô hoặc trà đã pha'),
(N'Cà phê', N'Hạt cà phê, bột cà phê');

-- Thêm dữ liệu vào bảng NguyenLieu
INSERT INTO NguyenLieu (TenNL, MaLoaiNL, DonViTinh, GiaNhap, TonKho, HanSuDung) VALUES
(N'Siro Đào', 1, N'ml', 500, 10000, '2026-06-30'),
(N'Cam Tươi', 2, N'kg', 25000, 50, '2025-06-20'),
(N'Sả Cây', 2, N'kg', 15000, 10, '2025-06-18'),
(N'Vải Thiều', 2, N'kg', 30000, 30, '2025-06-22'),
(N'Sữa Đặc', 3, N'lon', 20000, 100, '2026-12-31'),
(N'Cà Phê Hạt Robusta', 5, N'kg', 120000, 20, '2026-01-15'),
(N'Đường Kính', 1, N'kg', 18000, 200, '2027-01-01'),
(N'Xoài Cát Hòa Lộc', 2, N'kg', 40000, 25, '2025-06-21'),
(N'Trân Châu Đen', 1, N'kg', 22000, 80, '2025-09-30'),
(N'Sữa Tươi Thanh Trùng', 3, N'lít', 35000, 50, '2025-06-25'),
(N'Trà Đen', 4, N'kg', 80000, 15, '2026-03-31'),
(N'Chanh Leo', 2, N'kg', 28000, 15, '2025-06-19'),
(N'Dâu Tây', 2, N'kg', 60000, 10, '2025-06-17'),
(N'Bột Matcha', 4, N'kg', 150000, 5, '2026-04-30'),
(N'Dừa Tươi', 2, N'quả', 20000, 40, '2025-06-16'),
(N'Gừng Tươi', 2, N'kg', 25000, 8, '2025-06-20'),
(N'Mật Ong', 1, N'lít', 100000, 10, '2027-05-01'),
(N'Syrup Việt Quất', 1, N'ml', 600, 5000, '2026-08-31'),
(N'Dứa Tươi', 2, N'kg', 22000, 12, '2025-06-19'),
(N'Bột Kem Béo', 3, N'kg', 70000, 20, '2026-10-31');

-- Thêm dữ liệu vào bảng NhaCungCap
INSERT INTO NhaCungCap (TenNCC, DienThoai, DiaChi, Email) VALUES
(N'Công ty CP Thực phẩm Xanh', '0241234567', N'123 Nguyễn Trãi, Hà Nội', 'xanhfood@email.com'),
(N'Nhà cung cấp Trái cây Sạch', '0912987654', N'45 Hai Bà Trưng, Hà Nội', 'fruitclean@email.com'),
(N'Sữa ABC', '0287654321', N'789 Cách Mạng Tháng 8, TP.HCM', 'abc_milk@email.com'),
(N'Cà Phê Hoàng Gia', '0901234567', N'101 Điện Biên Phủ, TP.HCM', 'royalcoffee@email.com'),
(N'Nguyên Liệu Pha Chế Toàn Cầu', '0977876543', N'20 Trần Khát Chân, Hà Nội', 'globalmix@email.com'),
(N'Công ty TNHH Đường Sạch', '0966543210', N'30 Láng Hạ, Hà Nội', 'sachduong@email.com'),
(N'Nông Sản Việt An', '0944345678', N'50 Lê Lợi, TP.HCM', 'vietanagri@email.com'),
(N'Thực Phẩm Đông Lạnh Chất Lượng', '0933234567', N'60 Kim Đồng, Hà Nội', 'frozenfood@email.com'),
(N'Thương Mại Dịch Vụ Mật Ong', '0922123456', N'70 Đào Tấn, Hà Nội', 'honeytrade@email.com'),
(N'Công ty CP Trà Việt', '0911012345', N'80 Huỳnh Thúc Kháng, TP.HCM', 'vietatea@email.com'),
(N'Sản Phẩm Nông Nghiệp Xanh', '0898112233', N'90 Giải Phóng, Hà Nội', 'greenagro@email.com'),
(N'Phân phối Thực Phẩm Sài Gòn', '0887223344', N'111 Phan Văn Trị, TP.HCM', 'sgfooddist@email.com'),
(N'Công ty Cung ứng Nguyên liệu Đồ uống', '0876334455', N'121 Thái Hà, Hà Nội', 'drinksupply@email.com'),
(N'Đại lý Trái cây Miền Nam', '0865445566', N'131 Nguyễn Văn Cừ, TP.HCM', 'southfruit@email.com'),
(N'TNHH Hương Liệu Thực Phẩm', '0854556677', N'141 Lê Đức Thọ, Hà Nội', 'foodflavor@email.com'),
(N'Công ty XNK Nông Sản', '0843667788', N'151 Tô Hiệu, Hà Nội', 'agrimportexp@email.com'),
(N'Hợp tác xã Nông sản An Toàn', '0832778899', N'161 Phạm Văn Đồng, Hà Nội', 'safeproduce@email.com'),
(N'Công ty CP Thực Phẩm Hàng Đầu', '0821889900', N'171 Cách Mạng Tháng 8, TP.HCM', 'topfood@email.com'),
(N'Phân Phối Nguyên Liệu Cafe', '0810990011', N'181 Trần Phú, Hà Nội', 'cafesupply@email.com'),
(N'Đại lý Bánh Kẹo Nhập Khẩu', '0809001122', N'191 Chùa Bộc, Hà Nội', 'importedcandy@email.com');

-- Thêm dữ liệu vào bảng CaLamViec
INSERT INTO CaLamViec (TenCa, GioBatDau, GioKetThuc) VALUES
(N'Ca Sáng', '07:00:00', '15:00:00'),
(N'Ca Chiều', '15:00:00', '23:00:00'),
(N'Ca Đêm', '23:00:00', '07:00:00');

-- Thêm dữ liệu vào bảng HoaDon
INSERT INTO HoaDon (MaKH, MaNV, NgayLapHD, TongTien, MaKM, GhiChu) VALUES
(1, 2, '2025-06-10 09:30:00', 90000, 1, N'Khách hàng thân thiết'),
(2, 4, '2025-06-10 10:15:00', 100000, 3, N'Áp dụng mã giảm 20K'),
(NULL, 6, '2025-06-10 11:00:00', 45000, NULL, N'Khách vãng lai'),
(3, 8, '2025-06-11 14:00:00', 150000, 5, N'Tích điểm X2'),
(4, 10, '2025-06-11 16:30:00', 75000, NULL, N'Đơn hàng nhỏ'),
(5, 12, '2025-06-12 08:45:00', 120000, 1, N'Giảm 10%'),
(6, 14, '2025-06-12 09:50:00', 80000, NULL, N'Khách hàng mới'),
(7, 16, '2025-06-12 11:10:00', 110000, 7, N'Thanh toán qua app'),
(8, 18, '2025-06-12 13:20:00', 60000, NULL, N'Mua mang về'),
(9, 20, '2025-06-12 15:40:00', 130000, 9, N'Combo'),
(10, 1, '2025-06-12 17:00:00', 95000, NULL, N'Giao hàng'),
(11, 3, '2025-11-01 10:00:00', 70000, 11, N'Khách sinh nhật'),
(12, 5, '2025-06-12 14:30:00', 50000, NULL, N'Mua 1 ly'),
(13, 7, '2025-06-12 16:10:00', 180000, 13, N'Ưu đãi cuối tuần'),
(14, 9, '2025-06-12 18:00:00', 200000, NULL, N'Đơn hàng lớn'),
(15, 11, '2025-06-12 19:30:00', 65000, 15, N'Tặng lượt quay số'),
(16, 13, '2025-06-12 20:45:00', 90000, 17, N'Giảm 10K trà sữa'),
(17, 15, '2025-06-12 21:55:00', 115000, NULL, N'Giao hàng nhanh'),
(18, 17, '2025-06-12 22:30:00', 78000, 19, N'Ưu đãi khai trương'),
(19, 19, '2025-06-12 23:00:00', 140000, NULL, N'Đặt trước');

-- Thêm dữ liệu vào bảng ChiTietHoaDon
INSERT INTO ChiTietHoaDon (MaHD, MaDU, SoLuong, DonGia) VALUES
(1, 1, 2, 45000),
(1, 3, 1, 30000),
(2, 2, 2, 50000),
(2, 4, 1, 40000),
(3, 8, 1, 42000),
(3, 9, 1, 25000),
(4, 5, 2, 55000),
(4, 6, 1, 48000),
(5, 10, 2, 38000),
(6, 1, 1, 45000),
(6, 11, 1, 52000),
(7, 12, 1, 47000),
(7, 13, 1, 35000),
(8, 14, 2, 35000),
(8, 15, 1, 45000),
(9, 16, 1, 38000),
(10, 17, 2, 42000),
(10, 1, 1, 45000),
(11, 20, 2, 43000),
(11, 9, 1, 25000),
(12, 7, 1, 45000),
(13, 18, 1, 60000),
(14, 1, 3, 45000),
(14, 4, 2, 40000),
(15, 5, 2, 55000),
(15, 6, 2, 48000),
(16, 10, 1, 38000),
(16, 19, 1, 39000),
(17, 12, 2, 47000),
(18, 13, 1, 35000),
(18, 15, 1, 45000),
(19, 1, 2, 45000),
(19, 3, 2, 30000),
(20, 2, 1, 50000),
(20, 4, 1, 40000),
(20, 5, 1, 55000);

-- Thêm dữ liệu vào bảng DonDatHangNhap
INSERT INTO DonDatHangNhap (MaNCC, MaNV, NgayDatHang, NgayGiaoHangDuKien, TongTienDonHang, TrangThaiDonHang, GhiChu) VALUES
(1, 1, '2025-06-01 10:00:00', '2025-06-05', 2000000, N'Đã duyệt', N'Đặt hàng định kỳ siro'),
(2, 3, '2025-06-02 11:30:00', '2025-06-06', 1500000, N'Đã duyệt', N'Đặt trái cây tươi'),
(3, 5, '2025-06-03 14:00:00', '2025-06-07', 1000000, N'Chờ duyệt', N'Đặt sữa và kem'),
(4, 7, '2025-06-04 09:00:00', '2025-06-08', 500000, N'Chờ duyệt', N'Đặt cà phê hạt'),
(5, 9, '2025-06-05 16:00:00', '2025-06-09', 800000, N'Đã nhập', N'Đặt thêm siro và trân châu'),
(6, 11, '2025-06-06 10:30:00', '2025-06-10', 300000, N'Đã duyệt', N'Đặt đường'),
(7, 13, '2025-06-07 12:00:00', '2025-06-11', 1200000, N'Chờ duyệt', N'Đặt xoài và chanh leo'),
(8, 15, '2025-06-08 15:00:00', '2025-06-12', 700000, N'Đã nhập', N'Đặt dâu tây và dứa'),
(9, 17, '2025-06-09 11:00:00', '2025-06-13', 400000, N'Đã duyệt', N'Đặt mật ong'),
(10, 19, '2025-06-10 13:00:00', '2025-06-14', 600000, N'Chờ duyệt', N'Đặt trà đen và matcha'),
(11, 2, '2025-06-11 09:45:00', '2025-06-15', 900000, N'Chờ duyệt', N'Đặt thêm cam và sả'),
(12, 4, '2025-06-12 14:15:00', '2025-06-16', 250000, N'Đã duyệt', N'Đặt dừa tươi'),
(13, 6, '2025-06-01 10:00:00', '2025-06-05', 2000000, N'Đã duyệt', N'Đặt hàng định kỳ siro'),
(14, 8, '2025-06-02 11:30:00', '2025-06-06', 1500000, N'Đã duyệt', N'Đặt trái cây tươi'),
(15, 10, '2025-06-03 14:00:00', '2025-06-07', 1000000, N'Chờ duyệt', N'Đặt sữa và kem'),
(16, 12, '2025-06-04 09:00:00', '2025-06-08', 500000, N'Chờ duyệt', N'Đặt cà phê hạt'),
(17, 14, '2025-06-05 16:00:00', '2025-06-09', 800000, N'Đã nhập', N'Đặt thêm siro và trân châu'),
(18, 16, '2025-06-06 10:30:00', '2025-06-10', 300000, N'Đã duyệt', N'Đặt đường'),
(19, 18, '2025-06-07 12:00:00', '2025-06-11', 1200000, N'Chờ duyệt', N'Đặt xoài và chanh leo'),
(20, 20, '2025-06-08 15:00:00', '2025-06-12', 700000, N'Đã nhập', N'Đặt dâu tây và dứa');

-- Thêm dữ liệu vào bảng ChiTietDonDatHangNhap
INSERT INTO ChiTietDonDatHangNhap (MaDDH, MaNL, SoLuongDat, DonGiaNhap) VALUES
(1, 1, 5000, 500),
(1, 7, 50, 18000),
(2, 2, 20, 25000),
(2, 3, 5, 15000),
(3, 5, 30, 20000),
(3, 10, 20, 35000),
(4, 6, 10, 120000),
(5, 1, 2000, 500),
(5, 9, 30, 22000),
(6, 7, 100, 18000),
(7, 8, 15, 40000),
(7, 12, 10, 28000),
(8, 13, 8, 60000),
(8, 19, 7, 22000),
(9, 17, 5, 100000),
(10, 11, 10, 80000),
(10, 14, 3, 150000),
(11, 2, 10, 25000),
(11, 3, 3, 15000),
(12, 15, 20, 20000),
(13, 1, 5000, 500),
(14, 2, 20, 25000),
(15, 5, 30, 20000),
(16, 6, 10, 120000),
(17, 1, 2000, 500),
(18, 7, 100, 18000),
(19, 8, 15, 40000),
(20, 13, 8, 60000);

-- Thêm dữ liệu vào bảng PhieuNhapKho
INSERT INTO PhieuNhapKho (MaDDH, MaNV, NgayNhap, GhiChu) VALUES
(1, 2, '2025-06-05 10:00:00', N'Đã nhập đủ siro và đường'),
(2, 4, '2025-06-06 11:45:00', N'Đã nhập đủ trái cây'),
(5, 6, '2025-06-09 17:00:00', N'Đã nhập bổ sung siro và trân châu'),
(8, 8, '2025-06-12 15:30:00', N'Đã nhập dâu tây và dứa'),
(1, 10, '2025-06-05 10:05:00', N'Nhập hàng đơn 1'),
(2, 12, '2025-06-06 11:50:00', N'Nhập hàng đơn 2'),
(5, 14, '2025-06-09 17:05:00', N'Nhập hàng đơn 5'),
(8, 16, '2025-06-12 15:35:00', N'Nhập hàng đơn 8'),
(13, 1, '2025-06-05 10:10:00', N'Nhập hàng đơn 13'),
(14, 3, '2025-06-06 11:55:00', N'Nhập hàng đơn 14'),
(17, 5, '2025-06-09 17:10:00', N'Nhập hàng đơn 17'),
(20, 7, '2025-06-12 15:40:00', N'Nhập hàng đơn 20'),
(NULL, 9, '2025-06-10 09:00:00', N'Nhập lẻ cà phê từ nhà cung cấp khác'),
(NULL, 11, '2025-06-11 14:00:00', N'Nhập lẻ gừng'),
(NULL, 13, '2025-06-12 10:00:00', N'Nhập lẻ việt quất'),
(NULL, 15, '2025-06-13 11:00:00', N'Nhập lẻ bột kem béo'),
(NULL, 17, '2025-06-14 12:00:00', N'Nhập lẻ trà đen'),
(NULL, 19, '2025-06-15 13:00:00', N'Nhập lẻ sữa tươi'),
(NULL, 1, '2025-06-16 14:00:00', N'Nhập lẻ siro dâu'),
(NULL, 3, '2025-06-17 15:00:00', N'Nhập lẻ chanh');

-- Thêm dữ liệu vào bảng ChiTietPhieuNhapKho
INSERT INTO ChiTietPhieuNhapKho (MaPNK, MaNL, SoLuongNhap) VALUES
(1, 1, 5000),
(1, 7, 50),
(2, 2, 20),
(2, 3, 5),
(3, 5, 30),
(3, 10, 20),
(4, 6, 10),
(5, 1, 2000),
(5, 9, 30),
(6, 7, 100),
(7, 8, 15),
(7, 12, 10),
(8, 13, 8),
(8, 19, 7),
(9, 17, 5),
(10, 11, 10),
(10, 14, 3),
(11, 2, 10),
(11, 3, 3),
(12, 15, 20),
(13, 6, 5),
(14, 16, 4),
(15, 18, 2000),
(16, 20, 10),
(17, 11, 5),
(18, 10, 15),
(19, 1, 1000),
(20, 12, 5);

-- Thêm dữ liệu vào bảng CongThucPhaChe
INSERT INTO CongThucPhaChe (MaDU, MaNL, SoLuongCanDung, GhiChu) VALUES
(1, 1, 50, N'50ml Siro Đào'),
(1, 2, 0.1, N'0.1kg Cam Tươi'),
(1, 3, 0.05, N'0.05kg Sả Cây'),
(2, 4, 0.15, N'0.15kg Vải Thiều'),
(2, 20, 0.02, N'0.02kg Bột Kem Béo'),
(3, 6, 0.02, N'0.02kg Cà Phê Hạt Robusta'),
(3, 5, 0.03, N'0.03 lon Sữa Đặc'),
(4, 2, 0.2, N'0.2kg Cam Tươi'),
(5, 8, 0.25, N'0.25kg Xoài Cát Hòa Lộc'),
(5, 10, 0.1, N'0.1 lít Sữa Tươi'),
(6, 8, 0.15, N'0.15kg Xoài Cát Hòa Lộc'),
(6, 11, 0.01, N'0.01kg Trà Đen'),
(7, 10, 0.2, N'0.2 lít Sữa Tươi Thanh Trùng'),
(7, 9, 0.05, N'0.05kg Trân Châu Đen'),
(8, 11, 0.015, N'0.015kg Trà Đen'),
(9, 6, 0.025, N'0.025kg Cà Phê Hạt Robusta'),
(10, 12, 0.18, N'0.18kg Chanh Leo'),
(11, 13, 0.2, N'0.2kg Dâu Tây'),
(11, 10, 0.1, N'0.1 lít Sữa Tươi'),
(12, 14, 0.01, N'0.01kg Bột Matcha'),
(12, 10, 0.15, N'0.15 lít Sữa Tươi'),
(13, 15, 1, N'1 quả Dừa Tươi'),
(14, 6, 0.03, N'0.03kg Cà Phê Hạt Robusta'),
(15, 6, 0.03, N'0.03kg Cà Phê Hạt Robusta'),
(15, 10, 0.2, N'0.2 lít Sữa Tươi'),
(16, 16, 0.05, N'0.05kg Gừng Tươi'),
(16, 17, 0.02, N'0.02 lít Mật Ong'),
(17, 18, 40, N'40ml Syrup Việt Quất'),
(18, 20, 0.03, N'0.03kg Bột Kem Béo'),
(19, 19, 0.25, N'0.25kg Dứa Tươi'),
(20, 1, 60, N'60ml Siro Đào');

-- Thêm dữ liệu vào bảng PhanCongCaLam
INSERT INTO PhanCongCaLam (MaNV, MaCa, NgayLamViec, GhiChu) VALUES
(2, 1, '2025-06-12', N'Pha chế ca sáng'),
(4, 2, '2025-06-12', N'Thu ngân ca chiều'),
(6, 1, '2025-06-13', N'Pha chế ca sáng'),
(8, 2, '2025-06-13', N'Thu ngân ca chiều'),
(10, 1, '2025-06-14', N'Phục vụ ca sáng'),
(12, 2, '2025-06-14', N'Pha chế ca chiều'),
(14, 1, '2025-06-15', N'Thu ngân ca sáng'),
(16, 2, '2025-06-15', N'Phục vụ ca chiều'),
(18, 1, '2025-06-16', N'Pha chế ca sáng'),
(20, 2, '2025-06-16', N'Thu ngân ca chiều'),
(1, 1, '2025-06-12', N'Quản lý ca sáng'), 
(3, 2, '2025-06-12', N'Pha chế ca chiều'),
(5, 1, '2025-06-13', N'Phục vụ ca sáng'),
(7, 2, '2025-06-13', N'Pha chế ca chiều'),
(9, 1, '2025-06-14', N'Pha chế ca sáng'),
(11, 2, '2025-06-14', N'Thu ngân ca chiều'),
(13, 1, '2025-06-15', N'Phục vụ ca sáng'),
(15, 2, '2025-06-15', N'Pha chế ca chiều'),
(17, 1, '2025-06-16', N'Thu ngân ca sáng'),
(19, 2, '2025-06-16', N'Phục vụ ca chiều');

-- Bước 7: Câu Truy Vấn SQL Server Phân Tích & Báo Cáo

-- I. Truy vấn thông tin chung và thống kê cơ bản

-- 1. Liệt kê tất cả đồ uống đang "Còn hàng" và sắp xếp theo giá bán giảm dần.
SELECT TenDU, GiaBan, MoTa
FROM DoUong
WHERE TrangThai = N'Còn hàng'
ORDER BY GiaBan DESC;

-- 2. Tìm tất cả nhân viên có chức vụ là 'Pha chế'.
SELECT HoTen, DienThoai, NgayVaoLam
FROM NhanVien
WHERE ChucVu = N'Pha chế';

-- 3. Xem danh sách khách hàng có điểm tích lũy trên 100 điểm.
SELECT HoTen, DienThoai, DiemTichLuy
FROM KhachHang
WHERE DiemTichLuy > 100
ORDER BY DiemTichLuy DESC;

-- 4. Hiển thị các chương trình khuyến mãi đang hoạt động (còn hiệu lực đến hôm nay).
SELECT TenKM, LoaiKM, GiaTriKM, NgayBatDau, NgayKetThuc
FROM KhuyenMai
WHERE NgayBatDau <= GETDATE() AND NgayKetThuc >= GETDATE();

-- 5. Đếm tổng số hóa đơn đã được lập.
SELECT COUNT(MaHD) AS TongSoHoaDon
FROM HoaDon;

-- 6. Tính tổng doanh thu từ tất cả các hóa đơn.
SELECT SUM(TongTien) AS TongDoanhThu
FROM HoaDon;

-- 7. Đếm số lượng đồ uống theo từng trạng thái (Còn hàng/Hết hàng).
SELECT TrangThai, COUNT(MaDU) AS SoLuongDoUong
FROM DoUong
GROUP BY TrangThai;

---

-- II. Truy vấn liên kết bảng (JOIN) để lấy thông tin chi tiết

-- 8. Xem chi tiết các mặt hàng trong một hóa đơn cụ thể (ví dụ: MaHD = 1).
SELECT
    hd.MaHD,
    du.TenDU,
    cthd.SoLuong,
    cthd.DonGia,
    cthd.ThanhTien
FROM ChiTietHoaDon cthd
JOIN HoaDon hd ON cthd.MaHD = hd.MaHD
JOIN DoUong du ON cthd.MaDU = du.MaDU
WHERE hd.MaHD = 1;

-- 9. Lấy thông tin hóa đơn bao gồm tên khách hàng và tên nhân viên lập hóa đơn.
SELECT
    hd.MaHD,
    ISNULL(kh.HoTen, N'Khách vãng lai') AS TenKhachHang, -- Dùng ISNULL để hiển thị 'Khách vãng lai' nếu MaKH là NULL
    nv.HoTen AS TenNhanVien,
    hd.NgayLapHD,
    hd.TongTien
FROM HoaDon hd
LEFT JOIN KhachHang kh ON hd.MaKH = kh.MaKH
JOIN NhanVien nv ON hd.MaNV = nv.MaNV
ORDER BY hd.NgayLapHD DESC;

-- 10. Tìm các đồ uống có công thức pha chế sử dụng "Sữa Tươi Thanh Trùng".
SELECT DISTINCT
    du.TenDU
FROM DoUong du
JOIN CongThucPhaChe ctpc ON du.MaDU = ctpc.MaDU
JOIN NguyenLieu nl ON ctpc.MaNL = nl.MaNL
WHERE nl.TenNL = N'Sữa Tươi Thanh Trùng';

-- 11. Liệt kê các nguyên liệu được cung cấp bởi "Công ty CP Thực phẩm Xanh".
SELECT DISTINCT
    nl.TenNL,
    nl.DonViTinh,
    nl.GiaNhap
FROM NguyenLieu nl
JOIN ChiTietDonDatHangNhap ctddh ON nl.MaNL = ctddh.MaNL
JOIN DonDatHangNhap ddh ON ctddh.MaDDH = ddh.MaDDH
JOIN NhaCungCap ncc ON ddh.MaNCC = ncc.MaNCC
WHERE ncc.TenNCC = N'Công ty CP Thực phẩm Xanh';

-- 12. Xem lịch phân công ca làm việc của từng nhân viên trong tuần hiện tại.
SELECT
    nv.HoTen AS TenNhanVien,
    clv.TenCa,
    pcl.NgayLamViec,
    clv.GioBatDau,
    clv.GioKetThuc
FROM PhanCongCaLam pcl
JOIN NhanVien nv ON pcl.MaNV = nv.MaNV
JOIN CaLamViec clv ON pcl.MaCa = clv.MaCa
WHERE pcl.NgayLamViec BETWEEN DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0) AND DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 6)
ORDER BY pcl.NgayLamViec, clv.GioBatDau;

---

-- III. Phân tích dữ liệu và báo cáo nâng cao

-- 13. Tìm 5 đồ uống bán chạy nhất (dựa trên số lượng bán ra).
SELECT TOP 5
    du.TenDU,
    SUM(cthd.SoLuong) AS TongSoLuongBan
FROM ChiTietHoaDon cthd
JOIN DoUong du ON cthd.MaDU = du.MaDU
GROUP BY du.TenDU
ORDER BY TongSoLuongBan DESC;

-- 14. Tính tổng tiền bán hàng của mỗi nhân viên.
SELECT
    nv.HoTen AS TenNhanVien,
    SUM(hd.TongTien) AS TongTienBanHang
FROM HoaDon hd
JOIN NhanVien nv ON hd.MaNV = nv.MaNV
GROUP BY nv.HoTen
ORDER BY TongTienBanHang DESC;

-- 15. Tìm khách hàng có tổng chi tiêu cao nhất.
SELECT TOP 1
    kh.HoTen,
    kh.DienThoai,
    SUM(hd.TongTien) AS TongChiTieu
FROM HoaDon hd
JOIN KhachHang kh ON hd.MaKH = kh.MaKH
GROUP BY kh.HoTen, kh.DienThoai
ORDER BY TongChiTieu DESC;

-- 16. Liệt kê các nguyên liệu có tồn kho dưới 10 đơn vị (cần nhập thêm).
SELECT TenNL, TonKho, DonViTinh
FROM NguyenLieu
WHERE TonKho < 10;

-- 17. Tính tổng số lượng nguyên liệu đã nhập vào kho theo từng loại nguyên liệu.
SELECT
    nl.TenNL,
    SUM(ctpnk.SoLuongNhap) AS TongSoLuongNhap
FROM ChiTietPhieuNhapKho ctpnk
JOIN NguyenLieu nl ON ctpnk.MaNL = nl.MaNL
GROUP BY nl.TenNL
ORDER BY TongSoLuongNhap DESC;

-- 18. Tìm các đơn đặt hàng nhập đang ở trạng thái 'Chờ duyệt'.
SELECT
    ddh.MaDDH,
    ncc.TenNCC AS NhaCungCap,
    nv.HoTen AS NhanVienDatHang,
    ddh.NgayDatHang,
    ddh.TongTienDonHang
FROM DonDatHangNhap ddh
JOIN NhaCungCap ncc ON ddh.MaNCC = ncc.MaNCC
JOIN NhanVien nv ON ddh.MaNV = nv.MaNV
WHERE ddh.TrangThaiDonHang = N'Chờ duyệt';

-- 19. Tính tổng giá trị của các đơn đặt hàng nhập theo từng nhà cung cấp.
SELECT
    ncc.TenNCC,
    SUM(ddh.TongTienDonHang) AS TongGiaTriDatHang
FROM DonDatHangNhap ddh
JOIN NhaCungCap ncc ON ddh.MaNCC = ncc.MaNCC
GROUP BY ncc.TenNCC
ORDER BY TongGiaTriDatHang DESC;

-- 20. Liệt kê các đồ uống và các nguyên liệu cần thiết cho mỗi loại đồ uống.
SELECT
    du.TenDU,
    nl.TenNL,
    ctpc.SoLuongCanDung,
    nl.DonViTinh
FROM CongThucPhaChe ctpc
JOIN DoUong du ON ctpc.MaDU = du.MaDU
JOIN NguyenLieu nl ON ctpc.MaNL = nl.MaNL
ORDER BY du.TenDU, nl.TenNL;

---

-- IV. Truy vấn nâng cao và phân tích hành vi

-- 21. Tìm các khách hàng chưa từng mua hàng (không có hóa đơn).
SELECT HoTen, DienThoai, Email
FROM KhachHang
WHERE MaKH NOT IN (SELECT DISTINCT MaKH FROM HoaDon WHERE MaKH IS NOT NULL);

-- 22. Tính số lượng hóa đơn mà mỗi nhân viên đã lập.
SELECT
    nv.HoTen AS TenNhanVien,
    COUNT(hd.MaHD) AS SoLuongHoaDonLap
FROM NhanVien nv
LEFT JOIN HoaDon hd ON nv.MaNV = hd.MaNV
GROUP BY nv.HoTen
ORDER BY SoLuongHoaDonLap DESC;

-- 23. Xác định doanh thu trung bình mỗi hóa đơn.
SELECT AVG(TongTien) AS DoanhThuTrungBinhMoiHoaDon
FROM HoaDon;

-- 24. Tìm ngày có doanh thu cao nhất.
SELECT TOP 1
    CAST(NgayLapHD AS DATE) AS Ngay,
    SUM(TongTien) AS DoanhThuNgay
FROM HoaDon
GROUP BY CAST(NgayLapHD AS DATE)
ORDER BY DoanhThuNgay DESC;

-- 25. Liệt kê các đồ uống không còn hàng ('Hết hàng').
SELECT TenDU, MoTa
FROM DoUong
WHERE TrangThai = N'Hết hàng';

-- 26. Tìm các nguyên liệu sắp hết hạn sử dụng (trong vòng 30 ngày tới).
SELECT TenNL, TonKho, HanSuDung
FROM NguyenLieu
WHERE HanSuDung IS NOT NULL AND HanSuDung <= DATEADD(day, 30, GETDATE()) AND HanSuDung >= GETDATE()
ORDER BY HanSuDung;

-- 27. Tính tổng số tiền đã chi cho việc nhập nguyên liệu trong tháng hiện tại.
SELECT SUM(ddh.TongTienDonHang) AS TongChiNhapHangThangNay
FROM DonDatHangNhap ddh
WHERE MONTH(ddh.NgayDatHang) = MONTH(GETDATE())
  AND YEAR(ddh.NgayDatHang) = YEAR(GETDATE())
  AND ddh.TrangThaiDonHang = N'Đã nhập';

-- 28. Xác định ca làm việc phổ biến nhất của nhân viên.
SELECT TOP 1
    clv.TenCa,
    COUNT(pcl.MaPhanCong) AS SoLanPhanCong
FROM PhanCongCaLam pcl
JOIN CaLamViec clv ON pcl.MaCa = clv.MaCa
GROUP BY clv.TenCa
ORDER BY SoLanPhanCong DESC;

-- 29. Tìm các hóa đơn có áp dụng khuyến mãi và tên khuyến mãi đó.
SELECT
    hd.MaHD,
    hd.TongTien,
    km.TenKM,
    km.GiaTriKM,
    km.LoaiKM
FROM HoaDon hd
JOIN KhuyenMai km ON hd.MaKM = km.MaKM
WHERE hd.MaKM IS NOT NULL;

-- 30. Liệt kê các nhân viên có ngày vào làm trước năm 2021 và chức vụ không phải 'Quản lý'.
SELECT HoTen, NgayVaoLam, ChucVu
FROM NhanVien
WHERE YEAR(NgayVaoLam) < 2021 AND ChucVu <> N'Quản lý';
go




--V. VIEW & INDEX

--View hóa đơn + nhân viên + khách hàng
CREATE VIEW vw_HoaDon_ChiTiet AS
SELECT HD.MaHD, NgayLapHD, NV.HoTen AS TenNhanVien, KH.HoTen AS TenKhachHang
FROM HoaDon HD
JOIN NhanVien NV ON HD.MaNV = NV.MaNV
JOIN KhachHang KH ON HD.MaKH = KH.MaKH;
GO
select * from vw_HoaDon_ChiTiet
GO
--View chi tiết hóa đơn đầy đủ
CREATE VIEW vw_ChiTietHoaDon AS
SELECT CTHD.MaHD, DU.TenDU, CTHD.SoLuong, CTHD.DonGia,
       (CTHD.SoLuong * CTHD.DonGia) AS ThanhTien
FROM ChiTietHoaDon CTHD
JOIN DoUong DU ON CTHD.MaDU = DU.MaDU;
GO
select * from vw_ChiTietHoaDon
go
--View doanh thu theo ngày
CREATE VIEW DoanhThuNgay AS
SELECT NgayLapHD, SUM(SoLuong * DonGia) AS TongTien
FROM HoaDon HD
JOIN ChiTietHoaDon CTHD ON HD.MaHD = CTHD.MaHD
GROUP BY NgayLapHD;
GO
select * from DoanhThuNgay 
--View hóa đơn + tổng tiền
CREATE VIEW HoaDon_TongTienn AS
SELECT HD.MaHD, NgayLapHD, NV.HoTen, KH.HoTen AS TenKH,
       SUM(CTHD.SoLuong * CTHD.DonGia) AS TongTien
FROM HoaDon HD
JOIN ChiTietHoaDon CTHD ON HD.MaHD = CTHD.MaHD
JOIN NhanVien NV ON NV.MaNV = HD.MaNV
JOIN KhachHang KH ON KH.MaKH = HD.MaKH
GROUP BY HD.MaHD, NgayLapHD, NV.HoTen, KH.HoTen;
GO
select * from vw_HoaDon_TongTienn
go
--View kiểm tra tồn kho nguyên liệu thấp
CREATE VIEW vw_NguyenLieuSapHet AS
SELECT MaNL, TenNL, DonViTinh, TonKho
FROM NguyenLieu
WHERE TonKho < 10;
GO
select * from vw_NguyenLieuSapHet
GO

--Index cho bảng Hóa đơn
CREATE INDEX IX_HoaDon_NgayLap ON HoaDon(NgayLapHD);
CREATE INDEX IX_HoaDon_MaNV ON HoaDon(MaNV);
GO
select * from  HoaDon
go
--Index cho bảng DoUong
CREATE INDEX IX_DoUong_TenDU ON DoUong(TenDU);
GO
select * from  DoUong
go
--Index cho bảng KhachHang
CREATE INDEX IX_KhachHang_HoTen ON KhachHang(HoTen);
GO
select * from  KhachHang
--Index cho bảng Nguyễn Liệu
CREATE INDEX IX_NguyenLieu_SoLuongTon ON NguyenLieu(Tonkho);
select * from NguyenLieu 
go
--VI. PROCEDURE + CURSOR
--PROC 1
CREATE OR ALTER PROCEDURE sp_TinhTongTienHoaDon
AS
BEGIN
    DECLARE @MaHD INT, @TongTien MONEY;
    DECLARE cur CURSOR FOR
        SELECT MaHD FROM HoaDon;
    OPEN cur;
    FETCH NEXT FROM cur INTO @MaHD;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @TongTien = SUM(SoLuong * DonGia)
        FROM ChiTietHoaDon
        WHERE MaHD = @MaHD;
        UPDATE HoaDon 
        SET TongTien = ISNULL(@TongTien,0)
        WHERE MaHD = @MaHD;
        PRINT 'Hóa đơn ' + CAST(@MaHD AS NVARCHAR(10)) 
              + ' = ' + CAST(ISNULL(@TongTien,0) AS NVARCHAR(20));
        FETCH NEXT FROM cur INTO @MaHD;
    END;
    CLOSE cur;
    DEALLOCATE cur;

    SELECT MaHD, TongTien FROM HoaDon;
END;
GO
EXEC sp_TinhTongTienHoaDon;
GO

---PROC 2
CREATE OR ALTER PROCEDURE sp_TongNguyenLieuTheoNCC
    @MaNCC NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Tong INT;

    -- Tổng TonKho của các nguyên liệu thuộc NCC
    SELECT @Tong = SUM(TonKho)
    FROM NguyenLieu
    WHERE MaNL IN (
        SELECT MaNL 
        FROM NguyenLieu -- giả sử bảng mapping Nguyên liệu - NCC
        WHERE MaNL = @MaNCC
    );

    PRINT 'Tong so luonng nguyen lieu cua NCC ' + @MaNCC + ' la: ' + CAST(@Tong AS NVARCHAR(20));
END;
go
EXEC sp_TongNguyenLieuTheoNCC @MaNCC = '5';
go
--PROC 3
CREATE OR ALTER PROCEDURE DemHoaDonTheoNhanVien
AS
BEGIN
    DECLARE @MaNV INT;
    DECLARE @SoHoaDon INT;

    DECLARE cur CURSOR FOR
        SELECT DISTINCT MaNV FROM HoaDon;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaNV;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @SoHoaDon = COUNT(*)
        FROM HoaDon
        WHERE MaNV = @MaNV;

        PRINT 'Nhân viên ' + CAST(@MaNV AS NVARCHAR(10)) 
            + ' có số hóa đơn: ' + CAST(@SoHoaDon AS NVARCHAR(10));

        FETCH NEXT FROM cur INTO @MaNV;
    END;

    CLOSE cur;
    DEALLOCATE cur;

    -- Hiển thị chi tiết hóa đơn theo nhân viên
    SELECT MaHD, MaKH, MaNV, NgayLapHD, TongTien, MaKM, GhiChu
    FROM HoaDon
    ORDER BY MaNV;
END;
GO

--PROC 4
CREATE OR ALTER PROCEDURE sp_GanCaLamViec
AS
BEGIN
    DECLARE @MaNV INT, @MaCa INT = 1;

    DECLARE cur CURSOR FOR SELECT MaNV FROM NhanVien;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaNV;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE NhanVien SET @MaCa = @MaCa WHERE MaNV = @MaNV;

        PRINT 'Gán nhân viên ' + CAST(@MaNV AS NVARCHAR(10)) 
            + ' vào ca ' + CAST(@MaCa AS NVARCHAR(10));

        SET @MaCa = CASE WHEN @MaCa = 3 THEN 1 ELSE @MaCa + 1 END;

        FETCH NEXT FROM cur INTO @MaNV;
    END;

    CLOSE cur;
    DEALLOCATE cur;

    SELECT MaNV, HoTen, MaNV FROM NhanVien;
END;
GO

--PROC 5
CREATE OR ALTER PROCEDURE sp_XoaHoaDonKhongCoChiTiet
AS
BEGIN
    DECLARE @MaHD INT, @Count INT;

    DECLARE cur CURSOR FOR SELECT MaHD FROM HoaDon;

    OPEN cur;
    FETCH NEXT FROM cur INTO @MaHD;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @Count = COUNT(*) 
        FROM ChiTietHoaDon 
        WHERE MaHD = @MaHD;

        IF @Count = 0
        BEGIN
            PRINT 'Xóa hóa đơn ' + CAST(@MaHD AS NVARCHAR(10)) + ' vì không có chi tiết';
            DELETE FROM HoaDon WHERE MaHD = @MaHD;
        END

        FETCH NEXT FROM cur INTO @MaHD;
    END;

    CLOSE cur;
    DEALLOCATE cur;

    SELECT * FROM HoaDon;   
END;
GO

--PROC 6
CREATE PROCEDURE sp_CanhBaoNguyenLieu
AS
DECLARE cur CURSOR FOR
SELECT TenNL, TonKho FROM NguyenLieu;

DECLARE @TenNV NVARCHAR(50), @Ton INT;

OPEN cur;
FETCH NEXT FROM cur INTO @TenNV, @Ton;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF @Ton < 10
        PRINT @TenNV + ' sap het kho!';

    FETCH NEXT FROM cur INTO @TenNV, @Ton;
END

CLOSE cur;
DEALLOCATE cur;
EXEC sp_CanhBaoNguyenLieu;
go
--TẠO TRIGGER

--Trigger Không cho phép thêm hóa đơn có TongTien <= 0

--Trigger: Tự động tính TongTien trong hóa đơn khi thêm chi tiết
CREATE TRIGGER trg_TinhTongTienHoaDon
ON ChiTietHoaDon
AFTER INSERT
AS
BEGIN
    UPDATE hd
    SET hd.TongTien = hd.TongTien + i.SoLuong * i.DonGia
    FROM HoaDon hd
    INNER JOIN inserted i ON hd.MaHD = i.MaHD;
END
GO
INSERT INTO ChiTietHoaDon (MaHD, MaDU, SoLuong, DonGia)
VALUES (1, 2, 3, 50000); -- Tăng TongTien của HD số 1 thêm 3*50000
SELECT TongTien FROM HoaDon WHERE MaHD = 1;
go

--Trigger: Cập nhật điểm tích lũy khách hàng khi thêm hóa đơn
CREATE TRIGGER trg_CapNhatDiemTichLuy
ON HoaDon
AFTER INSERT
AS
BEGIN
    UPDATE kh
    SET kh.DiemTichLuy = kh.DiemTichLuy + CAST(i.TongTien / 10000 AS INT)
    FROM KhachHang kh
    INNER JOIN inserted i ON kh.MaKH = i.MaKH
    WHERE i.MaKH IS NOT NULL;
END
GO
INSERT INTO HoaDon (MaKH, MaNV, NgayLapHD, TongTien)
VALUES (1, 2, GETDATE(), 55000); -- Khách hàng 1 sẽ được +5 điểm
SELECT DiemTichLuy FROM KhachHang WHERE MaKH = 1;
GO

--Trigger: Tự động điền ngày tạo khi thêm hóa đơn
CREATE TRIGGER trg_SetNgayLapHoaDon
ON HoaDon
AFTER INSERT
AS
BEGIN
    UPDATE HoaDon
    SET NgayLapHD = GETDATE()
    WHERE MaHD IN (SELECT MaHD FROM inserted);
END
GO
INSERT INTO HoaDon (MaKH, MaNV, TongTien) VALUES (1, 1, 100000);
SELECT * FROM HoaDon;
GO

--Trigger in thông báo khi sửa tên
    CREATE TRIGGER trg_ThongBaoSuaTen
ON NhanVien
AFTER UPDATE
AS
BEGIN
    IF UPDATE(HoTen)
        PRINT 'Ten nhan vien đa đuoc cap nhat!';
END
GO
UPDATE NhanVien SET HoTen = N'Nguyen Van C' WHERE HoTen = N'Nguyen Van A';
GO  

-- VII. Phân quyền & bảo mật cơ sở dữ liệu

--dữ liệu mẫu 
CREATE TABLE Nhanvien (
    MaNV INT PRIMARY KEY,
    HoTen NVARCHAR(50),
    DienThoai NVARCHAR(20),
    Luong DECIMAL(18,2) -- chúng ta sẽ mã hóa cột này
);

--Tạo master key và chứng chỉ:
-- Tạo master key
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'StrongPassword123!';

-- Tạo chứng chỉ
CREATE CERTIFICATE CertDienThoai
WITH SUBJECT = 'Ma hoa so dien thoai NhanVien';

--Tạo symmetric key:
CREATE SYMMETRIC KEY SymKeyDienThoai
WITH ALGORITHM = AES_256
ENCRYPTION BY CERTIFICATE CertDienThoai;

--Mã hóa dữ liệu khi INSERT:
-- Mở khóa symmetric key
OPEN SYMMETRIC KEY SymKeyDienThoai
DECRYPTION BY CERTIFICATE CertDienThoai;

-- Chèn dữ liệu với mã hóa
INSERT INTO NhanVien(MaNV, HoTen, DienThoai)
VALUES (1, N'Nguyen Van A',
        ENCRYPTBYKEY(KEY_GUID('SymKeyDienThoai'), CAST('0912345678' AS VARBINARY(128))));
-- Đóng khóa key
CLOSE SYMMETRIC KEY SymKeyDienThoai;

--Giải mã dữ liệu khi SELECT:
OPEN SYMMETRIC KEY SymKeyDienThoai
DECRYPTION BY CERTIFICATE CertDienThoai;

SELECT MaNV, HoTen,
       CAST(DECRYPTBYKEY(DienThoai) AS VARCHAR(20)) AS DienThoai
FROM NhanVien;
CLOSE SYMMETRIC KEY SymKeyDienThoai;

--Xác thực truy cập (Phân quyền)
-- Tạo login SQL Server
CREATE LOGIN UserNV WITH PASSWORD = 'Password123!';

-- Tạo user trong database
CREATE USER UserNV FOR LOGIN UserNV;

-- Cho phép đọc dữ liệu
GRANT SELECT ON NhanVien TO UserNV;

-- Nếu muốn cho phép thêm mới dữ liệu
GRANT INSERT ON NhanVien TO UserNV;

-- Thu hồi quyền
REVOKE INSERT ON NhanVien FROM UserNV;

--Backup và Restore cơ sở dữ liệu
-- Backup full
BACKUP DATABASE QLNV
TO DISK = 'D:\Backup\QLNV_FULL.bak'
WITH FORMAT, INIT, NAME = 'Backup QuanLyNuocGiaiKhat Full';

-- Restore full
RESTORE DATABASE QLNV
FROM DISK = 'D:\Backup\QuanLyNuocGiatKhat_FULL.bak'
WITH REPLACE;

--Lập lịch / Tự động hóa công việc

USE msdb;
GO

EXEC sp_add_job
    @job_name = N'BackupQLNV';

EXEC sp_add_jobstep
    @job_name = N'BackupQLNV',
    @step_name = N'BackupFull',
    @subsystem = N'TSQL',
    @command = N'BACKUP DATABASE QLNV TO DISK = ''C:\Backup\QLNV_FULL.bak'' WITH FORMAT, INIT',
    @retry_attempts = 2,
    @retry_interval = 5;

-- Lập lịch job chạy hàng ngày 1h sáng
EXEC sp_add_schedule
    @schedule_name = N'Schedule_BackupDaily',
    @freq_type = 4,  -- daily
    @freq_interval = 1,
    @active_start_time = 010000; -- 01:00 AM

EXEC sp_attach_schedule
    @job_name = N'BackupQLNV',
    @schedule_name = N'Schedule_BackupDaily';

-- Bật job
EXEC sp_add_jobserver
    @job_name = N'BackupQLNV';



















