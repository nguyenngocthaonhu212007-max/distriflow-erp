-- ============================================================================
-- DISTRIFLOW ERP - NPP HL (LONG AN, VIETNAM)
-- Database Schema (3NF, 11 Core Entities) + Sample Seed Data
-- Compatible with MySQL 8.0+ / PostgreSQL (with minor type notes) / SQLite
-- Generated for MIS Project Submission
-- ============================================================================

-- Drop tables in reverse dependency order if re-running
DROP TABLE IF EXISTS AuditLog;
DROP TABLE IF EXISTS Debt;
DROP TABLE IF EXISTS StockMovement;
DROP TABLE IF EXISTS OrderLine;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS DeliveryTrip;
DROP TABLE IF EXISTS Vehicle;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS Zone;

-- ============================================================================
-- 1. BUSINESS MASTER DATA MANAGEMENT (Zone, Customer, Product)
-- ============================================================================

CREATE TABLE Zone (
    Zone_ID VARCHAR(10) PRIMARY KEY,
    Zone_Name VARCHAR(100) NOT NULL,
    Note VARCHAR(255)
);

CREATE TABLE Users (
    User_ID VARCHAR(10) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(120) UNIQUE NOT NULL,
    Role VARCHAR(30) NOT NULL CHECK (Role IN ('Owner', 'Accountant', 'Warehouse', 'Sales', 'Delivery', 'Driver')),
    Role_Label VARCHAR(100),
    Vehicle_ID VARCHAR(10) NULL,
    Assigned_Trip_ID VARCHAR(10) NULL
);

CREATE TABLE Vehicle (
    Vehicle_ID VARCHAR(10) PRIMARY KEY,
    License_Plate VARCHAR(20) UNIQUE NOT NULL,
    Driver_ID VARCHAR(10),
    Status VARCHAR(30) NOT NULL DEFAULT 'Hoạt động',
    FOREIGN KEY (Driver_ID) REFERENCES Users(User_ID)
);

CREATE TABLE Customer (
    Customer_ID VARCHAR(10) PRIMARY KEY,
    Customer_Name VARCHAR(150) NOT NULL,
    Zone_ID VARCHAR(10) NOT NULL,
    Address VARCHAR(255) NOT NULL,
    Ward VARCHAR(50),
    Assigned_Sales_ID VARCHAR(10),
    Credit_Limit DECIMAL(15, 2) NOT NULL DEFAULT 0,
    FOREIGN KEY (Zone_ID) REFERENCES Zone(Zone_ID),
    FOREIGN KEY (Assigned_Sales_ID) REFERENCES Users(User_ID)
);

CREATE TABLE Product (
    SKU_ID VARCHAR(15) PRIMARY KEY,
    Product_Name VARCHAR(150) NOT NULL,
    Unit VARCHAR(30) NOT NULL DEFAULT 'Thùng',
    Unit_Price DECIMAL(15, 2) NOT NULL CHECK (Unit_Price >= 0),
    On_Hand INT NOT NULL DEFAULT 0 CHECK (On_Hand >= 0),
    Min_Stock INT NOT NULL DEFAULT 0,
    Is_Active BOOLEAN NOT NULL DEFAULT TRUE
);

-- ============================================================================
-- 2. ORDER, DELIVERY & INVENTORY MANAGEMENT
-- ============================================================================

CREATE TABLE DeliveryTrip (
    Trip_ID VARCHAR(10) PRIMARY KEY,
    Zone_ID VARCHAR(10) NOT NULL,
    Vehicle_ID VARCHAR(10) NOT NULL,
    Driver_ID VARCHAR(10) NOT NULL,
    Delivery_Staff_ID VARCHAR(10) NOT NULL,
    Trip_Status VARCHAR(40) NOT NULL DEFAULT 'Đang lập kế hoạch',
    Trip_Date DATE NOT NULL,
    FOREIGN KEY (Zone_ID) REFERENCES Zone(Zone_ID),
    FOREIGN KEY (Vehicle_ID) REFERENCES Vehicle(Vehicle_ID),
    FOREIGN KEY (Driver_ID) REFERENCES Users(User_ID),
    FOREIGN KEY (Delivery_Staff_ID) REFERENCES Users(User_ID)
);

