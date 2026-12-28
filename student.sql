CREATE DATABASE student_performance;
use student_performance;
select * from students_GP;
select * from students_MS;
CREATE TABLE students_GP (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    sex ENUM('F','M') NOT NULL,
    age INT NOT NULL COMMENT 'Age in years' CHECK (age BETWEEN 15 AND 22),
    address ENUM('U','R') NOT NULL COMMENT 'U urban, R rural',
    famsize ENUM('GT3','LE3') NOT NULL,
    pstatus ENUM('T','A') NOT NULL COMMENT 'Parents: T together, A apart',
    medu INT NOT NULL COMMENT 'Mother education' CHECK (medu BETWEEN 0 AND 4),
    fedu INT NOT NULL COMMENT 'Father education' CHECK (fedu BETWEEN 0 AND 4),
    mjob ENUM('at_home','health','services','teacher','other') NOT NULL,
    fjob ENUM('at_home','health','services','teacher','other') NOT NULL,
    reason ENUM('course','home','reputation','other') NOT NULL,
    guardian ENUM('mother','father','other') NOT NULL,
    traveltime INT NOT NULL COMMENT 'Home to school time level' CHECK (traveltime BETWEEN 1 AND 4),
    studytime INT NOT NULL COMMENT 'Weekly study time level' CHECK (studytime BETWEEN 1 AND 4),
    failures INT NOT NULL COMMENT 'Past class failures' CHECK (failures BETWEEN 0 AND 3),
    schoolsup ENUM('yes','no') NOT NULL,
    famsup ENUM('yes','no') NOT NULL,
    paid ENUM('yes','no') NOT NULL,
    activities ENUM('yes','no') NOT NULL,
    nursery ENUM('yes','no') NOT NULL,
    higher ENUM('yes','no') NOT NULL,
    internet ENUM('yes','no') NOT NULL,
    famrel INT NOT NULL COMMENT 'Family relationship' CHECK (famrel BETWEEN 1 AND 5),
    freetime INT NOT NULL COMMENT 'Free time' CHECK (freetime BETWEEN 1 AND 5),
    goout INT NOT NULL COMMENT 'Going out' CHECK (goout BETWEEN 1 AND 5),
    dalc INT NOT NULL COMMENT 'Workday alcohol' CHECK (dalc BETWEEN 1 AND 5),
    walc INT NOT NULL COMMENT 'Weekend alcohol' CHECK (walc BETWEEN 1 AND 5),
    health INT NOT NULL COMMENT 'Health' CHECK (health BETWEEN 1 AND 5),
    absences INT NOT NULL CHECK (absences >= 0),
    G1 INT NOT NULL COMMENT 'First period grade' CHECK (G1 BETWEEN 0 AND 20),
    G2 INT NOT NULL COMMENT 'Second period grade' CHECK (G2 BETWEEN 0 AND 20),
    G3 INT NOT NULL COMMENT 'Final grade' CHECK (G3 BETWEEN 0 AND 20)
);

CREATE TABLE students_MS LIKE students_GP;



LOAD DATA LOCAL INFILE 'C:/Users/bhatn/Desktop/Mohak Projects/New folder/SQL/student performance/students_GP.csv' INTO TABLE students_GP
FIELDS TERMINATED BY ','
LINES TERMINATED BY '/r/n'
IGNORE 1 LINES
(sex,age,address,famsize,pstatus,medu,fedu,mjob,fjob,reason,guardian,traveltime,studytime,failures,schoolsup,famsup,paid,activities,nursery,higher,internet,famrel,freetime,goout,dalc,walc,health,absences,G1,G2,G3);

LOAD DATA LOCAL INFILE 'C:/Users/bhatn/Desktop/Mohak Projects/New folder/SQL/student performance/students_MS.csv'
INTO TABLE students_MS
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(sex,age,address,famsize,pstatus,medu,fedu,mjob,fjob,reason,guardian,traveltime,studytime,failures,schoolsup,famsup,paid,activities,nursery,higher,internet,famrel,freetime,goout,dalc,walc,health,absences,G1,G2,G3);

