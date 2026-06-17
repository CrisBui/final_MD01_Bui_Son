--- I. Bối cảnh
--- II. DDL
CREATE TABLE Students(
    MaHV VARCHAR(10) PRIMARY KEY,
    HoTen VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    SDT VARCHAR(15),
    NgaySinh DATE
);
CREATE TABLE Courses(
    MaKH VARCHAR(10) PRIMARY KEY ,
    TenKH VARCHAR(100) NOT NULL ,
    TheLoai VARCHAR(50),
    HocPhi NUMERIC(12, 2) CHECK(HocPhi >= 0),
    SoLuongHV INT DEFAULT 0
);
CREATE TABLE Enrollents(
    MaDK VARCHAR(10) PRIMARY KEY,
    MaHV VARCHAR(10) NOT NULL REFERENCES Students(MaHV),
    MaKH VARCHAR(10) NOT NULL REFERENCES Courses(MaKH),
    NgayDangKy DATE DEFAULT CURRENT_DATE,
    TrangThai VARCHAR(50)
);
CREATE TABLE Payments(
    MaTT VARCHAR(10) PRIMARY KEY ,
    MaDK VARCHAR(10) NOT NULL REFERENCES Enrollents(MaDK),
    PhuongThuc VARCHAR(50),
    NgayTT DATE,
    SoTien NUMERIC(12,2) CHECK ( SoTien >= 0 )
);

--- III. DML
INSERT INTO Students(MaHV, HoTen, Email, SDT, NgaySinh) VALUES
('S001', 'Nguyen Van An', 'an.n@example.com','0981234567','1999-10-11'),
('S002','Tran Thi Binh','binh.t@example.com','0902345678','1992-01-02'),
('S003','Le Minh Chau','chau.l@example.com','0913456789','2001-11-02'),
('S004','Pham Quoc Dat','dat.p@example.com','0984567890','1998-02-11'),
('S005','Vo Thanh Em','em.v@example.com','0935678901','1998-03-02');

INSERT INTO Courses(MaKH, TenKH, TheLoai, HocPhi) VALUES
('C001', 'Python Basic','Lập trình',1200000),
('C002','Digital Mkt','Marketing',850000),
('C003','Data Analysis','Phân tích dữ liệu',1500000),
('C004','UI/UX Design','Thiết kế',1000000),
('C005','Advanced Java','Lập trình',1800000);

INSERT INTO Enrollents(MaDK, MaHV, MaKH, NgayDangKy, TrangThai) VALUES
('EN001', 'S001', 'C001', '2025-06-01', 'Đang học'),
('EN002','S002','C001','2025-06-02','Hoàn thành'),
('EN003','S003','C001','2025-06-03','Hoàn thành'),
('EN004','S004','C002','2025-06-04','Đã Huỷ'),
('EN005','S005','C003','2025-06-05','Đang học');

INSERT INTO Payments(MaTT, MaDK, PhuongThuc, NgayTT, SoTien) VALUES
('PA001','EN001','Credit Card','2025-06-01',1200000),
('PA002','EN002','E-Wallet','2025-06-02',1200000),
('PA003','EN003','Bank Transfer','2025-06-04',1200000),
('PA004','EN004','Credit Card','2025-06-05',850000);


--- IV
-- 1. Cập nhật học phí:
UPDATE Courses
SET HocPhi = HocPhi * 0.8
WHERE TheLoai LIKE 'Lập trình';
-- 2. Hủy đăng ký học:
/*
Do vướng ràng buộc các ngoại nên ta phải xóa dữ liệu ở các bảng con rồi mới đến bảng cha thì sẽ không gặp lỗi
Thứ tự xóa : Payments -> Enrollments -> Students
*/
DELETE FROM Payments
WHERE MaDK = (SELECT MaDK FROM Enrollents WHERE MaHV = 'S001');
DELETE FROM Enrollents
WHERE MaHV = 'S001';
DELETE FROM Students
WHERE MaHV = 'S001';

-- 3. Báo cáo danh sách đã thanh toán:
SELECT e.MaDK, s.HoTen, c.TenKH, p.NgayTT, p.SoTien
FROM Students s
    JOIN Enrollents e
        ON s.MaHV = e.MaHV
    JOIN Courses c
        ON c.MaKH = e.MaKH
    JOIN Payments p
        ON e.MaDK = p.MaDK
WHERE p.SoTien > 0
ORDER BY p.NgayTT DESC;

-- 4. Tìm kiếm học viên quên thông tin:
SELECT s.MaHV, s.HoTen, s.SDT
FROM Students s
WHERE s.SDT LIKE ('098%') AND EXTRACT (YEAR FROM s.NgaySinh) = 1998;

--   5. Hiển thị danh sách lên Web (Phân trang):
SELECT c.MaKH, c.TenKH, c.HocPhi
FROM Courses c
LIMIT 2 OFFSET 2;

---- V. Báo cáo & phân tích nghiệp vụ

--   1. Xuất biên lai tổng hợp:
SELECT s.MaHV, s.HoTen, c.TenKH, p.SoTien
FROM Students s
         JOIN Enrollents e
              ON s.MaHV = e.MaHV
         JOIN Courses c
              ON c.MaKH = e.MaKH
         JOIN Payments p
              ON e.MaDK = p.MaDK
WHERE p.SoTien = 0 OR p.SoTien ISNULL;

-- 2.Tính KPI & Khóa học "Best-seller":
SELECT c.MaKH, c.TenKH, count(c.MaKH) "Tổng lượt đăng ký", sum(p.SoTien) "Tổng doanh thu thực thế"
FROM Courses c
    JOIN Enrollents e
        ON c.MaKH = e.MaKH
    JOIN Payments p
        ON e.MaDK = p.MaDK