CREATE TABLE Orders (
    Order_ID VARCHAR(15) PRIMARY KEY,
    Customer_ID VARCHAR(10) NOT NULL,
    Zone_ID VARCHAR(10) NOT NULL,
    Created_By VARCHAR(10) NOT NULL,
    Order_Source VARCHAR(30) NOT NULL CHECK (Order_Source IN ('Sales_Tong_Hop', 'Sales_Chuyen_DMS', 'Tap_Hoa_Direct')),
    Order_Status VARCHAR(30) NOT NULL CHECK (Order_Status IN (
        'Phiếu tạm', 'Chờ duyệt', 'Đã xác nhận', 'Đã xếp xe',
        'Đã chất hàng', 'Đang giao', 'Đã giao', 'Giao thất bại', 'Đã hủy'
    )),
    Payment_Method VARCHAR(20) NOT NULL CHECK (Payment_Method IN ('Cash', 'Credit')),
    Order_Date DATE NOT NULL,
    Trip_ID VARCHAR(10) NULL,
    Stop_Sequence INT NULL,
    Fail_Reason VARCHAR(100) NULL,
    Fail_Note VARCHAR(255) NULL,
    External_DMS_Code VARCHAR(50) NULL,
    Is_Deleted BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    FOREIGN KEY (Zone_ID) REFERENCES Zone(Zone_ID),
    FOREIGN KEY (Created_By) REFERENCES Users(User_ID),
    FOREIGN KEY (Trip_ID) REFERENCES DeliveryTrip(Trip_ID)
);

CREATE TABLE OrderLine (
    OrderLine_ID INT AUTO_INCREMENT PRIMARY KEY,
    Order_ID VARCHAR(15) NOT NULL,
    SKU_ID VARCHAR(15) NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Unit_Price DECIMAL(15, 2) NOT NULL CHECK (Unit_Price >= 0),
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID),
    FOREIGN KEY (SKU_ID) REFERENCES Product(SKU_ID)
);

CREATE TABLE StockMovement (
    Movement_ID VARCHAR(15) PRIMARY KEY,
    Movement_Date VARCHAR(20) NOT NULL,
    SKU_ID VARCHAR(15) NOT NULL,
    Movement_Type VARCHAR(30) NOT NULL CHECK (Movement_Type IN ('Inbound', 'Outbound', 'Reserve', 'Release', 'Adjustment')),
    Quantity INT NOT NULL,
    Reference_Code VARCHAR(50),
    Note VARCHAR(255),
    FOREIGN KEY (SKU_ID) REFERENCES Product(SKU_ID)
);

-- ============================================================================
-- 3. FINANCIAL MANAGEMENT & SYSTEM CONTROL (Debt, AuditLog)
-- ============================================================================

CREATE TABLE Debt (
    Debt_ID VARCHAR(15) PRIMARY KEY,
    Order_ID VARCHAR(15) NOT NULL,
    Customer_ID VARCHAR(10) NOT NULL,
    Amount DECIMAL(15, 2) NOT NULL CHECK (Amount >= 0),
    Is_Paid BOOLEAN NOT NULL DEFAULT FALSE,
    Delivered_Date DATE NOT NULL,
    Age_Days INT NOT NULL DEFAULT 0,
    FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID),
    FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE AuditLog (
    Log_ID VARCHAR(15) PRIMARY KEY,
    Log_Time VARCHAR(20) NOT NULL,
    User_Email VARCHAR(120) NOT NULL,
    User_Role VARCHAR(50) NOT NULL,
    Action_Code VARCHAR(50) NOT NULL,
    Detail VARCHAR(255) NOT NULL
);

-- ============================================================================
-- 4. SAMPLE SEED DATA (MATCHES PROTOTYPE index.html)
-- ============================================================================

