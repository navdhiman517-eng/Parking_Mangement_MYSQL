/*
  PARKING MANAGEMENT SYSTEM - CONSOLIDATED SQL CODEBOOK
  Source files: Phase 1 requirements, Phase 2 ER/relational design,
  Phase 3 normalization, Phase 4 applied stored programs.

  IMPORTANT
  - Phase 1 contains requirements and no SQL code.
  - Phase 2, Phase 3, and Phase 4 each contain overlapping schema/setup code.
  - These are preserved in separate sections as the source documents present
    different database/schema versions. Do not execute this entire file at once.
  - Select one schema version, then run its related code. Phase 4 programs are
    written for its own Phase 4 schema (including ExitRecord and HourlyRate).
  - No database execution was performed while compiling this collection.
*/

/* =======================================================================
   PHASE 2 - ER MODEL / RELATIONAL SCHEMA (MySQL)
   ======================================================================= */
CREATE DATABASE IF NOT EXISTS ParkingManagementSystem;
USE ParkingManagementSystem;

CREATE TABLE Owner (
    OwnerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Address VARCHAR(255),
    DrivingLicenseNumber VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE ParkingArea (
    AreaID INT AUTO_INCREMENT PRIMARY KEY,
    AreaName VARCHAR(100) NOT NULL UNIQUE,
    Location VARCHAR(255) NOT NULL,
    TotalSlots INT NOT NULL CHECK (TotalSlots >= 1),
    OperatingHours VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Staff (
    StaffID INT AUTO_INCREMENT PRIMARY KEY,
    AreaID INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Role ENUM('Attendant','Security','Manager') NOT NULL,
    Shift ENUM('Morning','Evening','Night') NOT NULL,
    CONSTRAINT fk_staff_area FOREIGN KEY (AreaID)
        REFERENCES ParkingArea(AreaID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Vehicle (
    VehicleNumber VARCHAR(20) PRIMARY KEY,
    OwnerID INT NOT NULL,
    VehicleType ENUM('Car','Bike','Truck','Other') NOT NULL,
    Color VARCHAR(40),
    Model VARCHAR(50),
    Make VARCHAR(50),
    CONSTRAINT fk_vehicle_owner FOREIGN KEY (OwnerID)
        REFERENCES Owner(OwnerID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE OwnerContact (
    OwnerID INT NOT NULL,
    ContactNumber VARCHAR(20) NOT NULL,
    PRIMARY KEY (OwnerID, ContactNumber),
    CONSTRAINT fk_ownercontact_owner FOREIGN KEY (OwnerID)
        REFERENCES Owner(OwnerID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE StaffContact (
    StaffID INT NOT NULL,
    ContactNumber VARCHAR(20) NOT NULL,
    PRIMARY KEY (StaffID, ContactNumber),
    CONSTRAINT fk_staffcontact_staff FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ParkingSlot (
    AreaID INT NOT NULL,
    SlotNumber VARCHAR(10) NOT NULL,
    SlotType ENUM('Car','Bike','Handicapped','EV') NOT NULL,
    Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',
    PRIMARY KEY (AreaID, SlotNumber),
    CONSTRAINT fk_slot_area FOREIGN KEY (AreaID)
        REFERENCES ParkingArea(AreaID)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Entry (
    EntryID BIGINT AUTO_INCREMENT PRIMARY KEY,
    VehicleNumber VARCHAR(20) NOT NULL,
    AreaID INT NOT NULL,
    SlotNumber VARCHAR(10) NOT NULL,
    StaffID INT NOT NULL,
    EntryTime DATETIME NOT NULL,
    EntryGate VARCHAR(30) NOT NULL,
    TicketNumber VARCHAR(40) NOT NULL UNIQUE,
    CONSTRAINT fk_entry_vehicle FOREIGN KEY (VehicleNumber)
        REFERENCES Vehicle(VehicleNumber)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_entry_slot FOREIGN KEY (AreaID, SlotNumber)
        REFERENCES ParkingSlot(AreaID, SlotNumber)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_entry_staff FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_entry_vehicle_time (VehicleNumber, EntryTime)
) ENGINE=InnoDB;

CREATE TABLE `Exit` (
    ExitID BIGINT AUTO_INCREMENT PRIMARY KEY,
    EntryID BIGINT NOT NULL UNIQUE,
    StaffID INT NOT NULL,
    ExitTime DATETIME NOT NULL,
    ExitGate VARCHAR(30) NOT NULL,
    CONSTRAINT fk_exit_entry FOREIGN KEY (EntryID)
        REFERENCES Entry(EntryID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_exit_staff FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_exit_time (ExitTime)
) ENGINE=InnoDB;

CREATE TABLE Payment (
    PaymentID BIGINT AUTO_INCREMENT PRIMARY KEY,
    ExitID BIGINT NOT NULL UNIQUE,
    StaffID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    PaymentMode ENUM('Cash','Card','UPI') NOT NULL,
    PaymentStatus ENUM('Paid','Pending') NOT NULL DEFAULT 'Pending',
    PaymentTime DATETIME NULL,
    CONSTRAINT fk_payment_exit FOREIGN KEY (ExitID)
        REFERENCES `Exit`(ExitID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_payment_staff FOREIGN KEY (StaffID)
        REFERENCES Staff(StaffID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_payment_status (PaymentStatus)
) ENGINE=InnoDB;

/* Phase 2 - illustrated physical operations */
INSERT INTO Owner (FirstName, LastName, Address, DrivingLicenseNumber)
VALUES ('Aarav', 'Sharma', 'Campus Road', 'DL-TEST-001');

INSERT INTO Vehicle (VehicleNumber, OwnerID, VehicleType, Color, Model, Make)
VALUES ('PB10AB1234', LAST_INSERT_ID(), 'Car', 'White', 'Swift', 'Maruti');

INSERT INTO ParkingArea (AreaName, Location, TotalSlots, OperatingHours)
VALUES ('Zone A', 'Main Gate Basement', 50, '06:00-23:00');
SET @area_id = LAST_INSERT_ID();

INSERT INTO Staff (AreaID, Name, Role, Shift)
VALUES (@area_id, 'Rohan Singh', 'Attendant', 'Morning');
SET @staff_id = LAST_INSERT_ID();

INSERT INTO ParkingSlot (AreaID, SlotNumber, SlotType, Status)
VALUES (@area_id, 'A-01', 'Car', 'Vacant');

INSERT INTO Entry
    (VehicleNumber, AreaID, SlotNumber, StaffID, EntryTime, EntryGate, TicketNumber)
VALUES
    ('PB10AB1234', @area_id, 'A-01', @staff_id, NOW(), 'Gate 1', 'TKT-0001');

UPDATE ParkingSlot
SET Status = 'Occupied'
WHERE AreaID = @area_id AND SlotNumber = 'A-01';

SELECT AreaID, SlotNumber, SlotType, Status
FROM ParkingSlot
WHERE Status = 'Occupied';

/* =======================================================================
   PHASE 3 - NORMALIZED SCHEMA, SAMPLE DATA AND VERIFICATION SQL
   The report presents this as a separate complete script/version.
   ======================================================================= */
CREATE DATABASE IF NOT EXISTS ParkingManagementSystem;
USE ParkingManagementSystem;

CREATE TABLE Owner (
  OwnerID INT AUTO_INCREMENT PRIMARY KEY,
  FirstName VARCHAR(50) NOT NULL,
  LastName VARCHAR(50) NOT NULL,
  Address VARCHAR(255),
  DrivingLicenseNumber VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE ParkingArea (
  AreaID INT AUTO_INCREMENT PRIMARY KEY,
  AreaName VARCHAR(100) NOT NULL UNIQUE,
  Location VARCHAR(255) NOT NULL,
  TotalSlots INT NOT NULL CHECK (TotalSlots >= 1),
  OperatingHours VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Staff (
  StaffID INT AUTO_INCREMENT PRIMARY KEY,
  AreaID INT NOT NULL,
  Name VARCHAR(100) NOT NULL,
  Role ENUM('Attendant','Security','Manager') NOT NULL,
  Shift ENUM('Morning','Evening','Night') NOT NULL,
  CONSTRAINT fk_staff_area FOREIGN KEY (AreaID)
    REFERENCES ParkingArea(AreaID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Vehicle (
  VehicleNumber VARCHAR(20) PRIMARY KEY,
  OwnerID INT NOT NULL,
  VehicleType ENUM('Car','Bike','Truck','Other') NOT NULL,
  Color VARCHAR(40),
  Model VARCHAR(50),
  Make VARCHAR(50),
  CONSTRAINT fk_vehicle_owner FOREIGN KEY (OwnerID)
    REFERENCES Owner(OwnerID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE OwnerContact (
  OwnerID INT NOT NULL,
  ContactNumber VARCHAR(20) NOT NULL,
  PRIMARY KEY (OwnerID, ContactNumber),
  CONSTRAINT fk_ownercontact_owner FOREIGN KEY (OwnerID)
    REFERENCES Owner(OwnerID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE StaffContact (
  StaffID INT NOT NULL,
  ContactNumber VARCHAR(20) NOT NULL,
  PRIMARY KEY (StaffID, ContactNumber),
  CONSTRAINT fk_staffcontact_staff FOREIGN KEY (StaffID)
    REFERENCES Staff(StaffID)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE ParkingSlot (
  AreaID INT NOT NULL,
  SlotNumber VARCHAR(10) NOT NULL,
  SlotType ENUM('Car','Bike','Handicapped','EV') NOT NULL,
  Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',
  PRIMARY KEY (AreaID, SlotNumber),
  CONSTRAINT fk_slot_area FOREIGN KEY (AreaID)
    REFERENCES ParkingArea(AreaID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Entry (
  EntryID BIGINT AUTO_INCREMENT PRIMARY KEY,
  VehicleNumber VARCHAR(20) NOT NULL,
  AreaID INT NOT NULL,
  SlotNumber VARCHAR(10) NOT NULL,
  StaffID INT NOT NULL,
  EntryTime DATETIME NOT NULL,
  EntryGate VARCHAR(30) NOT NULL,
  TicketNumber VARCHAR(40) NOT NULL UNIQUE,
  CONSTRAINT fk_entry_vehicle FOREIGN KEY (VehicleNumber)
    REFERENCES Vehicle(VehicleNumber)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_entry_slot FOREIGN KEY (AreaID, SlotNumber)
    REFERENCES ParkingSlot(AreaID, SlotNumber)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_entry_staff FOREIGN KEY (StaffID)
    REFERENCES Staff(StaffID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_entry_vehicle_time (VehicleNumber, EntryTime)
) ENGINE=InnoDB;

CREATE TABLE `Exit` (
  ExitID BIGINT AUTO_INCREMENT PRIMARY KEY,
  EntryID BIGINT NOT NULL UNIQUE,
  StaffID INT NOT NULL,
  ExitTime DATETIME NOT NULL,
  ExitGate VARCHAR(30) NOT NULL,
  CONSTRAINT fk_exit_entry FOREIGN KEY (EntryID)
    REFERENCES Entry(EntryID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_exit_staff FOREIGN KEY (StaffID)
    REFERENCES Staff(StaffID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_exit_time (ExitTime)
) ENGINE=InnoDB;

CREATE TABLE Payment (
  PaymentID BIGINT AUTO_INCREMENT PRIMARY KEY,
  ExitID BIGINT NOT NULL UNIQUE,
  StaffID INT NOT NULL,
  Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
  PaymentMode ENUM('Cash','Card','UPI') NOT NULL,
  PaymentStatus ENUM('Paid','Pending') NOT NULL DEFAULT 'Pending',
  PaymentTime DATETIME NULL,
  CONSTRAINT fk_payment_exit FOREIGN KEY (ExitID)
    REFERENCES `Exit`(ExitID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_payment_staff FOREIGN KEY (StaffID)
    REFERENCES Staff(StaffID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_payment_status (PaymentStatus)
) ENGINE=InnoDB;

/* Phase 3 - example records */
INSERT INTO Owner (OwnerID, FirstName, LastName, Address, DrivingLicenseNumber) VALUES
(1,'Aarav','Sharma','Campus Road','DL-TEST-001'),
(2,'Meera','Kapoor','Lake View Road','DL-TEST-002');

INSERT INTO ParkingArea (AreaID, AreaName, Location, TotalSlots, OperatingHours) VALUES
(1,'Zone A','Main Gate Basement',50,'06:00-23:00'),
(2,'Zone B','East Wing',30,'06:00-22:00');

INSERT INTO Staff (StaffID, AreaID, Name, Role, Shift) VALUES
(11,1,'Rohan Singh','Attendant','Morning'),
(12,1,'Neha Verma','Security','Evening'),
(13,2,'Kabir Das','Manager','Night');

INSERT INTO Vehicle (VehicleNumber, OwnerID, VehicleType, Color, Model, Make) VALUES
('PB10AB1234',1,'Car','White','Swift','Maruti'),
('HP12CD5678',2,'Bike','Black','Pulsar','Bajaj');

INSERT INTO OwnerContact (OwnerID, ContactNumber) VALUES
(1,'9876500001'),(1,'9876500002'),(2,'9876500003');

INSERT INTO StaffContact (StaffID, ContactNumber) VALUES
(11,'9811100011'),(12,'9811100012'),(13,'9811100013');

INSERT INTO ParkingSlot (AreaID, SlotNumber, SlotType, Status) VALUES
(1,'A-01','Car','Occupied'),(1,'A-02','Bike','Occupied'),(2,'B-01','Car','Vacant');

INSERT INTO Entry
 (EntryID,VehicleNumber,AreaID,SlotNumber,StaffID,EntryTime,EntryGate,TicketNumber) VALUES
(1001,'PB10AB1234',1,'A-01',11,'2026-11-13 09:00:00','Gate 1','TKT-0001'),
(1002,'HP12CD5678',1,'A-02',11,'2026-11-13 09:30:00','Gate 1','TKT-0002');

INSERT INTO `Exit` (ExitID,EntryID,StaffID,ExitTime,ExitGate) VALUES
(2001,1001,12,'2026-11-13 11:00:00','Gate 2'),
(2002,1002,12,'2026-11-13 12:15:00','Gate 2');

INSERT INTO Payment
 (PaymentID,ExitID,StaffID,Amount,PaymentMode,PaymentStatus,PaymentTime) VALUES
(3001,2001,11,60.00,'UPI','Paid','2026-11-13 11:02:00'),
(3002,2002,11,75.00,'Cash','Paid','2026-11-13 12:17:00');

/* Phase 3 - table and data checks */
SHOW TABLES;
SELECT * FROM Owner;
SELECT * FROM Vehicle;
SELECT * FROM ParkingArea;
SELECT * FROM ParkingSlot;
SELECT * FROM Staff;
SELECT * FROM Entry;
SELECT * FROM `Exit`;
SELECT * FROM Payment;
SELECT * FROM OwnerContact;
SELECT * FROM StaffContact;

/* Reconstruct completed visits across normalized relations */
SELECT e.EntryID, e.TicketNumber, v.VehicleNumber,
       CONCAT(o.FirstName,' ',o.LastName) AS OwnerName,
       pa.AreaName, s.SlotNumber,
       e.EntryTime, x.ExitTime,
       TIMESTAMPDIFF(MINUTE,e.EntryTime,x.ExitTime) AS DurationMinutes,
       p.Amount, p.PaymentMode, p.PaymentStatus
FROM Entry e
JOIN Vehicle v ON v.VehicleNumber=e.VehicleNumber
JOIN Owner o ON o.OwnerID=v.OwnerID
JOIN ParkingSlot s ON s.AreaID=e.AreaID AND s.SlotNumber=e.SlotNumber
JOIN ParkingArea pa ON pa.AreaID=s.AreaID
JOIN `Exit` x ON x.EntryID=e.EntryID
JOIN Payment p ON p.ExitID=x.ExitID
ORDER BY e.EntryID;

/* Staff payment counts and totals */
SELECT st.StaffID, st.Name, st.Role,
       COUNT(p.PaymentID) AS PaymentsCollected,
       COALESCE(SUM(p.Amount),0) AS TotalCollected
FROM Staff st
LEFT JOIN Payment p ON p.StaffID=st.StaffID
GROUP BY st.StaffID, st.Name, st.Role;

/* Optional negative tests from the report; run separately and expect errors.
   Examples: duplicate primary/unique value, invalid foreign key,
   negative payment amount, duplicate Payment.ExitID. */
-- INSERT INTO Owner (OwnerID,FirstName,LastName,DrivingLicenseNumber)
-- VALUES (1,'Duplicate','Owner','DL-DUPLICATE');
-- INSERT INTO Vehicle (VehicleNumber,OwnerID,VehicleType)
-- VALUES ('INVALID-VEHICLE',999999,'Car');
-- INSERT INTO Payment (ExitID,StaffID,Amount,PaymentMode)
-- VALUES (2001,11,-10.00,'Cash');

/* =======================================================================
   PHASE 4 - APPLIED STORED PROGRAMS (MySQL 8.0 / InnoDB)
   This is a separate schema version from Phases 2 and 3.
   ======================================================================= */
CREATE DATABASE IF NOT EXISTS ParkingManagement;
USE ParkingManagement;

CREATE TABLE Owner (
    OwnerID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    ContactNumber VARCHAR(20),
    Address VARCHAR(255),
    DrivingLicenseNumber VARCHAR(40) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Vehicle (
    VehicleNumber VARCHAR(20) PRIMARY KEY,
    OwnerID INT NOT NULL,
    VehicleType ENUM('Car','Bike','Truck','Other') NOT NULL,
    Color VARCHAR(30), Model VARCHAR(50), Make VARCHAR(50),
    CONSTRAINT fk_vehicle_owner FOREIGN KEY (OwnerID) REFERENCES Owner(OwnerID)
) ENGINE=InnoDB;

CREATE TABLE ParkingArea (
    AreaID INT PRIMARY KEY,
    AreaName VARCHAR(80) NOT NULL UNIQUE,
    Location VARCHAR(120),
    TotalSlots INT NOT NULL DEFAULT 0,
    OperatingHours VARCHAR(60)
) ENGINE=InnoDB;

CREATE TABLE ParkingSlot (
    AreaID INT NOT NULL,
    SlotNumber VARCHAR(10) NOT NULL,
    SlotType ENUM('Car','Bike','Handicapped','EV') NOT NULL,
    Status ENUM('Occupied','Vacant') NOT NULL DEFAULT 'Vacant',
    HourlyRate DECIMAL(10,2) NOT NULL DEFAULT 50.00,
    PRIMARY KEY (AreaID, SlotNumber),
    CONSTRAINT chk_slot_rate CHECK (HourlyRate >= 0),
    CONSTRAINT fk_slot_area FOREIGN KEY (AreaID) REFERENCES ParkingArea(AreaID)
) ENGINE=InnoDB;

CREATE TABLE Staff (
    StaffID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Role ENUM('Attendant','Security','Manager') NOT NULL,
    Shift ENUM('Morning','Evening','Night') NOT NULL,
    ContactNumber VARCHAR(20),
    AreaID INT NOT NULL,
    CONSTRAINT fk_staff_area FOREIGN KEY (AreaID) REFERENCES ParkingArea(AreaID)
) ENGINE=InnoDB;

CREATE TABLE Entry (
    EntryID BIGINT AUTO_INCREMENT PRIMARY KEY,
    VehicleNumber VARCHAR(20) NOT NULL,
    AreaID INT NOT NULL,
    SlotNumber VARCHAR(10) NOT NULL,
    StaffID INT NOT NULL,
    EntryTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    EntryGate VARCHAR(30) NOT NULL,
    TicketNumber VARCHAR(40) NOT NULL UNIQUE,
    CONSTRAINT fk_entry_vehicle FOREIGN KEY (VehicleNumber)
        REFERENCES Vehicle(VehicleNumber),
    CONSTRAINT fk_entry_slot FOREIGN KEY (AreaID, SlotNumber)
        REFERENCES ParkingSlot(AreaID, SlotNumber),
    CONSTRAINT fk_entry_staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
) ENGINE=InnoDB;

CREATE TABLE ExitRecord (
    ExitID BIGINT AUTO_INCREMENT PRIMARY KEY,
    EntryID BIGINT NOT NULL UNIQUE,
    StaffID INT NOT NULL,
    ExitTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ExitGate VARCHAR(30) NOT NULL,
    CONSTRAINT fk_exit_entry FOREIGN KEY (EntryID) REFERENCES Entry(EntryID),
    CONSTRAINT fk_exit_staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
) ENGINE=InnoDB;

CREATE TABLE Payment (
    PaymentID BIGINT AUTO_INCREMENT PRIMARY KEY,
    ExitID BIGINT NOT NULL UNIQUE,
    StaffID INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMode ENUM('Cash','Card','UPI') NOT NULL,
    PaymentStatus ENUM('Paid','Pending') NOT NULL DEFAULT 'Pending',
    PaymentTime DATETIME,
    CONSTRAINT chk_payment_amount CHECK (Amount >= 0),
    CONSTRAINT fk_payment_exit FOREIGN KEY (ExitID) REFERENCES ExitRecord(ExitID),
    CONSTRAINT fk_payment_staff FOREIGN KEY (StaffID) REFERENCES Staff(StaffID)
) ENGINE=InnoDB;

/* Phase 4 - optional demonstration data (insert only into a fresh Phase 4 DB) */
INSERT INTO Owner VALUES
(1,'Aarav','Sharma','9876500001','Sector 10','DL-1001'),
(2,'Riya','Das','9876500002','Sector 12','DL-1002');
INSERT INTO Vehicle VALUES
('AS01AB1234',1,'Car','White','Swift','Maruti'),
('AS01CD5678',2,'Bike','Black','Pulsar','Bajaj');
INSERT INTO ParkingArea VALUES (1,'Main Block','North Gate',3,'06:00-23:00');
INSERT INTO ParkingSlot (AreaID,SlotNumber,SlotType,Status,HourlyRate) VALUES
(1,'C1','Car','Vacant',40.00),
(1,'C2','EV','Vacant',60.00),
(1,'B1','Bike','Vacant',20.00);
INSERT INTO Staff VALUES
(101,'Amit Kumar','Attendant','Morning','9876511111',1),
(102,'Neha Roy','Security','Morning','9876522222',1);

/* Functions must exist before the procedure that calls fn_calculate_parking_fee. */
DELIMITER //

/* Phase 4 program 1: area-wise slot occupancy cursor procedure */
CREATE PROCEDURE sp_area_occupancy_report(IN p_area_id INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_slot VARCHAR(10);
    DECLARE v_type VARCHAR(20);
    DECLARE v_status VARCHAR(20);
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_vacant INT DEFAULT 0;
    DECLARE v_occupied INT DEFAULT 0;
    DECLARE v_details TEXT DEFAULT '';
    DECLARE cur_slots CURSOR FOR
        SELECT SlotNumber, SlotType, Status
        FROM ParkingSlot
        WHERE AreaID = p_area_id
        ORDER BY SlotNumber;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_slots;
    slot_loop: LOOP
        FETCH cur_slots INTO v_slot, v_type, v_status;
        IF v_done = 1 THEN LEAVE slot_loop; END IF;
        SET v_total = v_total + 1;
        IF v_status = 'Vacant' THEN
            SET v_vacant = v_vacant + 1;
        ELSEIF v_status = 'Occupied' THEN
            SET v_occupied = v_occupied + 1;
        END IF;
        SET v_details = CONCAT(v_details,
            IF(v_details = '', '', ' | '),
            v_slot, ' (', v_type, '): ', v_status);
    END LOOP;
    CLOSE cur_slots;
    SELECT p_area_id AS AreaID, v_total AS TotalSlots,
           v_vacant AS VacantSlots, v_occupied AS OccupiedSlots,
           v_details AS SlotWiseDetails;
END//

/* Phase 4 program 2: report open visits in an area */
CREATE PROCEDURE sp_open_visit_report(IN p_area_id INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_entry_id BIGINT;
    DECLARE v_vehicle VARCHAR(20);
    DECLARE v_slot VARCHAR(10);
    DECLARE v_entry_time DATETIME;
    DECLARE v_minutes BIGINT;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_details TEXT DEFAULT '';
    DECLARE cur_open_visits CURSOR FOR
        SELECT e.EntryID, e.VehicleNumber, e.SlotNumber, e.EntryTime
        FROM Entry e
        LEFT JOIN ExitRecord x ON x.EntryID = e.EntryID
        WHERE e.AreaID = p_area_id AND x.ExitID IS NULL
        ORDER BY e.EntryTime;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur_open_visits;
    visit_loop: LOOP
        FETCH cur_open_visits INTO v_entry_id, v_vehicle, v_slot, v_entry_time;
        IF v_done = 1 THEN LEAVE visit_loop; END IF;
        SET v_minutes = TIMESTAMPDIFF(MINUTE, v_entry_time, NOW());
        SET v_count = v_count + 1;
        SET v_details = CONCAT(v_details,
            IF(v_details = '', '', ' | '),
            'Entry ', v_entry_id, ', Vehicle ', v_vehicle,
            ', Slot ', v_slot, ', Parked ', v_minutes, ' min');
    END LOOP;
    CLOSE cur_open_visits;
    SELECT p_area_id AS AreaID, v_count AS OpenVisitCount,
           v_details AS OpenVisitDetails;
END//

/* Phase 4 function 1: duration for a completed visit */
CREATE FUNCTION fn_parking_duration_minutes(p_entry_id BIGINT)
RETURNS BIGINT
READS SQL DATA
BEGIN
    DECLARE v_minutes BIGINT DEFAULT NULL;
    DECLARE v_found INT DEFAULT 1;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    SELECT TIMESTAMPDIFF(MINUTE, e.EntryTime, x.ExitTime)
      INTO v_minutes
      FROM Entry e JOIN ExitRecord x ON x.EntryID = e.EntryID
     WHERE e.EntryID = p_entry_id;
    IF v_found = 0 OR v_minutes IS NULL OR v_minutes < 0 THEN
        RETURN NULL;
    END IF;
    RETURN v_minutes;
END//

/* Phase 4 function 2: sample started-hour parking fee rule */
CREATE FUNCTION fn_calculate_parking_fee(p_entry_id BIGINT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_fee DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_found INT DEFAULT 1;
    DECLARE v_minutes BIGINT DEFAULT NULL;
    DECLARE v_rate DECIMAL(10,2) DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
    SELECT TIMESTAMPDIFF(MINUTE, e.EntryTime, x.ExitTime), ps.HourlyRate
      INTO v_minutes, v_rate
      FROM Entry e
      JOIN ExitRecord x ON x.EntryID = e.EntryID
      JOIN ParkingSlot ps ON ps.AreaID = e.AreaID
                        AND ps.SlotNumber = e.SlotNumber
     WHERE e.EntryID = p_entry_id;
    IF v_found = 0 OR v_minutes IS NULL OR v_rate IS NULL OR v_minutes < 0 THEN
        RETURN NULL;
    END IF;
    IF v_minutes = 0 THEN
        SET v_fee = 0.00;
    ELSE
        SET v_fee = CEIL(v_minutes / 60.0) * v_rate;
    END IF;
    RETURN v_fee;
END//

/* Phase 4 program 3: register vehicle and allot compatible vacant slot */
CREATE PROCEDURE sp_register_vehicle_entry(
    IN p_vehicle_number VARCHAR(20),
    IN p_area_id INT,
    IN p_staff_id INT,
    IN p_entry_gate VARCHAR(30),
    OUT p_entry_id BIGINT,
    OUT p_slot_number VARCHAR(10)
)
BEGIN
    DECLARE v_vehicle_type VARCHAR(20);
    DECLARE v_open_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No compatible vacant slot or vehicle record found';
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_entry_id = NULL;
    SET p_slot_number = NULL;
    START TRANSACTION;
    SELECT VehicleType INTO v_vehicle_type
      FROM Vehicle WHERE VehicleNumber = p_vehicle_number;
    SELECT COUNT(*) INTO v_open_count
      FROM Entry e LEFT JOIN ExitRecord x ON x.EntryID = e.EntryID
     WHERE e.VehicleNumber = p_vehicle_number AND x.ExitID IS NULL;
    IF v_open_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vehicle already has an open parking visit';
    END IF;
    SELECT ps.SlotNumber INTO p_slot_number
      FROM ParkingSlot ps
     WHERE ps.AreaID = p_area_id AND ps.Status = 'Vacant'
       AND ((v_vehicle_type = 'Car' AND ps.SlotType IN ('Car','EV','Handicapped'))
         OR (v_vehicle_type = 'Bike' AND ps.SlotType = 'Bike'))
     ORDER BY ps.SlotNumber
     LIMIT 1 FOR UPDATE;
    INSERT INTO Entry
        (VehicleNumber, AreaID, SlotNumber, StaffID, EntryTime, EntryGate, TicketNumber)
    VALUES
        (p_vehicle_number, p_area_id, p_slot_number, p_staff_id,
         NOW(), p_entry_gate, CONCAT('TKT-', REPLACE(UUID(), '-', '')));
    SET p_entry_id = LAST_INSERT_ID();
    COMMIT;
END//

/* Phase 4 program 4: create exit and payment atomically */
CREATE PROCEDURE sp_close_visit_and_collect_payment(
    IN p_entry_id BIGINT,
    IN p_staff_id INT,
    IN p_exit_gate VARCHAR(30),
    IN p_payment_mode VARCHAR(10),
    OUT p_payment_id BIGINT,
    OUT p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_exit_id BIGINT;
    DECLARE v_open_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    SET p_payment_id = NULL;
    SET p_amount = NULL;
    IF p_payment_mode NOT IN ('Cash','Card','UPI') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid payment mode. Use Cash, Card or UPI';
    END IF;
    START TRANSACTION;
    SELECT COUNT(*) INTO v_open_count
      FROM Entry e LEFT JOIN ExitRecord x ON x.EntryID = e.EntryID
     WHERE e.EntryID = p_entry_id AND x.ExitID IS NULL;
    IF v_open_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entry not found or visit is already closed';
    END IF;
    INSERT INTO ExitRecord (EntryID, StaffID, ExitTime, ExitGate)
    VALUES (p_entry_id, p_staff_id, NOW(), p_exit_gate);
    SET v_exit_id = LAST_INSERT_ID();
    SET p_amount = fn_calculate_parking_fee(p_entry_id);
    IF p_amount IS NULL OR p_amount < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unable to calculate a valid parking fee';
    END IF;
    INSERT INTO Payment
        (ExitID, StaffID, Amount, PaymentMode, PaymentStatus, PaymentTime)
    VALUES (v_exit_id, p_staff_id, p_amount, p_payment_mode, 'Paid', NOW());
    SET p_payment_id = LAST_INSERT_ID();
    COMMIT;
END//

/* Phase 4 trigger pair 1: validate Entry and occupy slot */
CREATE TRIGGER trg_before_entry_validate
BEFORE INSERT ON Entry
FOR EACH ROW
BEGIN
    DECLARE v_slot_count INT DEFAULT 0;
    DECLARE v_open_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_slot_count
      FROM ParkingSlot
     WHERE AreaID = NEW.AreaID AND SlotNumber = NEW.SlotNumber
       AND Status = 'Vacant';
    IF v_slot_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Selected parking slot does not exist or is not vacant';
    END IF;
    SELECT COUNT(*) INTO v_open_count
      FROM Entry e LEFT JOIN ExitRecord x ON x.EntryID = e.EntryID
     WHERE e.VehicleNumber = NEW.VehicleNumber AND x.ExitID IS NULL;
    IF v_open_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vehicle already has an active parking entry';
    END IF;
END//

CREATE TRIGGER trg_after_entry_occupy_slot
AFTER INSERT ON Entry
FOR EACH ROW
BEGIN
    UPDATE ParkingSlot SET Status = 'Occupied'
     WHERE AreaID = NEW.AreaID AND SlotNumber = NEW.SlotNumber;
END//

/* Phase 4 trigger pair 2: validate Exit and release slot */
CREATE TRIGGER trg_before_exit_validate
BEFORE INSERT ON ExitRecord
FOR EACH ROW
BEGIN
    DECLARE v_entry_time DATETIME;
    DECLARE v_entry_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_entry_count FROM Entry WHERE EntryID = NEW.EntryID;
    IF v_entry_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exit must reference an existing entry';
    END IF;
    SELECT EntryTime INTO v_entry_time FROM Entry WHERE EntryID = NEW.EntryID;
    IF NEW.ExitTime IS NULL THEN SET NEW.ExitTime = NOW(); END IF;
    IF NEW.ExitTime <= v_entry_time THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exit time must be later than entry time';
    END IF;
END//

CREATE TRIGGER trg_after_exit_release_slot
AFTER INSERT ON ExitRecord
FOR EACH ROW
BEGIN
    UPDATE ParkingSlot ps
    JOIN Entry e ON e.AreaID = ps.AreaID AND e.SlotNumber = ps.SlotNumber
       SET ps.Status = 'Vacant'
     WHERE e.EntryID = NEW.EntryID;
END//

DELIMITER ;

/* Phase 4 calls/examples - run individually after setup and program creation.
CALL sp_area_occupancy_report(1);
CALL sp_open_visit_report(1);
CALL sp_register_vehicle_entry('AS01AB1234',1,101,'North Gate',@entry_id,@slot_no);
SELECT @entry_id AS NewEntryID, @slot_no AS AllottedSlot;
SELECT fn_parking_duration_minutes(1) AS DurationMinutes;
SELECT fn_calculate_parking_fee(1) AS ParkingFee;
CALL sp_close_visit_and_collect_payment(1,101,'North Gate','UPI',@payment_id,@amount);
SELECT @payment_id AS PaymentID, @amount AS AmountPaid;
*/
