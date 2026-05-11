DELIMITER //

CREATE PROCEDURE CalculateBill(
    IN  p_total_cost    DECIMAL(15,2),
    IN  p_patient_type  VARCHAR(10),
    OUT p_final_amount  DECIMAL(15,2),
    OUT p_message       VARCHAR(100)
)
BEGIN
    -- Bước 1: Kiểm tra chi phí hợp lệ
    IF p_total_cost <= 0 THEN
        SET p_final_amount = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Bước 2 & 3: Tính theo diện bệnh nhân
        IF p_patient_type = 'BHYT' THEN
            SET p_final_amount = p_total_cost * 0.20;
        ELSEIF p_patient_type = 'VIP' THEN
            SET p_final_amount = p_total_cost * 0.90;
        ELSEIF p_patient_type = 'THUONG' THEN
            SET p_final_amount = p_total_cost * 1.00;
        ELSE
            SET p_final_amount = 0;
            SET p_message = 'Lỗi: Diện bệnh nhân không hợp lệ';
        END IF;

        -- Bước 4: Gán thông báo thành công (chỉ khi chưa gán lỗi)
        IF p_final_amount > 0 OR p_patient_type IN ('BHYT','VIP','THUONG') THEN
            SET p_message = 'Đã tính toán xong';
        END IF;
    END IF;
END //

DELIMITER ;
-- TH1: Bệnh nhân BHYT, chi phí 500,000
CALL CalculateBill(500000, 'BHYT', @amount, @msg);
SELECT @amount AS so_tien, @msg AS thong_bao;
-- Kết quả: so_tien = 100000, thong_bao = 'Đã tính toán xong'

-- TH2: Bệnh nhân VIP, chi phí 1,000,000
CALL CalculateBill(1000000, 'VIP', @amount, @msg);
SELECT @amount AS so_tien, @msg AS thong_bao;
-- Kết quả: so_tien = 900000, thong_bao = 'Đã tính toán xong'

-- TH3: Bệnh nhân THUONG, chi phí 300,000
CALL CalculateBill(300000, 'THUONG', @amount, @msg);
SELECT @amount AS so_tien, @msg AS thong_bao;
-- Kết quả: so_tien = 300000, thong_bao = 'Đã tính toán xong'

-- TH4: Chi phí âm → bẫy lỗi
CALL CalculateBill(-500000, 'BHYT', @amount, @msg);
SELECT @amount AS so_tien, @msg AS thong_bao;
-- Kết quả: so_tien = 0, thong_bao = 'Lỗi: Chi phí không hợp lệ'