INSERT INTO Zone (Zone_ID, Zone_Name, Note) VALUES
('Z01', 'TP. Tân An', 'Kho tổng NPP HL: Đường Hùng Vương, P.2, TP. Tân An, Long An'),
('Z02', 'H. Tân Trụ', 'Đặc thù kênh rạch sông Vàm Cỏ'),
('Z03', 'H. Châu Thành', 'Đặc thù kênh rạch sông Vàm Cỏ'),
('Z04', 'H. Bến Lức', 'Dọc QL1A, Cao tốc TP.HCM – Trung Lương');

INSERT INTO Users (User_ID, Full_Name, Email, Role, Role_Label, Vehicle_ID, Assigned_Trip_ID) VALUES
('U01', 'Nguyễn Văn Hùng', 'hung.owner@npphl.vn', 'Owner', 'Chủ NPP', NULL, NULL),
('U02', 'Trần Thị Mai', 'mai.kt@npphl.vn', 'Accountant', 'Kế toán', NULL, NULL),
('U03', 'Lê Hoàng Yến', 'yen.kt@npphl.vn', 'Accountant', 'Kế toán', NULL, NULL),
('U04', 'Phạm Minh Tuấn', 'tuan.kho@npphl.vn', 'Warehouse', 'Thủ kho', NULL, NULL),
('U05', 'Võ Quốc Bảo', 'bao.sales@npphl.vn', 'Sales', 'Sales 1 (Võ Quốc Bảo)', NULL, NULL),
('U06', 'Đặng Minh Khôi', 'khoi.sales@npphl.vn', 'Sales', 'Sales 2 (Đặng Minh Khôi)', NULL, NULL),
('U07', 'Nguyễn Thảo Vy', 'vy.sales@npphl.vn', 'Sales', 'Sales 3', NULL, NULL),
('U08', 'Trương Văn An', 'an.gh@npphl.vn', 'Delivery', 'Giao hàng (TRIP01)', NULL, 'TRIP01'),
('U09', 'Bùi Quốc Khánh', 'khanh.gh@npphl.vn', 'Delivery', 'Giao hàng (TRIP02)', NULL, 'TRIP02'),
('U10', 'Phan Gia Huy', 'huy.gh@npphl.vn', 'Delivery', 'Giao hàng (TRIP03)', NULL, 'TRIP03'),
('U11', 'Lý Thành Đạt', 'dat.gh@npphl.vn', 'Delivery', 'Giao hàng (TRIP04)', NULL, 'TRIP04'),
('U12', 'Huỳnh Tấn Phát', 'phat.tx@npphl.vn', 'Driver', 'Tài xế lái xe (62C-123.45)', 'VEH01', 'TRIP01'),
('U13', 'Ngô Thanh Tâm', 'tam.tx@npphl.vn', 'Driver', 'Tài xế lái xe (62D-678.90)', 'VEH02', 'TRIP02'),
('U14', 'Đỗ Văn Long', 'long.tx@npphl.vn', 'Driver', 'Tài xế lái xe (62C-246.80)', 'VEH03', 'TRIP03'),
('U15', 'Vũ Minh Đức', 'duc.tx@npphl.vn', 'Driver', 'Tài xế lái xe (62H-135.79)', 'VEH04', 'TRIP04'),
('U16', 'Hồ Quốc Việt', 'viet.tx@npphl.vn', 'Driver', 'Tài xế lái xe (62C-888.12)', 'VEH05', NULL);

INSERT INTO Vehicle (Vehicle_ID, License_Plate, Driver_ID, Status) VALUES
('VEH01', '62C-123.45', 'U12', 'Hoạt động'),
('VEH02', '62D-678.90', 'U13', 'Hoạt động'),
('VEH03', '62C-246.80', 'U14', 'Hoạt động'),
('VEH04', '62H-135.79', 'U15', 'Hoạt động'),
('VEH05', '62C-888.12', 'U16', 'Dự phòng');

