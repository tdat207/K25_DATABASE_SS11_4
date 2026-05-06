CREATE DATABASE bai4;
USE bai4;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(15),
    total_debt DECIMAL(15, 2) DEFAULT 0
);

INSERT INTO Patients VALUES 
(1, 'Nguyễn Văn A', '0912345678', 500000),
(2, 'Trần Thị B', '0988888888', 1200000);

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(15, 2),
    OUT p_status_message VARCHAR(100)
)
BEGIN
    -- Bước 1: Chặn truy vấn trống để bảo mật hệ thống
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Security Error: Dữ liệu tra cứu không được để trống.';
    
    -- Bước 2: Thực hiện tra cứu linh hoạt
    ELSE
        -- Khởi tạo giá trị mặc định
        SET p_total_debt = 0;
        SET p_status_message = 'Không tìm thấy thông tin bệnh nhân.';

        -- Ưu tiên tìm theo ID
        IF p_patient_id IS NOT NULL THEN
            SELECT total_debt, 'Tìm thấy theo mã bệnh nhân'
            INTO p_total_debt, p_status_message
            FROM Patients WHERE patient_id = p_patient_id;
            
        -- Nếu không có ID thì tìm theo Phone
        ELSEIF p_phone IS NOT NULL THEN
            SELECT total_debt, 'Tìm thấy theo số điện thoại'
            INTO p_total_debt, p_status_message
            FROM Patients WHERE phone = p_phone;
        END IF;
        
        -- Kiểm tra lại nếu sau truy vấn vẫn không có kết quả 
        IF p_total_debt IS NULL THEN
            SET p_total_debt = 0;
            SET p_status_message = 'Không tìm thấy thông tin bệnh nhân.';
        END IF;
    END IF;
END //

DELIMITER ;

-- Nghiệm thu:
-- 1. tra cứu theo ID:
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt AS 'Số tiền nợ', @msg AS 'Trạng thái';

-- 2. Tra cứu theo sdt:
CALL GetPatientDebt(NULL, '0988888888', @debt, @msg);
SELECT @debt AS 'Số tiền nợ', @msg AS 'Trạng thái';

-- 3. truyền dữ liệu không tồn tại
CALL GetPatientDebt(999, NULL, @debt, @msg);
SELECT @debt AS 'Số tiền nợ', @msg AS 'Trạng thái';