ALTER TABLE students_GP ADD school CHAR(2) NOT NULL DEFAULT 'GP';
ALTER TABLE students_MS ADD school CHAR(2) NOT NULL DEFAULT 'MS';

SELECT * FROM students_GP LIMIT 10;
SELECT * FROM students_MS LIMIT 10;

SHOW COLUMNS FROM students_GP LIKE 'school';

-- academic performance comparision
SELECT 'GP' AS school, COUNT(*) AS total_students, ROUND(AVG(G3), 2) AS avg_final_grade
FROM students_GP
UNION ALL
SELECT 'MS',COUNT(*),ROUND(AVG(G3), 2)
FROM students_MS;

-- 2. Alcohol Consumption Impact
SELECT school,
       CASE
           WHEN dalc + walc <= 2 THEN 'Low'
           WHEN dalc + walc <= 6 THEN 'Medium'
           ELSE 'High'
       END AS alcohol_level, COUNT(*) AS total_students, ROUND(AVG((G1 + G2 + G3) / 3), 2) AS avg_grade
FROM (SELECT 'GP' AS school, dalc, walc, G1, G2, G3 FROM students_GP
    UNION ALL
    SELECT 'MS', dalc, walc, G1, G2, G3 FROM students_MS) AS all_students
GROUP BY school, alcohol_level
ORDER BY school, MIN(dalc + walc);


-- 3. Study-Time Effectiveness
SELECT school,studytime,
       CASE studytime
           WHEN 1 THEN 'Less than 2 hours'
           WHEN 2 THEN '2 to 5 hours'
           WHEN 3 THEN '5 to 10 hours'
           ELSE 'More than 10 hours'
       END AS study_hours,
COUNT(*) AS total_students, ROUND(AVG(G3), 2) AS avg_final_grade
FROM (SELECT 'GP' AS school, studytime, G3 FROM students_GP
UNION ALL
SELECT 'MS', studytime, G3 FROM students_MS) AS all_students
GROUP BY school, studytime
ORDER BY school, studytime;

-- 4. Family Support Impact
SELECT school,
       famsup AS family_support, COUNT(*) AS total_students, ROUND(AVG(G3), 2) AS avg_final_grade
FROM (SELECT 'GP' AS school, famsup, G3 FROM students_GP
UNION ALL
SELECT 'MS', famsup, G3 FROM students_MS) AS all_students
GROUP BY school, famsup
ORDER BY school, family_support;

-- 5. Absenteeism Patterns
SELECT school,
       COUNT(*) AS total_students, ROUND(AVG(absences), 2) AS avg_absences, ROUND(AVG(G3), 2) AS avg_final_grade
FROM (SELECT 'GP' AS school, absences, G3 FROM students_GP
UNION ALL
SELECT 'MS', absences, G3 FROM students_MS) AS all_students
GROUP BY school
ORDER BY school;

-- 6. Urban vs Rural Performance
SELECT school,
       CASE address
           WHEN 'U' THEN 'Urban'
           ELSE 'Rural'
       END AS area,
COUNT(*) AS total_students,ROUND(AVG(G3), 2) AS avg_final_grade
FROM (SELECT 'GP' AS school, address, G3 FROM students_GP
UNION ALL
SELECT 'MS', address, G3 FROM students_MS) AS all_students
GROUP BY school, area
ORDER BY school, area;

-- 7. Extracurricular Activities Impact
SELECT school,
       activities,COUNT(*) AS total_students, ROUND(AVG(G3), 2) AS avg_final_grade
FROM (SELECT 'GP' AS school, activities, G3 FROM students_GP
UNION ALL
SELECT 'MS', activities, G3 FROM students_MS) AS all_students
GROUP BY school, activities
ORDER BY school, activities;