INSERT INTO Customer (Customer_ID, Customer_Name, Zone_ID, Address, Ward, Assigned_Sales_ID, Credit_Limit) VALUES
('CUS001', 'Tạp hóa Cô Ba', 'Z01', '124 Nguyễn Huệ, P.1, TP. Tân An, Long An', 'P.1', 'U05', 18000000),
('CUS002', 'Tạp hóa Minh Phát', 'Z01', '45 Hùng Vương, P.2, TP. Tân An, Long An', 'P.2', 'U05', 20000000),
('CUS003', 'Cửa hàng Hồng Phúc', 'Z02', 'Đường tỉnh 833, TT. Tân Trụ, Long An', 'TT. Tân Trụ', 'U05', 25000000),
('CUS004', 'Tạp hóa Lan Anh', 'Z03', 'Đường tỉnh 827A, TT. Tầm Vu, H. Châu Thành, Long An', 'TT. Tầm Vu', 'U06', 18000000),
('CUS005', 'Tạp hóa Tư Nghĩa', 'Z04', 'QL1A, TT. Bến Lức, H. Bến Lức, Long An', 'TT. Bến Lức', 'U06', 12000000),
('CUS006', 'Tạp hóa Hai Hùng', 'Z01', '88 Nguyễn Đình Chiểu, P.3, TP. Tân An, Long An', 'P.3', 'U05', 15000000),
('CUS007', 'Cửa hàng Thanh Bình', 'Z01', '210 Quốc lộ 62, P.6, TP. Tân An, Long An', 'P.6', 'U05', 16000000);

INSERT INTO Product (SKU_ID, Product_Name, Unit, Unit_Price, On_Hand, Min_Stock, Is_Active) VALUES
('SKU001', 'Bia 333 Lon 330ml (Thùng 24)', 'Thùng', 285000, 20, 25, TRUE),
('SKU002', 'Nước ngọt Coca-Cola 320ml (Thùng 24)', 'Thùng', 215000, 150, 30, TRUE),
('SKU003', 'Trà xanh Không Độ 455ml (Thùng 24)', 'Thùng', 195000, 120, 25, TRUE),
('SKU004', 'Mì Hảo Hảo Tôm Chua Cay (Thùng 30)', 'Thùng', 118000, 170, 30, TRUE),
('SKU005', 'Nước mắm Nam Ngư 750ml (Thùng 12)', 'Thùng', 420000, 80, 20, TRUE),
('SKU006', 'Dầu ăn Neptune Light 1L (Thùng 12)', 'Thùng', 540000, 100, 20, TRUE),
('SKU007', 'Sữa tươi Vinamilk 100% 180ml (Thùng 48)', 'Thùng', 360000, 110, 25, TRUE),
('SKU008', 'Bột giặt OMO Matic 3.6kg (Thùng 4)', 'Thùng', 680000, 80, 15, TRUE);

INSERT INTO DeliveryTrip (Trip_ID, Zone_ID, Vehicle_ID, Driver_ID, Delivery_Staff_ID, Trip_Status, Trip_Date) VALUES
('TRIP01', 'Z01', 'VEH01', 'U12', 'U08', 'Đang lập kế hoạch', '2026-12-20'),
('TRIP02', 'Z02', 'VEH02', 'U13', 'U09', 'Đang giao', '2026-12-20'),
('TRIP03', 'Z03', 'VEH03', 'U14', 'U10', 'Đang lập kế hoạch', '2026-12-20'),
('TRIP04', 'Z04', 'VEH04', 'U15', 'U11', 'Hoàn tất', '2026-12-20');

