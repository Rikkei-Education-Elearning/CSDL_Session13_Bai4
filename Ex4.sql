
CREATE TABLE IF NOT EXISTS Appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    doctor_id INT NOT NULL,
    patient_id INT NOT NULL,
    appointment_time DATETIME NOT NULL, 
    status VARCHAR(20) NOT NULL DEFAULT 'Pending' 
);


INSERT INTO Appointments (appointment_id, doctor_id, patient_id, appointment_time, status) VALUES
(101, 1, 10, '2026-06-01 08:00:00', 'Pending'),   
(102, 1, 11, '2026-06-01 09:00:00', 'Cancelled'); 


DROP TRIGGER IF EXISTS Before_Appointment_Insert;
DELIMITER //

CREATE TRIGGER Before_Appointment_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE booking_count INT;

    SELECT COUNT(*) INTO booking_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status <> 'Cancelled'; 

    IF booking_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //
DELIMITER ;


DROP TRIGGER IF EXISTS Before_Appointment_Update;
DELIMITER //

CREATE TRIGGER Before_Appointment_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
    DECLARE booking_count INT;
    SELECT COUNT(*) INTO booking_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status <> 'Cancelled'          
      AND appointment_id <> NEW.appointment_id;

    IF booking_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //
DELIMITER ;