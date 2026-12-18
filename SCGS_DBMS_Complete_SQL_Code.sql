-- Student Career Guidance & Skill Management System (SCGS)
-- Consolidated SQL extracted from the combined DBMS Phase 1-4 report.
-- Target: MySQL 8.0+
-- Execute the sections in order.

-- ============================================================
-- PHASE 3: DATABASE INITIALIZATION AND TABLE DEFINITIONS
-- ============================================================

CREATE DATABASE IF NOT EXISTS scgs_db;
USE scgs_db;

CREATE TABLE Student (
    Student_ID INT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(20),
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    House_Street VARCHAR(150),
    City VARCHAR(50),
    State VARCHAR(50),
    Postal_Code VARCHAR(15),
    Profile_Summary TEXT,
    Graduation_Year INT
);

CREATE TABLE Skill (
    Skill_ID INT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Skill_Category VARCHAR(100),
    Description TEXT,
    Skill_Type VARCHAR(30) NOT NULL,
    CONSTRAINT chk_skill_type CHECK (
        Skill_Type IN ('Technical', 'Soft Skill', 'Analytical', 'Communication', 'Management')
    )
);

CREATE TABLE Career (
    Career_ID INT PRIMARY KEY,
    Career_Name VARCHAR(100) NOT NULL UNIQUE,
    Description TEXT,
    Career_Category VARCHAR(100),
    Minimum_Education VARCHAR(100) NOT NULL,
    Typical_Work_Environment VARCHAR(150),
    Career_Outlook VARCHAR(150)
);

CREATE TABLE Assessment (
    Assessment_ID INT PRIMARY KEY,
    Assessment_Name VARCHAR(120) NOT NULL,
    Assessment_Type VARCHAR(30) NOT NULL,
    Description TEXT,
    Total_Score DECIMAL(6,2) NOT NULL,
    CONSTRAINT chk_assess_type CHECK (
        Assessment_Type IN ('Interest', 'Aptitude', 'Personality', 'Skill')
    ),
    CONSTRAINT chk_total_score CHECK (Total_Score > 0)
);

CREATE TABLE Education (
    Education_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Degree_Name VARCHAR(100) NOT NULL,
    Institution_Name VARCHAR(150) NOT NULL,
    Field_of_Study VARCHAR(100),
    Start_Date DATE NOT NULL,
    End_Date DATE,
    Grade VARCHAR(20),
    Education_Level VARCHAR(50) NOT NULL,
    CONSTRAINT fk_edu_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT chk_edu_dates CHECK (End_Date IS NULL OR End_Date >= Start_Date)
);