GROUP BY c.MaKH
HAVING count(c.MaKH) >= 2;

-- 3.
SELECT e.MaDK, s.MaHV, s.HoTen, e.NgayDangKy
FROM Students s
         JOIN Enrollents e
              ON s.MaHV = e.MaHV
         JOIN Courses c
              ON c.MaKH = e.MaKH
         JOIN Payments p
              ON e.MaDK = p.MaDK
WHERE p.SoTien = 0 OR p.SoTien ISNULL;

-- 4.Phân tích khách hàng thân thiết (VIP):
SELECT s.MaHV, s.HoTen, s.Email, sum(p.SoTien) "Tổng tiền"
FROM Students s
         JOIN Enrollents e
              ON s.MaHV = e.MaHV
         JOIN Courses c
              ON c.MaKH = e.MaKH
         JOIN Payments p
              ON e.MaDK = p.MaDK
GROUP BY s.MaHV
HAVING  sum(p.SoTien) >= 1000000;



--- VI. View, Trigger, Function/Procedure – Hướng nghiệp vụ thực tế

--   1. View: Khóa học mới ghi danh – vw_RecentEnrollments
CREATE VIEW vw_RecentEnrollments AS
SELECT s.HoTen, c.TenKH, e.NgayDangKy, e.TrangThai
FROM Students s
         JOIN Enrollents e
              ON s.MaHV = e.MaHV
         JOIN Courses c
              ON c.MaKH = e.MaKH
WHERE e.NgayDangKy >= '2025-06-01'
ORDER BY e.NgayDangKy DESC;

-- SELECT * FROM vw_RecentEnrollments;

--   2. View: Doanh thu khóa học cao – vw_HighRevenueCourses
CREATE VIEW vw_HighRevenueCourses AS
SELECT c.TenKH, c.TheLoai, sum(p.SoTien) "Tổng doanh thu thực thế"
FROM Courses c
         JOIN Enrollents e
              ON c.MaKH = e.MaKH
         JOIN Payments p
              ON e.MaDK = p.MaDK
GROUP BY c.MaKH
HAVING sum(p.SoTien) >= 1000000;

-- SELECT  * FROM vw_HighRevenueCourses;

-- 3.Trigger: Kiểm tra logic ngày thanh toán – tg_check_payment_date
CREATE OR REPLACE FUNCTION trigger_check_payment_date()
RETURNS TRIGGER
AS $$
DECLARE
    v_ngayDK DATE;
BEGIN
    SELECT e.NgayDangKy INTO v_ngayDK FROM Enrollents e WHERE e.MaDK = NEW.MaDK;
    IF (NEW.NgayTT < v_ngayDK) THEN
        RAISE EXCEPTION 'Ngày thanh toán không hợp lệ';
    end if;
    RETURN NEW;
end;
$$
LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER tg_update_student_count BEFORE INSERT OR UPDATE ON Payments
FOR EACH ROW
EXECUTE FUNCTION trigger_check_payment_date();

-- INSERT INTO Payments(MaTT, MaDK, PhuongThuc, NgayTT, SoTien) VALUES
-- ('PA005', 'EN002', 'Banking', '2020-03-01', 1000000);

-- 4.Trigger: Cập nhật sĩ số lớp học – tg_update_student_count
CREATE OR REPLACE FUNCTION trigger_update_student_count()
    RETURNS TRIGGER
AS $$
BEGIN
    UPDATE Courses
    SET SoLuongHV = SoLuongHV + 1
    WHERE MaKH = NEW.MaKH;
    RETURN NEW;
end;
$$
    LANGUAGE plpgsql;


CREATE OR REPLACE TRIGGER tg_update_student_count AFTER INSERT ON Enrollents FOR EACH ROW
EXECUTE FUNCTION  trigger_update_student_count();

-- SELECT * FROM Courses WHERE MaKH = 'C003';
-- INSERT INTO Enrollents(MaDK, MaHV, MaKH, NgayDangKy, TrangThai) VALUES
-- ('EN006', 'S005', 'C003', '2026-06-16', 'Dang hoc');

-- 5. Procedure: Thêm khóa học mới – sp_add_course

CREATE OR REPLACE PROCEDURE sp_add_course(p_MaKH VARCHAR(15), p_TenKH VARCHAR(15), p_TheLoai VARCHAR(15), p_HocPhi NUMERIC(12,2))
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Courses(MaKH, TenKH, TheLoai, HocPhi, SoLuongHV) VALUES (p_MaKH, p_TenKH, p_TheLoai, p_HocPhi, 0);
end;
$$;
--  CALL sp_add_course('C010', 'Ban Hang Online', 'Sales', 500000);
SELECT * FROM Courses;  
-- 6.Chuyển đổi khóa học – sp_switch_course
CREATE OR REPLACE PROCEDURE sp_switch_course(p_MaDK VARCHAR(15), p_MaKH VARCHAR(15))
LANGUAGE plpgsql
AS $$
DECLARE
    v_MaKH_cu VARCHAR(15);
BEGIN
    SELECT MaKH INTO v_MaKH_cu FROM Enrollents WHERE MaDK = p_MaDK;
    UPDATE Enrollents
    SET MaKH = p_MaKH
    WHERE MaDK = p_MaDK;

    UPDATE Courses
    SET SoLuongHV = SoLuongHV - 1
    WHERE MaKH = v_MaKH_cu;

    UPDATE Courses
    SET SoLuongHV = SoLuongHV + 1
    WHERE MaKH = p_MaKH;
end;
$$;

-- CALL sp_switch_course('EN004', 'C003');
-- SELECT *
-- FROM Courses c
--     JOIN Enrollents e
--         ON c.MaKH = e.MaKH;