INSERT INTO Orders (Order_ID, Customer_ID, Zone_ID, Created_By, Order_Source, Order_Status, Payment_Method, Order_Date, Trip_ID, Stop_Sequence, Fail_Reason, Fail_Note, External_DMS_Code, Is_Deleted) VALUES
('ORD001', 'CUS001', 'Z01', 'U05', 'Sales_Tong_Hop', 'Đã giao', 'Credit', '2026-10-13', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD002', 'CUS003', 'Z02', 'U02', 'Sales_Chuyen_DMS', 'Đã giao', 'Cash', '2026-12-20', NULL, NULL, NULL, NULL, 'DMS-002', FALSE),
('ORD003', 'CUS005', 'Z04', 'U02', 'Tap_Hoa_Direct', 'Đã giao', 'Credit', '2026-11-10', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD004', 'CUS004', 'Z03', 'U06', 'Sales_Tong_Hop', 'Đã giao', 'Credit', '2026-12-08', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD005', 'CUS001', 'Z01', 'U05', 'Sales_Tong_Hop', 'Đã giao', 'Credit', '2026-09-15', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD006', 'CUS002', 'Z01', 'U05', 'Sales_Tong_Hop', 'Đã xác nhận', 'Cash', '2026-12-20', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD007', 'CUS006', 'Z01', 'U02', 'Sales_Chuyen_DMS', 'Đã xác nhận', 'Credit', '2026-12-20', NULL, NULL, NULL, NULL, 'DMS-007', FALSE),
('ORD008', 'CUS007', 'Z01', 'U02', 'Sales_Chuyen_DMS', 'Đã xác nhận', 'Cash', '2026-12-20', NULL, NULL, NULL, NULL, 'DMS-008', FALSE),
('ORD009', 'CUS003', 'Z02', 'U05', 'Sales_Tong_Hop', 'Đang giao', 'Credit', '2026-12-20', 'TRIP02', 1, NULL, NULL, NULL, FALSE),
('ORD010', 'CUS004', 'Z03', 'U03', 'Tap_Hoa_Direct', 'Đã xếp xe', 'Cash', '2026-12-20', 'TRIP03', 1, NULL, NULL, NULL, FALSE),
('ORD011', 'CUS001', 'Z01', 'U05', 'Sales_Tong_Hop', 'Phiếu tạm', 'Credit', '2026-12-20', NULL, NULL, NULL, NULL, NULL, FALSE),
('ORD012', 'CUS005', 'Z04', 'U06', 'Sales_Tong_Hop', 'Giao thất bại', 'Cash', '2026-12-20', 'TRIP04', 1, 'Cửa hàng đóng cửa', 'Gọi 2 cuộc không bắt máy', NULL, FALSE),
('ORD013', 'CUS004', 'Z03', 'U06', 'Sales_Tong_Hop', 'Phiếu tạm', 'Cash', '2026-12-20', NULL, NULL, NULL, NULL, NULL, FALSE);

INSERT INTO OrderLine (Order_ID, SKU_ID, Quantity, Unit_Price) VALUES
('ORD001', 'SKU003', 40, 195000),
('ORD001', 'SKU005', 10, 420000),
('ORD002', 'SKU004', 30, 118000),
('ORD003', 'SKU007', 15, 360000),
('ORD004', 'SKU002', 20, 215000),
('ORD005', 'SKU001', 10, 285000),
('ORD005', 'SKU004', 10, 118000),
('ORD006', 'SKU008', 25, 680000),
('ORD006', 'SKU002', 30, 215000),
('ORD007', 'SKU006', 20, 540000),
('ORD008', 'SKU003', 15, 195000),
('ORD008', 'SKU004', 10, 118000),
('ORD009', 'SKU002', 15, 215000),
('ORD009', 'SKU005', 5, 420000),
('ORD010', 'SKU003', 20, 195000),
('ORD011', 'SKU006', 10, 540000),
('ORD012', 'SKU004', 20, 118000),
('ORD013', 'SKU007', 10, 360000);

INSERT INTO Debt (Debt_ID, Order_ID, Customer_ID, Amount, Is_Paid, Delivered_Date, Age_Days) VALUES
('DEBT001', 'ORD001', 'CUS001', 12000000, FALSE, '2026-10-13', 68),
('DEBT002', 'ORD002', 'CUS003', 3540000, TRUE, '2026-12-20', 0),
('DEBT003', 'ORD003', 'CUS005', 5400000, FALSE, '2026-11-10', 40),
('DEBT004', 'ORD004', 'CUS004', 4300000, FALSE, '2026-12-08', 12),
('DEBT005', 'ORD005', 'CUS001', 4030000, FALSE, '2026-09-15', 96);

INSERT INTO StockMovement (Movement_ID, Movement_Date, SKU_ID, Movement_Type, Quantity, Reference_Code, Note) VALUES
('SM01', '2026-12-01 08:00', 'SKU001', 'Inbound', 20, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM02', '2026-12-01 08:00', 'SKU002', 'Inbound', 150, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM03', '2026-12-01 08:00', 'SKU003', 'Inbound', 120, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM04', '2026-12-01 08:00', 'SKU004', 'Inbound', 170, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM05', '2026-12-01 08:00', 'SKU005', 'Inbound', 80, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM06', '2026-12-01 08:00', 'SKU006', 'Inbound', 100, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM07', '2026-12-01 08:00', 'SKU007', 'Inbound', 110, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM08', '2026-12-01 08:00', 'SKU008', 'Inbound', 80, 'Đầu kỳ', 'Nhập tồn đầu kỳ'),
('SM09', '2026-12-20 07:30', 'SKU004', 'Outbound', -30, 'ORD002', 'Giao thành công'),
('SM10', '2026-12-20 08:15', 'SKU008', 'Reserve', 25, 'ORD006', 'Giữ chỗ đơn đã xác nhận'),
('SM11', '2026-12-20 08:15', 'SKU002', 'Reserve', 30, 'ORD006', 'Giữ chỗ đơn đã xác nhận'),
('SM12', '2026-12-20 08:20', 'SKU006', 'Reserve', 20, 'ORD007', 'Giữ chỗ đơn đã xác nhận'),
('SM13', '2026-12-20 08:25', 'SKU003', 'Reserve', 15, 'ORD008', 'Giữ chỗ đơn đã xác nhận'),
('SM14', '2026-12-20 08:25', 'SKU004', 'Reserve', 10, 'ORD008', 'Giữ chỗ đơn đã xác nhận'),
('SM15', '2026-12-20 08:40', 'SKU002', 'Reserve', 15, 'ORD009', 'Đang giao TRIP02'),
('SM16', '2026-12-20 08:40', 'SKU005', 'Reserve', 5, 'ORD009', 'Đang giao TRIP02'),
('SM17', '2026-12-20 09:00', 'SKU003', 'Reserve', 20, 'ORD010', 'Đã xếp xe TRIP03'),
('SM18', '2026-12-20 10:15', 'SKU004', 'Release', 20, 'ORD012', 'Giao thất bại – Cửa hàng đóng cửa');

INSERT INTO AuditLog (Log_ID, Log_Time, User_Email, User_Role, Action_Code, Detail) VALUES
('AL01', '2026-12-20 07:30', 'mai.kt@npphl.vn', 'Kế toán', 'IMPORT_DMS', 'Import 3 đơn từ Excel Sales Chuyên (DMS-002, DMS-007, DMS-008)'),
('AL02', '2026-12-20 08:15', 'mai.kt@npphl.vn', 'Kế toán', 'CONFIRM_ORDER', 'Xác nhận ORD006 (Phiếu tạm → Đã xác nhận)'),
('AL03', '2026-12-20 09:00', 'yen.kt@npphl.vn', 'Kế toán', 'ASSIGN_TRIP', 'Xếp đơn ORD010 vào chuyến TRIP03 (H. Châu Thành)'),
('AL04', '2026-12-20 10:15', 'dat.gh@npphl.vn', 'Giao hàng', 'DELIVERY_FAILED', 'ORD012 thất bại – Lý do: Cửa hàng đóng cửa (Hoàn giữ chỗ 20 SKU004)'),
('AL05', '2026-12-20 10:45', 'hung.owner@npphl.vn', 'Chủ NPP', 'INIT_SYSTEM', 'Khởi tạo dữ liệu vận hành DistriFlow O2C – NPP HL');
