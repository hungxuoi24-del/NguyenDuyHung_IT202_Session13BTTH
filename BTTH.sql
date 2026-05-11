CREATE DATABASE session13_BTTH;
USE session13_BTTH;

CREATE TABLE Services (
	service_id INT PRIMARY KEY, 
    service_name VARCHAR(100) NOT NULL,
    price DECIMAL (10, 2) CHECK (price > 0)
);

CREATE TABLE Wallets (
	patient_id INT PRIMARY KEY,
    balance DECIMAL(10, 2) CHECK (balance > 0),
    wallet_status VARCHAR(200)
);

CREATE TABLE Service_Usages (
	usage_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    service_id INT,
    actual_price DECIMAL(10,2)
);

INSERT INTO Services
VALUES
(1, 'Kham tong quat', 100000),
(2, 'Noi soi da day', 200000),
(3, 'Xet nghiem mau', 50000);

INSERT INTO Wallets
VALUES
(101, 500000, 'Active'),
(102, 300000, 'Inactive'),
(103, 50000, 'Active');

-- PHẦN A
-- Thời điểm kích hoạt là trước khi thêm vào bảng nên dùng BEFORE INSERT 
-- Tạo biến: (DECLARE v_price DECIMAL(10, 2))  để lưu giá của dịch vụ của bảng Services
-- Tạo biến: (DECLARE v_balance DECIMAL(10, 2)) để lưu số dư ví của bệnh nhân ở bảng Wallets
-- Tạo biến: (DECLARE v_status VARCHAR(20)) để lưu trạng thái của ví ở bảng Wallets

-- PHẦN B
DELIMITER //
CREATE TRIGGER AutoDeducWallet
BEFORE INSERT ON Service_Usages
FOR EACH ROW
BEGIN 
	DECLARE v_price DECIMAL(10, 2);
    DECLARE v_balance DECIMAL(10, 2);
    DECLARE v_status VARCHAR(20);
    
    SELECT price
    INTO v_price
    FROM Services
    WHERE service_id = NEW.service_id;
    
    SELECT balance, wallet_status
    INTO v_balance, v_status
    FROM Wallets
    WHERE patient_id = NEW.patient_id;
    
    IF v_status = 'Inactive' THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ví trả trước đang bị khóa';
	END IF;
    
    IF v_balance < v_price THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Số dư ví không đủ để thanh toán';
	ELSEIF v_balance > v_price THEN
		SET NEW.actual_price = v_price - v_balance;
	END IF;
    
    UPDATE Wallets
    SET balance = balance - v_price
    WHERE patient_id = NEW.patient_id;
    
END //
DELIMITER ;

-- 1. Giao dịch hợp lệ
INSERT INTO Service_Usages (patient_id, service_id)
VALUES 
(101, 1);

SELECT * FROM Wallets;

-- 2. Thẻ khóa
INSERT INTO Service_Usages (patient_id, service_id)
VALUES
(102 ,1);

-- 3. Cháy ví 
INSERT INTO Service_Usages (patient_id, service_id)
VALUES 
(103, 2);