CREATE TABLE Student_Skill (
    Student_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level VARCHAR(20) NOT NULL,
    Years_of_Experience DECIMAL(4,1) NOT NULL DEFAULT 0.0,
    Acquired_Date DATE,
    PRIMARY KEY (Student_ID, Skill_ID),
    CONSTRAINT fk_ss_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_ss_skill
        FOREIGN KEY (Skill_ID) REFERENCES Skill (Skill_ID) ON DELETE CASCADE,
    CONSTRAINT chk_proficiency
        CHECK (Proficiency_Level IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    CONSTRAINT chk_exp CHECK (Years_of_Experience >= 0)
);

CREATE TABLE Career_Skill (
    Career_ID INT NOT NULL,
    Skill_ID INT NOT NULL,
    Required_Level VARCHAR(20) NOT NULL,
    Importance VARCHAR(15) NOT NULL,
    Is_Mandatory VARCHAR(5) NOT NULL,
    PRIMARY KEY (Career_ID, Skill_ID),
    CONSTRAINT fk_cs_career
        FOREIGN KEY (Career_ID) REFERENCES Career (Career_ID) ON DELETE CASCADE,
    CONSTRAINT fk_cs_skill
        FOREIGN KEY (Skill_ID) REFERENCES Skill (Skill_ID) ON DELETE CASCADE,
    CONSTRAINT chk_req_lvl
        CHECK (Required_Level IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    CONSTRAINT chk_importance CHECK (Importance IN ('Low', 'Medium', 'High')),
    CONSTRAINT chk_mandatory CHECK (Is_Mandatory IN ('Yes', 'No'))
);

CREATE TABLE Assessment_Result (
    Assessment_ID INT NOT NULL,
    Student_ID INT NOT NULL,
    Attempt_No INT NOT NULL,
    Score DECIMAL(6,2) NOT NULL,
    Result_Category VARCHAR(50),
    Completion_Date DATE NOT NULL,
    Interpretation TEXT,
    PRIMARY KEY (Assessment_ID, Student_ID, Attempt_No),
    CONSTRAINT fk_ar_assessment
        FOREIGN KEY (Assessment_ID) REFERENCES Assessment (Assessment_ID) ON DELETE CASCADE,
    CONSTRAINT fk_ar_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT chk_attempt CHECK (Attempt_No >= 1),
    CONSTRAINT chk_score CHECK (Score >= 0)
);

CREATE TABLE Course (
    Course_ID INT PRIMARY KEY,
    Course_Name VARCHAR(150) NOT NULL,
    Provider_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Duration VARCHAR(50),
    Course_Level VARCHAR(30),
    Delivery_Mode VARCHAR(20) NOT NULL,
    Course_Fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    Student_ID INT,
    Enrollment_Date DATE,
    Completion_Date DATE,
    Course_Status VARCHAR(20) DEFAULT 'Enrolled',
    Final_Score DECIMAL(5,2),
    CONSTRAINT fk_course_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE SET NULL,
    CONSTRAINT chk_delivery_mode CHECK (Delivery_Mode IN ('Online', 'Offline', 'Hybrid')),
    CONSTRAINT chk_course_fee CHECK (Course_Fee >= 0),
    CONSTRAINT chk_course_status
        CHECK (Course_Status IN ('Enrolled', 'In Progress', 'Completed', 'Dropped'))
);

CREATE TABLE Certification (
    Certification_ID INT PRIMARY KEY,
    Student_ID INT,
    Certification_Name VARCHAR(150) NOT NULL,
    Issuing_Organization VARCHAR(100) NOT NULL,
    Issue_Date DATE NOT NULL,
    Expiry_Date DATE,
    Credential_ID VARCHAR(100) UNIQUE,
    Certification_Level VARCHAR(50),
    CONSTRAINT fk_cert_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE SET NULL,
    CONSTRAINT chk_cert_dates CHECK (Expiry_Date IS NULL OR Expiry_Date >= Issue_Date)
);

CREATE TABLE Career_Recommendation (
    Recommendation_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Career_ID INT NOT NULL,
    Recommendation_Date DATE NOT NULL,
    Suitability_Score DECIMAL(5,2) NOT NULL,
    Recommendation_Reason TEXT,
    Recommendation_Status VARCHAR(20) NOT NULL DEFAULT 'New',
    CONSTRAINT fk_cr_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_cr_career
        FOREIGN KEY (Career_ID) REFERENCES Career (Career_ID) ON DELETE CASCADE,
    CONSTRAINT chk_suitability CHECK (Suitability_Score BETWEEN 0 AND 100),
    CONSTRAINT chk_rec_status
        CHECK (Recommendation_Status IN ('New', 'Viewed', 'Shortlisted', 'Rejected'))
);

CREATE TABLE Career_Path (
    Career_Path_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Career_ID INT NOT NULL,
    Start_Date DATE NOT NULL,
    Target_Date DATE,
    Current_Stage VARCHAR(100),
    Progress_Percentage DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    Status VARCHAR(20) NOT NULL DEFAULT 'Planned',
    CONSTRAINT fk_cp_student
        FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON DELETE CASCADE,
    CONSTRAINT fk_cp_career
        FOREIGN KEY (Career_ID) REFERENCES Career (Career_ID) ON DELETE CASCADE,
    CONSTRAINT chk_progress CHECK (Progress_Percentage BETWEEN 0 AND 100),
    CONSTRAINT chk_cp_status
        CHECK (Status IN ('Planned', 'Active', 'Completed', 'Abandoned'))
);

-- ============================================================
-- PHASE 3: SCHEMA, METADATA AND CONSTRAINT VERIFICATION
-- ============================================================

SHOW TABLES;

DESCRIBE Student;
DESCRIBE Education;
DESCRIBE Student_Skill;
DESCRIBE Career_Skill;
DESCRIBE Assessment_Result;
DESCRIBE Certification;

SHOW CREATE TABLE Student;
SHOW CREATE TABLE Assessment_Result;
SHOW CREATE TABLE Career_Recommendation;

SELECT
    tc.TABLE_NAME,
    tc.CONSTRAINT_NAME,
    tc.CONSTRAINT_TYPE,
    kcu.COLUMN_NAME,
    kcu.REFERENCED_TABLE_NAME,
    kcu.REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
LEFT JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
   AND tc.TABLE_NAME = kcu.TABLE_NAME
   AND tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_SCHEMA = 'scgs_db'
ORDER BY tc.TABLE_NAME, tc.CONSTRAINT_TYPE, kcu.ORDINAL_POSITION;

-- ============================================================
-- PHASE 3: BASE RETRIEVAL AND MULTI-TABLE JOIN QUERIES
-- ============================================================

SELECT Student_ID, First_Name, Last_Name, Email, Graduation_Year
FROM Student;

SELECT Skill_ID, Skill_Name, Skill_Category, Skill_Type
FROM Skill;

SELECT Career_ID, Career_Name, Career_Category, Minimum_Education
FROM Career;

-- Q1: Student with academic qualifications
SELECT
    s.Student_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    e.Degree_Name,
    e.Institution_Name,
    e.Grade,
    e.Education_Level
FROM Student s
INNER JOIN Education e ON s.Student_ID = e.Student_ID
ORDER BY s.Student_ID, e.Education_ID;

-- Q2: Student with possessed skills
SELECT
    s.Student_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    sk.Skill_Name,
    sk.Skill_Type,
    ss.Proficiency_Level,
    ss.Years_of_Experience
FROM Student s
INNER JOIN Student_Skill ss ON s.Student_ID = ss.Student_ID
INNER JOIN Skill sk ON ss.Skill_ID = sk.Skill_ID
ORDER BY s.Student_ID, ss.Years_of_Experience DESC;

-- Q3: Career with required skills
SELECT
    c.Career_Name,
    sk.Skill_Name,
    cs.Required_Level,
    cs.Importance,
    cs.Is_Mandatory
FROM Career c
INNER JOIN Career_Skill cs ON c.Career_ID = cs.Career_ID
INNER JOIN Skill sk ON cs.Skill_ID = sk.Skill_ID
ORDER BY c.Career_ID, cs.Is_Mandatory DESC;

-- Q4: Student with assessment results
SELECT
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    a.Assessment_Name,
    ar.Attempt_No,
    ar.Score,
    a.Total_Score,
    ar.Result_Category
FROM Assessment_Result ar
INNER JOIN Student s ON ar.Student_ID = s.Student_ID
INNER JOIN Assessment a ON ar.Assessment_ID = a.Assessment_ID
ORDER BY ar.Student_ID, ar.Assessment_ID, ar.Attempt_No;

-- Q5: Student with career recommendations
SELECT
    cr.Recommendation_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    c.Career_Name,
    cr.Suitability_Score,
    cr.Recommendation_Status
FROM Career_Recommendation cr
INNER JOIN Student s ON cr.Student_ID = s.Student_ID
INNER JOIN Career c ON cr.Career_ID = c.Career_ID
ORDER BY cr.Suitability_Score DESC;

SELECT
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    co.Course_Name,
    co.Provider_Name,
    co.Course_Status,
    co.Final_Score
FROM Course co
INNER JOIN Student s ON co.Student_ID = s.Student_ID;

SELECT
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    cert.Certification_Name,
    cert.Issuing_Organization,
    cert.Credential_ID
FROM Certification cert
INNER JOIN Student s ON cert.Student_ID = s.Student_ID;

SELECT
    cp.Career_Path_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    c.Career_Name,
    cp.Current_Stage,
    cp.Progress_Percentage,
    cp.Status
FROM Career_Path cp
INNER JOIN Student s ON cp.Student_ID = s.Student_ID
INNER JOIN Career c ON cp.Career_ID = c.Career_ID;

-- ============================================================
-- PHASE 4: DEMONSTRATION DATA
-- ============================================================

INSERT IGNORE INTO Student
    (Student_ID, First_Name, Last_Name, Date_of_Birth, Gender, Email, Graduation_Year)
VALUES
    (101, 'Moksh', 'Rapal', '2005-08-14', 'Male', 'moksh.rapal@chitkara.edu.in', 2028),
    (102, 'Ananya', 'Sharma', '2005-11-22', 'Female', 'ananya.sharma@chitkara.edu.in', 2028);

INSERT IGNORE INTO Skill (Skill_ID, Skill_Name, Skill_Category, Skill_Type)
VALUES
    (1, 'Python Programming', 'Programming', 'Technical'),
    (2, 'SQL & Database Design', 'Data Management', 'Technical'),
    (3, 'Machine Learning', 'AI & ML', 'Analytical');

INSERT IGNORE INTO Career (Career_ID, Career_Name, Career_Category, Minimum_Education)
VALUES
    (201, 'AI & ML Engineer', 'Artificial Intelligence', 'BE CSE'),
    (202, 'Data Analyst', 'Data Science', 'Bachelor Degree');

INSERT IGNORE INTO Student_Skill
    (Student_ID, Skill_ID, Proficiency_Level, Years_of_Experience, Acquired_Date)
VALUES
    (101, 1, 'Advanced', 2.0, '2025-01-15'),
    (101, 2, 'Beginner', 0.5, '2025-06-10');

INSERT IGNORE INTO Career_Skill
    (Career_ID, Skill_ID, Required_Level, Importance, Is_Mandatory)
VALUES
    (201, 1, 'Advanced', 'High', 'Yes'),
    (201, 2, 'Intermediate', 'High', 'Yes'),
    (201, 3, 'Intermediate', 'High', 'Yes'),
    (202, 1, 'Intermediate', 'Medium', 'Yes'),
    (202, 2, 'Intermediate', 'High', 'Yes');

INSERT IGNORE INTO Assessment (Assessment_ID, Assessment_Name, Assessment_Type, Total_Score)
VALUES
    (301, 'AI & ML Aptitude Test', 'Aptitude', 100.00),
    (302, 'Database Systems Skill Check', 'Skill', 50.00);

INSERT IGNORE INTO Assessment_Result
    (Assessment_ID, Student_ID, Attempt_No, Score, Result_Category, Completion_Date)
VALUES
    (301, 101, 1, 88.00, 'Distinction', '2026-02-10'),
    (302, 101, 1, 38.00, 'Proficient', '2026-02-18');

INSERT IGNORE INTO Career_Path
    (Career_Path_ID, Student_ID, Career_ID, Start_Date, Target_Date,
     Current_Stage, Progress_Percentage, Status)
VALUES
    (601, 101, 201, '2026-01-10', '2027-06-30',
     'Core DBMS & Python', 45.00, 'Active');

-- ============================================================
-- PHASE 4: USER-DEFINED FUNCTIONS
-- ============================================================

DELIMITER //

DROP FUNCTION IF EXISTS fn_career_skill_match_pct //

CREATE FUNCTION fn_career_skill_match_pct(
    p_student_id INT,
    p_career_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_total_required INT DEFAULT 0;
    DECLARE v_matched_skills INT DEFAULT 0;

    IF p_student_id IS NULL OR p_career_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT COUNT(*) INTO v_total_required
    FROM Career_Skill
    WHERE Career_ID = p_career_id;

    IF v_total_required = 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COUNT(*) INTO v_matched_skills
    FROM Career_Skill cs
    INNER JOIN Student_Skill ss
        ON cs.Skill_ID = ss.Skill_ID
    WHERE cs.Career_ID = p_career_id
      AND ss.Student_ID = p_student_id;

    RETURN ROUND((v_matched_skills / v_total_required) * 100, 2);
END //

DROP FUNCTION IF EXISTS fn_student_avg_assessment_pct //

CREATE FUNCTION fn_student_avg_assessment_pct(
    p_student_id INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_avg_pct DECIMAL(5,2) DEFAULT 0.00;

    IF p_student_id IS NULL THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(ROUND(AVG((ar.Score / a.Total_Score) * 100), 2), 0.00)
    INTO v_avg_pct
    FROM Assessment_Result ar
    INNER JOIN Assessment a ON ar.Assessment_ID = a.Assessment_ID
    WHERE ar.Student_ID = p_student_id
      AND a.Total_Score > 0;

    RETURN v_avg_pct;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: CURSOR STORED PROCEDURE 1
-- ============================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_cursor_student_skill_gap_audit //

CREATE PROCEDURE sp_cursor_student_skill_gap_audit(
    IN p_student_id INT,
    IN p_career_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cursor_open TINYINT DEFAULT 0;
    DECLARE v_skill_id INT;
    DECLARE v_skill_name VARCHAR(100);
    DECLARE v_req_level VARCHAR(20);
    DECLARE v_is_mandatory VARCHAR(5);
    DECLARE v_stu_level VARCHAR(20);
    DECLARE v_skill_missing TINYINT DEFAULT 0;
    DECLARE v_req_rank INT;
    DECLARE v_stu_rank INT;
    DECLARE v_gap_status VARCHAR(30);
    DECLARE v_exists INT DEFAULT 0;

    DECLARE cur_career_skills CURSOR FOR
        SELECT cs.Skill_ID, sk.Skill_Name, cs.Required_Level, cs.Is_Mandatory
        FROM Career_Skill cs
        INNER JOIN Skill sk ON cs.Skill_ID = sk.Skill_ID
        WHERE cs.Career_ID = p_career_id
        ORDER BY cs.Is_Mandatory DESC, sk.Skill_Name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE cur_career_skills;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS tmp_skill_gap_audit;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists
    FROM Student
    WHERE Student_ID = p_student_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Student_ID: Student does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM Career
    WHERE Career_ID = p_career_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Career_ID: Career does not exist.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_skill_gap_audit;

    CREATE TEMPORARY TABLE tmp_skill_gap_audit (
        Skill_ID INT,
        Skill_Name VARCHAR(100),
        Required_Level VARCHAR(20),
        Student_Level VARCHAR(20),
        Is_Mandatory VARCHAR(5),
        Gap_Status VARCHAR(30)
    );

    OPEN cur_career_skills;
    SET v_cursor_open = 1;

    read_loop: LOOP
        FETCH cur_career_skills
        INTO v_skill_id, v_skill_name, v_req_level, v_is_mandatory;

        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_stu_level = NULL;
        SET v_skill_missing = 0;

        BEGIN
            DECLARE CONTINUE HANDLER FOR NOT FOUND
                SET v_skill_missing = 1;

            SELECT Proficiency_Level INTO v_stu_level
            FROM Student_Skill
            WHERE Student_ID = p_student_id
              AND Skill_ID = v_skill_id;
        END;

        IF v_skill_missing = 1 THEN
            SET v_gap_status = 'Missing Skill';
        ELSE
            SET v_req_rank = CASE v_req_level
                WHEN 'Beginner' THEN 1
                WHEN 'Intermediate' THEN 2
                WHEN 'Advanced' THEN 3
                WHEN 'Expert' THEN 4
            END;

            SET v_stu_rank = CASE v_stu_level
                WHEN 'Beginner' THEN 1
                WHEN 'Intermediate' THEN 2
                WHEN 'Advanced' THEN 3
                WHEN 'Expert' THEN 4
            END;

            IF v_stu_rank >= v_req_rank THEN
                SET v_gap_status = 'Requirement Met';
            ELSE
                SET v_gap_status = 'Upgrade Required';
            END IF;
        END IF;

        INSERT INTO tmp_skill_gap_audit
        VALUES (
            v_skill_id,
            v_skill_name,
            v_req_level,
            COALESCE(v_stu_level, 'None'),
            v_is_mandatory,
            v_gap_status
        );
    END LOOP;

    CLOSE cur_career_skills;
    SET v_cursor_open = 0;

    SELECT Skill_ID, Skill_Name, Required_Level, Student_Level,
           Is_Mandatory, Gap_Status
    FROM tmp_skill_gap_audit
    ORDER BY Is_Mandatory DESC, Skill_Name;

    DROP TEMPORARY TABLE IF EXISTS tmp_skill_gap_audit;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: CURSOR STORED PROCEDURE 2
-- ============================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_cursor_assessment_performance_summary //

CREATE PROCEDURE sp_cursor_assessment_performance_summary(
    IN p_student_id INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cursor_open TINYINT DEFAULT 0;
    DECLARE v_assess_name VARCHAR(120);
    DECLARE v_attempt_no INT;
    DECLARE v_score DECIMAL(6,2);
    DECLARE v_total_score DECIMAL(6,2);
    DECLARE v_pct DECIMAL(5,2);
    DECLARE v_band VARCHAR(25);
    DECLARE v_count INT DEFAULT 0;
    DECLARE v_sum_pct DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_max_pct DECIMAL(5,2) DEFAULT 0.00;
    DECLARE v_exists INT DEFAULT 0;

    DECLARE cur_attempts CURSOR FOR
        SELECT a.Assessment_Name, ar.Attempt_No, ar.Score, a.Total_Score
        FROM Assessment_Result ar
        INNER JOIN Assessment a ON ar.Assessment_ID = a.Assessment_ID
        WHERE ar.Student_ID = p_student_id
        ORDER BY ar.Completion_Date, ar.Attempt_No;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open = 1 THEN
            CLOSE cur_attempts;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS tmp_assessment_summary;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists
    FROM Student
    WHERE Student_ID = p_student_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Student_ID: Student record not found.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_assessment_summary;

    CREATE TEMPORARY TABLE tmp_assessment_summary (
        Assessment_Name VARCHAR(120),
        Attempt_No INT,
        Score_Obtained DECIMAL(6,2),
        Total_Score DECIMAL(6,2),
        Percentage_Score DECIMAL(5,2),
        Performance_Band VARCHAR(25)
    );

    OPEN cur_attempts;
    SET v_cursor_open = 1;

    attempt_loop: LOOP
        FETCH cur_attempts
        INTO v_assess_name, v_attempt_no, v_score, v_total_score;

        IF v_done = 1 THEN
            LEAVE attempt_loop;
        END IF;

        IF v_total_score IS NULL OR v_total_score <= 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Assessment Total_Score must be greater than zero.';
        END IF;

        SET v_pct = ROUND((v_score / v_total_score) * 100, 2);
        SET v_count = v_count + 1;
        SET v_sum_pct = v_sum_pct + v_pct;

        IF v_pct > v_max_pct THEN
            SET v_max_pct = v_pct;
        END IF;

        IF v_pct >= 85.00 THEN
            SET v_band = 'Excellent';
        ELSEIF v_pct >= 60.00 THEN
            SET v_band = 'Good';
        ELSE
            SET v_band = 'Needs Improvement';
        END IF;

        INSERT INTO tmp_assessment_summary
        VALUES (
            v_assess_name,
            v_attempt_no,
            v_score,
            v_total_score,
            v_pct,
            v_band
        );
    END LOOP;

    CLOSE cur_attempts;
    SET v_cursor_open = 0;

    SELECT Assessment_Name, Attempt_No, Score_Obtained,
           Total_Score, Percentage_Score, Performance_Band
    FROM tmp_assessment_summary
    ORDER BY Assessment_Name, Attempt_No;

    SELECT
        v_count AS Total_Attempts,
        COALESCE(ROUND(v_sum_pct / NULLIF(v_count, 0), 2), 0.00)
            AS Average_Percentage,
        v_max_pct AS Highest_Percentage;

    DROP TEMPORARY TABLE IF EXISTS tmp_assessment_summary;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: STORED PROCEDURE 1
-- ============================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_generate_career_recommendation //

CREATE PROCEDURE sp_generate_career_recommendation(
    IN p_rec_id INT,
    IN p_student_id INT,
    IN p_career_id INT,
    OUT p_suitability DECIMAL(5,2),
    OUT p_status_msg VARCHAR(150)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_reason TEXT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_suitability = 0.00;
        SET p_status_msg = 'Transaction rolled back due to SQL error.';
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists
    FROM Student
    WHERE Student_ID = p_student_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot recommend: Student_ID does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_exists
    FROM Career
    WHERE Career_ID = p_career_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot recommend: Career_ID does not exist.';
    END IF;

    SET p_suitability = fn_career_skill_match_pct(p_student_id, p_career_id);

    SET v_reason = CONCAT(
        'Automated skill-match analysis yielded ',
        p_suitability,
        '% alignment with required career skills.'
    );

    START TRANSACTION;

    INSERT INTO Career_Recommendation (
        Recommendation_ID,
        Student_ID,
        Career_ID,
        Recommendation_Date,
        Suitability_Score,
        Recommendation_Reason,
        Recommendation_Status
    )
    VALUES (
        p_rec_id,
        p_student_id,
        p_career_id,
        CURDATE(),
        p_suitability,
        v_reason,
        'New'
    );

    COMMIT;

    SET p_status_msg = 'Career recommendation successfully generated and saved.';
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: STORED PROCEDURE 2
-- ============================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_update_career_path_progress //

CREATE PROCEDURE sp_update_career_path_progress(
    IN p_career_path_id INT,
    IN p_new_stage VARCHAR(100),
    INOUT p_progress DECIMAL(5,2),
    OUT p_updated_status VARCHAR(20)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists
    FROM Career_Path
    WHERE Career_Path_ID = p_career_path_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Career_Path_ID not found.';
    END IF;

    IF p_progress IS NULL OR p_progress < 0.00 OR p_progress > 100.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Progress_Percentage must be between 0.00 and 100.00.';
    END IF;

    SET p_progress = ROUND(p_progress, 2);

    IF p_progress = 0.00 THEN
        SET p_updated_status = 'Planned';
    ELSEIF p_progress = 100.00 THEN
        SET p_updated_status = 'Completed';
    ELSE
        SET p_updated_status = 'Active';
    END IF;

    START TRANSACTION;

    UPDATE Career_Path
    SET Current_Stage = p_new_stage,
        Progress_Percentage = p_progress,
        Status = p_updated_status
    WHERE Career_Path_ID = p_career_path_id;

    COMMIT;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: TRIGGER 1
-- ============================================================

DELIMITER //

DROP TRIGGER IF EXISTS trg_validate_assessment_score_bi //

CREATE TRIGGER trg_validate_assessment_score_bi
BEFORE INSERT ON Assessment_Result
FOR EACH ROW
BEGIN
    DECLARE v_total_score DECIMAL(6,2);
    DECLARE v_pct DECIMAL(5,2);

    SELECT MAX(Total_Score) INTO v_total_score
    FROM Assessment
    WHERE Assessment_ID = NEW.Assessment_ID;

    IF v_total_score IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Assessment_ID: Parent assessment not found.';
    END IF;

    IF NEW.Score < 0 OR NEW.Score > v_total_score THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Score cannot exceed Assessment.Total_Score.';
    END IF;

    IF NEW.Result_Category IS NULL OR TRIM(NEW.Result_Category) = '' THEN
        SET v_pct = (NEW.Score / v_total_score) * 100;

        IF v_pct >= 85.00 THEN
            SET NEW.Result_Category = 'Distinction';
        ELSEIF v_pct >= 60.00 THEN
            SET NEW.Result_Category = 'Proficient';
        ELSE
            SET NEW.Result_Category = 'Developing';
        END IF;
    END IF;
END //

DELIMITER ;

-- ============================================================
-- PHASE 4: TRIGGER 2
-- ============================================================

DELIMITER //

DROP TRIGGER IF EXISTS trg_validate_career_path_bu //

CREATE TRIGGER trg_validate_career_path_bu
BEFORE UPDATE ON Career_Path
FOR EACH ROW
BEGIN
    IF NEW.Target_Date IS NOT NULL AND NEW.Target_Date < NEW.Start_Date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Validation Error: Target_Date cannot be earlier than Start_Date.';
    END IF;

    IF OLD.Status = 'Completed' AND NEW.Status = 'Planned' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Rule Error: A Completed career path cannot revert to Planned.';
    END IF;

    IF NEW.Progress_Percentage = 100.00 AND NEW.Status <> 'Abandoned' THEN
        SET NEW.Status = 'Completed';
    END IF;
END //

DELIMITER ;

-- ============================================================
-- PHASE 3 AND 4: ROUTINE AND TRIGGER VERIFICATION
-- ============================================================

SELECT
    ROUTINE_TYPE,
    ROUTINE_NAME,
    DATA_TYPE AS Return_Type
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_SCHEMA = 'scgs_db'
  AND ROUTINE_NAME IN (
      'sp_cursor_student_skill_gap_audit',
      'sp_cursor_assessment_performance_summary',
      'sp_generate_career_recommendation',
      'sp_update_career_path_progress',
      'fn_career_skill_match_pct',
      'fn_student_avg_assessment_pct'
  )
ORDER BY ROUTINE_TYPE, ROUTINE_NAME;

SELECT
    TRIGGER_NAME,
    EVENT_MANIPULATION,
    EVENT_OBJECT_TABLE,
    ACTION_TIMING
FROM INFORMATION_SCHEMA.TRIGGERS
WHERE TRIGGER_SCHEMA = 'scgs_db'
  AND TRIGGER_NAME IN (
      'trg_validate_assessment_score_bi',
      'trg_validate_career_path_bu'
  )
ORDER BY TRIGGER_NAME;

-- ============================================================
-- PHASE 4: FUNCTION EXECUTION QUERIES
-- ============================================================

SELECT
    s.Student_ID,
    CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
    c.Career_Name,
    fn_career_skill_match_pct(s.Student_ID, c.Career_ID) AS Skill_Match_Pct,
    fn_student_avg_assessment_pct(s.Student_ID) AS Avg_Assessment_Pct
FROM Student s
CROSS JOIN Career c
WHERE s.Student_ID = 101;

SELECT
    Student_ID,
    CONCAT(First_Name, ' ', Last_Name) AS Student_Name,
    fn_student_avg_assessment_pct(Student_ID) AS Avg_Assessment_Pct
FROM Student;

-- ============================================================
-- PHASE 4: STORED PROGRAM EXECUTION QUERIES
-- ============================================================

CALL sp_cursor_student_skill_gap_audit(101, 201);

CALL sp_cursor_assessment_performance_summary(101);

CALL sp_generate_career_recommendation(
    501, 101, 201, @suit_score, @msg
);

SELECT
    @suit_score AS Suitability_Score,
    @msg AS Status_Message;

SET @prog = 75.50;

CALL sp_update_career_path_progress(
    601, 'Machine Learning Projects', @prog, @new_status
);

SELECT
    @prog AS Normalized_Progress,
    @new_status AS Updated_Status;

-- Valid trigger test: Result_Category is populated by the trigger.
INSERT INTO Assessment_Result
    (Assessment_ID, Student_ID, Attempt_No, Score, Completion_Date)
VALUES
    (301, 101, 2, 92.00, '2026-03-15');

-- Invalid trigger test: expected to raise SQLSTATE 45000.
-- Uncomment to test separately.
-- INSERT INTO Assessment_Result
--     (Assessment_ID, Student_ID, Attempt_No, Score, Completion_Date)
-- VALUES
--     (301, 101, 3, 120.00, '2026-03-16');

-- Valid trigger test: progress 100% automatically changes Status to Completed.
UPDATE Career_Path
SET Progress_Percentage = 100.00
WHERE Career_Path_ID = 601;

-- Invalid trigger test: expected to raise SQLSTATE 45000.
-- Uncomment to test separately after the path is Completed.
-- UPDATE Career_Path
-- SET Status = 'Planned'
-- WHERE Career_Path_ID = 601;
