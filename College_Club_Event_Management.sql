CREATE DATABASE IF NOT EXISTS college_club_event_management;
USE college_club_event_management;

CREATE TABLE IF NOT EXISTS Student (
    StudentID VARCHAR(20) PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    Department VARCHAR(80) NOT NULL,
    Semester SMALLINT NOT NULL CHECK (Semester BETWEEN 1 AND 12),
    EnrollmentYear SMALLINT NOT NULL CHECK (EnrollmentYear >= 2000)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Club (
    ClubID VARCHAR(20) PRIMARY KEY,
    ClubName VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    Category VARCHAR(60) NOT NULL,
    FoundedDate DATE,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CHECK (Status IN ('Active','Suspended','Inactive'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Venue (
    VenueID VARCHAR(20) PRIMARY KEY,
    VenueName VARCHAR(100) NOT NULL,
    Building VARCHAR(80) NOT NULL,
    RoomNo VARCHAR(20) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    VenueStatus VARCHAR(20) NOT NULL DEFAULT 'Available',
    UNIQUE (Building, RoomNo),
    CHECK (VenueStatus IN ('Available','Unavailable','Maintenance'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Sponsor (
    SponsorID VARCHAR(20) PRIMARY KEY,
    SponsorName VARCHAR(120) NOT NULL,
    ContactPerson VARCHAR(100),
    Email VARCHAR(120),
    Phone VARCHAR(20),
    SponsorType VARCHAR(30) NOT NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CHECK (SponsorType IN ('Organisation','Individual')),
    CHECK (Status IN ('Active','Inactive'))
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ClubMembership (
    MembershipID VARCHAR(20) PRIMARY KEY,
    StudentID VARCHAR(20) NOT NULL,
    ClubID VARCHAR(20) NOT NULL,
    JoinDate DATE NOT NULL,
    EndDate DATE,
    MembershipStatus VARCHAR(20) NOT NULL DEFAULT 'Active',
    UNIQUE (StudentID, ClubID, JoinDate),
    CHECK (MembershipStatus IN ('Active','Inactive','Suspended')),
    CHECK (EndDate IS NULL OR EndDate >= JoinDate),
    CONSTRAINT fk_membership_student FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    CONSTRAINT fk_membership_club FOREIGN KEY (ClubID) REFERENCES Club(ClubID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ClubRole (
    RoleID VARCHAR(20) PRIMARY KEY,
    ClubID VARCHAR(20) NOT NULL,
    RoleName VARCHAR(60) NOT NULL,
    Description TEXT,
    IsLeadershipRole BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (ClubID, RoleName),
    CONSTRAINT fk_role_club FOREIGN KEY (ClubID) REFERENCES Club(ClubID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS RoleAssignment (
    RoleAssignmentID VARCHAR(20) PRIMARY KEY,
    MembershipID VARCHAR(20) NOT NULL,
    RoleID VARCHAR(20) NOT NULL,
    AssignedAt DATE NOT NULL,
    EndDate DATE,
    UNIQUE (MembershipID, RoleID, AssignedAt),
    CHECK (EndDate IS NULL OR EndDate >= AssignedAt),
    CONSTRAINT fk_assignment_membership FOREIGN KEY (MembershipID) REFERENCES ClubMembership(MembershipID),
    CONSTRAINT fk_assignment_role FOREIGN KEY (RoleID) REFERENCES ClubRole(RoleID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Event (
    EventID VARCHAR(20) PRIMARY KEY,
    ClubID VARCHAR(20) NOT NULL,
    VenueID VARCHAR(20) NOT NULL,
    Title VARCHAR(150) NOT NULL,
    Description TEXT,
    StartDateTime DATETIME NOT NULL,
    EndDateTime DATETIME NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0),
    EventStatus VARCHAR(25) NOT NULL DEFAULT 'Draft',
    RegistrationDeadline DATETIME NOT NULL,
    CHECK (EventStatus IN ('Draft','PendingApproval','Approved','Completed','Cancelled')),
    CHECK (EndDateTime > StartDateTime),
    CHECK (RegistrationDeadline <= StartDateTime),
    CONSTRAINT fk_event_club FOREIGN KEY (ClubID) REFERENCES Club(ClubID),
    CONSTRAINT fk_event_venue FOREIGN KEY (VenueID) REFERENCES Venue(VenueID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS EventRegistration (
    RegistrationID VARCHAR(64) PRIMARY KEY,
    StudentID VARCHAR(20) NOT NULL,
    EventID VARCHAR(20) NOT NULL,
    RegistrationDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    RegistrationStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',
    CancellationDate DATETIME,
    UNIQUE (StudentID, EventID),
    CHECK (RegistrationStatus IN ('Pending','Confirmed','Waitlisted','Cancelled','Rejected')),
    CHECK (CancellationDate IS NULL OR CancellationDate >= RegistrationDate),
    CONSTRAINT fk_registration_student FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    CONSTRAINT fk_registration_event FOREIGN KEY (EventID) REFERENCES Event(EventID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Attendance (
    AttendanceID VARCHAR(64) PRIMARY KEY,
    RegistrationID VARCHAR(64) NOT NULL UNIQUE,
    CheckInTime DATETIME,
    AttendanceStatus VARCHAR(20) NOT NULL DEFAULT 'Present',
    CHECK (AttendanceStatus IN ('Present','Absent','Late','Excused')),
    CONSTRAINT fk_attendance_registration FOREIGN KEY (RegistrationID) REFERENCES EventRegistration(RegistrationID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Sponsorship (
    SponsorshipID VARCHAR(20) PRIMARY KEY,
    SponsorID VARCHAR(20) NOT NULL,
    EventID VARCHAR(20) NOT NULL,
    ContributionType VARCHAR(60) NOT NULL,
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount >= 0),
    ContributionDate DATE NOT NULL,
    SponsorshipStatus VARCHAR(20) NOT NULL DEFAULT 'Committed',
    CHECK (SponsorshipStatus IN ('Proposed','Committed','Received','Withdrawn')),
    CONSTRAINT fk_sponsorship_sponsor FOREIGN KEY (SponsorID) REFERENCES Sponsor(SponsorID),
    CONSTRAINT fk_sponsorship_event FOREIGN KEY (EventID) REFERENCES Event(EventID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS EventFeedback (
    FeedbackID VARCHAR(20) PRIMARY KEY,
    RegistrationID VARCHAR(64) NOT NULL UNIQUE,
    Rating SMALLINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comments TEXT,
    SubmittedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_feedback_registration FOREIGN KEY (RegistrationID) REFERENCES EventRegistration(RegistrationID)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS RegistrationAudit (
    AuditID BIGINT AUTO_INCREMENT PRIMARY KEY,
    RegistrationID VARCHAR(64) NOT NULL,
    StudentID VARCHAR(20) NOT NULL,
    EventID VARCHAR(20) NOT NULL,
    ActionType VARCHAR(30) NOT NULL,
    ActionTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Details VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS EventRegistrationReport (
    ReportID BIGINT AUTO_INCREMENT PRIMARY KEY,
    EventID VARCHAR(20) NOT NULL,
    RegistrationID VARCHAR(64) NOT NULL,
    StudentID VARCHAR(20) NOT NULL,
    StudentName VARCHAR(100) NOT NULL,
    RegistrationStatus VARCHAR(20) NOT NULL,
    GeneratedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS ClubMembershipReport (
    ReportID BIGINT AUTO_INCREMENT PRIMARY KEY,
    ClubID VARCHAR(20) NOT NULL,
    ClubName VARCHAR(100) NOT NULL,
    MembershipID VARCHAR(20) NOT NULL,
    StudentID VARCHAR(20) NOT NULL,
    StudentName VARCHAR(100) NOT NULL,
    JoinDate DATE NOT NULL,
    GeneratedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO Student VALUES
('STU001','Aarav Sharma','aarav@example.edu','9876500001','CSE',3,2025),
('STU002','Meera Verma','meera@example.edu','9876500002','ECE',3,2025),
('STU003','Kabir Singh','kabir@example.edu','9876500003','CSE',5,2024)
ON DUPLICATE KEY UPDATE Name=VALUES(Name), Department=VALUES(Department);

INSERT INTO Club VALUES
('CLB001','Tech Forum','Technology club','Technical','2022-08-15','Active'),
('CLB002','Cultural Society','Cultural club','Cultural','2021-07-10','Active')
ON DUPLICATE KEY UPDATE Description=VALUES(Description), Status=VALUES(Status);

INSERT INTO Venue VALUES
('VEN001','Seminar Hall','Academic Block','A101',200,'Available'),
('VEN002','Open Auditorium','Main Block','G01',500,'Available')
ON DUPLICATE KEY UPDATE Capacity=VALUES(Capacity), VenueStatus=VALUES(VenueStatus);

INSERT INTO Sponsor VALUES
('SPN001','Innovate Labs','Riya Mehta','contact@innovate.example','9876511111','Organisation','Active'),
('SPN002','Arjun Malhotra','Arjun Malhotra','arjun@example.com','9876522222','Individual','Active')
ON DUPLICATE KEY UPDATE SponsorName=VALUES(SponsorName), Status=VALUES(Status);

INSERT INTO ClubMembership VALUES
('MEM001','STU001','CLB001','2025-08-01',NULL,'Active'),
('MEM002','STU002','CLB001','2025-08-05',NULL,'Active'),
('MEM003','STU003','CLB002','2024-08-01',NULL,'Active')
ON DUPLICATE KEY UPDATE MembershipStatus=VALUES(MembershipStatus);

INSERT INTO ClubRole VALUES
('ROL001','CLB001','President','Leads club',TRUE),
('ROL002','CLB001','Technical Lead','Coordinates technical work',TRUE),
('ROL003','CLB002','Coordinator','Coordinates activities',TRUE)
ON DUPLICATE KEY UPDATE Description=VALUES(Description);

INSERT INTO RoleAssignment VALUES
('RAS001','MEM001','ROL001','2026-01-10',NULL),
('RAS002','MEM002','ROL002','2026-01-10',NULL),
('RAS003','MEM003','ROL003','2026-01-10',NULL)
ON DUPLICATE KEY UPDATE EndDate=VALUES(EndDate);

INSERT INTO Event VALUES
('EVT001','CLB001','VEN001','AI Workshop','Introductory AI workshop','2027-02-10 10:00:00','2027-02-10 13:00:00',120,'Approved','2027-02-09 18:00:00'),
('EVT002','CLB002','VEN002','Cultural Evening','Annual cultural programme','2027-02-15 17:00:00','2027-02-15 21:00:00',400,'Approved','2027-02-14 18:00:00')
ON DUPLICATE KEY UPDATE Title=VALUES(Title), Capacity=VALUES(Capacity), RegistrationDeadline=VALUES(RegistrationDeadline);

INSERT INTO EventRegistration (RegistrationID,StudentID,EventID,RegistrationDate,RegistrationStatus,CancellationDate) VALUES
('REG001','STU001','EVT001','2027-01-10 10:00:00','Confirmed',NULL),
('REG002','STU002','EVT001','2027-01-10 10:30:00','Confirmed',NULL),
('REG003','STU003','EVT002','2027-01-11 11:00:00','Confirmed',NULL)
ON DUPLICATE KEY UPDATE RegistrationStatus=VALUES(RegistrationStatus);

INSERT INTO Attendance VALUES
('ATT001','REG001','2027-02-10 09:55:00','Present'),
('ATT002','REG002','2027-02-10 10:08:00','Late')
ON DUPLICATE KEY UPDATE AttendanceStatus=VALUES(AttendanceStatus);

INSERT INTO Sponsorship VALUES
('SPS001','SPN001','EVT001','Financial',25000,'2027-01-01','Committed'),
('SPS002','SPN002','EVT002','Equipment',10000,'2027-01-02','Received')
ON DUPLICATE KEY UPDATE Amount=VALUES(Amount), SponsorshipStatus=VALUES(SponsorshipStatus);

INSERT INTO EventFeedback VALUES
('FDB001','REG001',5,'Very informative workshop','2027-02-10 14:00:00'),
('FDB002','REG003',4,'Well organised event','2027-02-15 22:00:00')
ON DUPLICATE KEY UPDATE Rating=VALUES(Rating), Comments=VALUES(Comments);

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_generate_event_registrant_report$$
CREATE PROCEDURE sp_generate_event_registrant_report(IN p_event_id VARCHAR(20), OUT p_rows INT)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_reg VARCHAR(64);
    DECLARE v_sid VARCHAR(20);
    DECLARE v_name VARCHAR(100);
    DECLARE v_status VARCHAR(20);
    DECLARE cur CURSOR FOR
        SELECT er.RegistrationID, er.StudentID, s.Name, er.RegistrationStatus
        FROM EventRegistration er
        JOIN Student s ON s.StudentID = er.StudentID
        WHERE er.EventID = p_event_id
        ORDER BY er.RegistrationDate;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_rows = 0;
    START TRANSACTION;
    DELETE FROM EventRegistrationReport WHERE EventID = p_event_id;
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_reg, v_sid, v_name, v_status;
        IF v_done THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO EventRegistrationReport
            (EventID, RegistrationID, StudentID, StudentName, RegistrationStatus)
        VALUES
            (p_event_id, v_reg, v_sid, v_name, v_status);
        SET p_rows = p_rows + 1;
    END LOOP;
    CLOSE cur;
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_generate_club_member_directory$$
CREATE PROCEDURE sp_generate_club_member_directory(IN p_club_id VARCHAR(20), OUT p_rows INT)
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_mid VARCHAR(20);
    DECLARE v_sid VARCHAR(20);
    DECLARE v_name VARCHAR(100);
    DECLARE v_club VARCHAR(100);
    DECLARE v_join DATE;
    DECLARE cur CURSOR FOR
        SELECT cm.MembershipID, cm.StudentID, s.Name, c.ClubName, cm.JoinDate
        FROM ClubMembership cm
        JOIN Student s ON s.StudentID = cm.StudentID
        JOIN Club c ON c.ClubID = cm.ClubID
        WHERE cm.ClubID = p_club_id AND cm.MembershipStatus = 'Active'
        ORDER BY cm.JoinDate, s.Name;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_rows = 0;
    START TRANSACTION;
    DELETE FROM ClubMembershipReport WHERE ClubID = p_club_id;
    OPEN cur;
    member_loop: LOOP
        FETCH cur INTO v_mid, v_sid, v_name, v_club, v_join;
        IF v_done THEN
            LEAVE member_loop;
        END IF;
        INSERT INTO ClubMembershipReport
            (ClubID, ClubName, MembershipID, StudentID, StudentName, JoinDate)
        VALUES
            (p_club_id, v_club, v_mid, v_sid, v_name, v_join);
        SET p_rows = p_rows + 1;
    END LOOP;
    CLOSE cur;
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_register_student_for_event$$
CREATE PROCEDURE sp_register_student_for_event(
    IN p_student_id VARCHAR(20),
    IN p_event_id VARCHAR(20),
    OUT p_registration_id VARCHAR(64),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_registration_id = NULL;
        SET p_message = 'Registration failed; inspect the SQL error above';
        RESIGNAL;
    END;

    SET p_registration_id = NULL;
    SET p_message = NULL;
    START TRANSACTION;

    SELECT COUNT(*) INTO v_count FROM Student WHERE StudentID = p_student_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count FROM Event WHERE EventID = p_event_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM EventRegistration
    WHERE StudentID = p_student_id AND EventID = p_event_id;
    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student already registered for this event';
    END IF;

    SET p_registration_id = CONCAT('REG', REPLACE(UUID(), '-', ''));
    INSERT INTO EventRegistration
        (RegistrationID, StudentID, EventID, RegistrationDate, RegistrationStatus)
    VALUES
        (p_registration_id, p_student_id, p_event_id, NOW(), 'Confirmed');

    SET p_message = 'Registration created';
    COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_record_event_attendance$$
CREATE PROCEDURE sp_record_event_attendance(
    IN p_registration_id VARCHAR(64),
    IN p_status VARCHAR(20),
    IN p_checkin DATETIME,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Attendance operation failed; inspect the SQL error above';
        RESIGNAL;
    END;

    SET p_message = NULL;
    START TRANSACTION;

    IF p_status IS NULL OR p_status NOT IN ('Present','Absent','Late','Excused') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid attendance status';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM EventRegistration
    WHERE RegistrationID = p_registration_id;
    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registration does not exist';
    END IF;

    INSERT INTO Attendance (AttendanceID, RegistrationID, CheckInTime, AttendanceStatus)
    VALUES (CONCAT('ATT', REPLACE(UUID(), '-', '')), p_registration_id, p_checkin, p_status)
    ON DUPLICATE KEY UPDATE
        CheckInTime = VALUES(CheckInTime),
        AttendanceStatus = VALUES(AttendanceStatus);

    SET p_message = 'Attendance saved';
    COMMIT;
END$$

DROP FUNCTION IF EXISTS fn_event_available_seats$$
CREATE FUNCTION fn_event_available_seats(p_event_id VARCHAR(20))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_capacity INT DEFAULT NULL;
    DECLARE v_taken INT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_capacity = NULL;

    SELECT Capacity INTO v_capacity
    FROM Event
    WHERE EventID = p_event_id;

    IF v_capacity IS NULL THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_taken
    FROM EventRegistration
    WHERE EventID = p_event_id
      AND RegistrationStatus IN ('Pending','Confirmed');

    RETURN GREATEST(v_capacity - v_taken, 0);
END$$

DROP FUNCTION IF EXISTS fn_student_active_club_count$$
CREATE FUNCTION fn_student_active_club_count(p_student_id VARCHAR(20))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    IF p_student_id IS NULL THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM ClubMembership
    WHERE StudentID = p_student_id
      AND MembershipStatus = 'Active';

    RETURN v_count;
END$$

DROP TRIGGER IF EXISTS trg_validate_event_registration$$
CREATE TRIGGER trg_validate_event_registration
BEFORE INSERT ON EventRegistration
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT DEFAULT NULL;
    DECLARE v_deadline DATETIME DEFAULT NULL;
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_missing BOOLEAN DEFAULT FALSE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = TRUE;

    SELECT Capacity, RegistrationDeadline
    INTO v_capacity, v_deadline
    FROM Event
    WHERE EventID = NEW.EventID;

    IF v_missing OR v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event does not exist';
    END IF;

    IF NOW() > v_deadline THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registration deadline has passed';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM EventRegistration
    WHERE EventID = NEW.EventID
      AND RegistrationStatus IN ('Pending','Confirmed');

    IF v_count >= v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Event capacity is full';
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_audit_event_registration$$
CREATE TRIGGER trg_audit_event_registration
AFTER INSERT ON EventRegistration
FOR EACH ROW
BEGIN
    INSERT INTO RegistrationAudit
        (RegistrationID, StudentID, EventID, ActionType, Details)
    VALUES
        (NEW.RegistrationID, NEW.StudentID, NEW.EventID,
         'REGISTRATION_CREATED', 'New event registration inserted');
END$$

DELIMITER ;

SHOW TABLES;

SELECT 'Student' AS TableName, COUNT(*) AS RowCount FROM Student
UNION ALL SELECT 'Club', COUNT(*) FROM Club
UNION ALL SELECT 'Venue', COUNT(*) FROM Venue
UNION ALL SELECT 'ClubMembership', COUNT(*) FROM ClubMembership
UNION ALL SELECT 'ClubRole', COUNT(*) FROM ClubRole
UNION ALL SELECT 'RoleAssignment', COUNT(*) FROM RoleAssignment
UNION ALL SELECT 'Event', COUNT(*) FROM Event
UNION ALL SELECT 'EventRegistration', COUNT(*) FROM EventRegistration
UNION ALL SELECT 'Attendance', COUNT(*) FROM Attendance
UNION ALL SELECT 'Sponsor', COUNT(*) FROM Sponsor
UNION ALL SELECT 'Sponsorship', COUNT(*) FROM Sponsorship
UNION ALL SELECT 'EventFeedback', COUNT(*) FROM EventFeedback;

SELECT s.Name, c.ClubName, cm.MembershipStatus
FROM Student s
JOIN ClubMembership cm ON cm.StudentID = s.StudentID
JOIN Club c ON c.ClubID = cm.ClubID;

SELECT e.Title, c.ClubName, v.VenueName
FROM Event e
JOIN Club c ON c.ClubID = e.ClubID
JOIN Venue v ON v.VenueID = e.VenueID;

SELECT er.RegistrationID, s.Name, e.Title, er.RegistrationStatus,
       a.AttendanceStatus, f.Rating
FROM EventRegistration er
JOIN Student s ON s.StudentID = er.StudentID
JOIN Event e ON e.EventID = er.EventID
LEFT JOIN Attendance a ON a.RegistrationID = er.RegistrationID
LEFT JOIN EventFeedback f ON f.RegistrationID = er.RegistrationID;

SELECT sp.SponsorName, e.Title, sx.ContributionType, sx.Amount
FROM Sponsorship sx
JOIN Sponsor sp ON sp.SponsorID = sx.SponsorID
JOIN Event e ON e.EventID = sx.EventID;

SELECT cm.MembershipID, s.Name, c.ClubName, cr.RoleName
FROM RoleAssignment ra
JOIN ClubMembership cm ON cm.MembershipID = ra.MembershipID
JOIN Student s ON s.StudentID = cm.StudentID
JOIN Club c ON c.ClubID = cm.ClubID
JOIN ClubRole cr ON cr.RoleID = ra.RoleID;

CALL sp_generate_event_registrant_report('EVT001', @event_rows);
SELECT @event_rows AS RegistrantsProcessed;
SELECT * FROM EventRegistrationReport WHERE EventID = 'EVT001';

CALL sp_generate_club_member_directory('CLB001', @member_rows);
SELECT @member_rows AS ActiveMembersProcessed;
SELECT * FROM ClubMembershipReport WHERE ClubID = 'CLB001';

CALL sp_register_student_for_event('STU003', 'EVT001', @new_reg_id, @reg_message);
SELECT @new_reg_id AS NewRegistrationID, @reg_message AS ResultMessage;
DELETE FROM EventRegistration WHERE RegistrationID = @new_reg_id;

CALL sp_record_event_attendance('REG001', 'Present', NOW(), @attendance_message);
SELECT @attendance_message AS AttendanceResult;

SELECT fn_event_available_seats('EVT001') AS AvailableSeats;
SELECT fn_student_active_club_count('STU001') AS ActiveClubCount;
SELECT fn_event_available_seats('UNKNOWN') AS UnknownEventResult;

SELECT * FROM RegistrationAudit ORDER BY AuditID DESC;
