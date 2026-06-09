-- ============================================
-- ITI Examination System - Seed Data Script
-- With IDENTITY_INSERT Support
-- ============================================

-- Persons
SET IDENTITY_INSERT Persons ON;

INSERT INTO Persons (ID, Name, Password, Email, Type, Created_At) VALUES
(1,'Moataz Mohammed', 'hashed_password_1', 'MoatazMohammed@iti.gov.eg', 'Student', '2024-01-15 08:00:00'),
(2, 'Mahmoud Nabil', 'hashed_password_2', 'MahmoudNabil@iti.gov.eg', 'Student', '2024-01-15 08:15:00'),
(3, 'mohamed ibrahim','hashed_password_3', 'mohamed.ibrahim@iti.gov.eg', 'Student', '2024-01-16 09:00:00'),
(4, 'sara mahmoud','hashed_password_4', 'sara.mahmoud@iti.gov.eg', 'Student', '2024-01-16 09:30:00'),
(5, 'omar farid','hashed_password_5', 'omar.farid@iti.gov.eg', 'Student', '2024-01-17 10:00:00'),
(6, 'layla ahmad', 'hashed_password_6', 'layla.ahmad@iti.gov.eg', 'Student', '2024-01-17 10:30:00'),
(7, 'youssef nabil', 'hashed_password_7', 'youssef.nabil@iti.gov.eg', 'Student', '2024-01-18 08:00:00'),
(8, 'nour khaled','hashed_password_8', 'nour.khaled@iti.gov.eg', 'Student', '2024-01-18 08:30:00'),
(9, 'dr. khaled yousef','hashed_password_9', 'dr.khaled.yousef@iti.gov.eg', 'Instructor', '2023-09-01 08:00:00'),
(10, 'dr. heba salem', 'hashed_password_10', 'dr.heba.salem@iti.gov.eg', 'Instructor', '2023-09-01 08:30:00'),
(11, 'eng. hasan mohsen','hashed_password_11', 'eng.hasan.mohsen@iti.gov.eg', 'Instructor', '2023-09-02 09:00:00'),
(12, 'Eng. Ahmed Mamdouh', 'hashed_password_12', 'eng.ahmed.mamdouh@iti.gov.eg', 'Instructor', '2023-09-02 09:30:00'),
(13, 'mostafa mahmoud', 'hashed_password_13', 'admin.mostafa@iti.gov.eg', 'Admin', '2023-08-01 08:00:00');

SET IDENTITY_INSERT Persons OFF;

-- Departments (Based on ITI tracks)
SET IDENTITY_INSERT Departments ON;

INSERT INTO Departments (ID, Name, Created_At) VALUES
(1, 'PWD', '2023-08-01 08:00:00'),
(2, 'UI', '2023-08-01 08:00:00'),
(3, 'Business Intelligence', '2023-08-01 08:00:00'),
(4, 'OS', '2023-08-01 08:00:00'),
(5, 'Digital Marketing', '2023-08-01 08:00:00'),
(6, 'Embedded Systems and IoT', '2023-08-01 08:00:00'),
(7, 'Software Testing', '2023-08-01 08:00:00');

SET IDENTITY_INSERT Departments OFF;

-- Branches
SET IDENTITY_INSERT Branches ON;

INSERT INTO Branches (ID, Name, Location, Created_At) VALUES
(1, 'Smart Village Campus', 'Giza, Smart Village, Building B148', '2023-08-01 08:00:00'),
(2, 'Alexandria Branch', 'Alexandria, Shohadaa Square, Post Office Building', '2023-08-01 08:00:00'),
(3, 'Mansoura Branch', 'Mansoura, 60 El Gomhoureya Street', '2023-08-01 08:00:00'),
(4, 'Assiut Branch', 'Assiut, Dayrut El Gamaa Street, Floor 4', '2023-08-01 08:00:00');

SET IDENTITY_INSERT Branches OFF;

-- Courses
SET IDENTITY_INSERT Courses ON;

INSERT INTO Courses (ID, Name, Description, Code, Created_At) VALUES
(1, 'Full Stack Web Development', 'Complete web development using modern technologies', 'WEB101', '2023-09-01 08:00:00'),
(2, 'React and Node.js', 'Advanced frontend and backend development', 'WEB201', '2023-09-01 08:00:00'),
(3, 'Network Security Fundamentals', 'Introduction to network security and protocols', 'SEC101', '2023-09-01 08:00:00'),
(4, 'Ethical Hacking', 'Penetration testing and security assessment', 'SEC201', '2023-09-01 08:00:00'),
(5, 'SQL and Database Design', 'Database fundamentals and query optimization', 'BI101', '2023-09-01 08:00:00'),
(6, 'Data Visualization with Power BI', 'Creating interactive dashboards and reports', 'BI201', '2023-09-01 08:00:00'),
(7, 'UI Design Principles', 'User interface design fundamentals', 'UIUX101', '2023-09-01 08:00:00'),
(8, 'Mobile App Testing', 'Testing methodologies for mobile applications', 'TEST101', '2023-09-01 08:00:00'),
(9, 'Digital Marketing Strategy', 'Social media and content marketing', 'MKT101', '2023-09-01 08:00:00');

SET IDENTITY_INSERT Courses OFF;

-- Topics
SET IDENTITY_INSERT Topics ON;

INSERT INTO Topics (ID, Name, Description, Created_At) VALUES
(1, 'HTML and CSS Basics', 'Fundamental web technologies', '2023-09-01 08:00:00'),
(2, 'JavaScript ES6+', 'Modern JavaScript programming', '2023-09-01 08:00:00'),
(3, 'React Hooks', 'State management with React Hooks', '2023-09-01 08:00:00'),
(4, 'RESTful APIs', 'API design and implementation', '2023-09-01 08:00:00'),
(5, 'Network Protocols', 'TCP/IP, HTTP, and security protocols', '2023-09-01 08:00:00'),
(6, 'Cryptography Basics', 'Encryption and hashing algorithms', '2023-09-01 08:00:00'),
(7, 'SQL Queries', 'Writing efficient SQL statements', '2023-09-01 08:00:00'),
(8, 'Data Modeling', 'Designing relational schemas', '2023-09-01 08:00:00'),
(9, 'Wireframing', 'Creating UI wireframes and mockups', '2023-09-01 08:00:00'),
(10, 'User Research', 'Understanding user needs and behavior', '2023-09-01 08:00:00');

SET IDENTITY_INSERT Topics OFF;

-- Exams
--SET IDENTITY_INSERT Exams ON;

--INSERT INTO Exams (ID, Name, Total_Marks, Attempts_Limit, Duration_Minutes, Created_At) VALUES
--(1, 'Midterm Exam - Full Stack Web Development', 50, 2, 90, '2024-10-15 08:00:00'),
--(2, 'Final Exam - Full Stack Web Development', 100, 1, 120, '2024-12-20 08:00:00'),
--(3, 'Quiz - React and Node.js', 30, 3, 45, '2024-11-01 08:00:00'),
--(4, 'Midterm Exam - Network Security', 50, 2, 90, '2024-11-15 08:00:00'),
--(5, 'Final Exam - Ethical Hacking', 100, 1, 120, '2024-12-22 08:00:00'),
--(6, 'Quiz - SQL and Database Design', 40, 2, 60, '2024-10-20 08:00:00'),
--(7, 'Final Exam - UI Design Principles', 100, 1, 120, '2024-12-18 08:00:00');

--SET IDENTITY_INSERT Exams OFF;

-- Questions
--SET IDENTITY_INSERT Questions ON;

--INSERT INTO Questions (ID, Content, Points, Type, Created_At) VALUES
--(1, 'What is the correct syntax to create a function in JavaScript?', 5, 'MCQ', '2024-09-15 08:00:00'),
--(2, 'CSS Grid is better than Flexbox for all layout scenarios', 3, 'TrueFalse', '2024-09-15 08:15:00'),
--(3, 'Which HTTP method is used to update an existing resource?', 5, 'MCQ', '2024-09-16 08:00:00'),
--(4, 'React components must always have a render method', 3, 'TrueFalse', '2024-09-16 08:15:00'),
--(5, 'Which port does HTTPS use by default?', 5, 'MCQ', '2024-09-17 08:00:00'),
--(6, 'SSL and TLS are the same protocol', 3, 'TrueFalse', '2024-09-18 08:00:00'),
--(7, 'What does SQL stand for?', 5, 'MCQ', '2024-09-19 08:00:00'),
--(8, 'Which SQL clause is used to filter results?', 5, 'MCQ', '2024-09-20 08:00:00'),
--(9, 'A foreign key can reference multiple primary keys', 3, 'TrueFalse', '2024-09-21 08:00:00'),
--(10, 'What is the primary goal of user research in UI/UX design?', 5, 'MCQ', '2024-09-22 08:00:00'),
--(11, 'Wireframes should include final color schemes and images', 3, 'TrueFalse', '2024-09-23 08:00:00'),
--(12, 'Which of the following is NOT a principle of ethical hacking?', 5, 'MCQ', '2024-09-24 08:00:00');

--SET IDENTITY_INSERT Questions OFF;

-- Students (No IDENTITY - references Persons)
INSERT INTO Students (ID, Intake) VALUES
(1, 'Intake-46-2025'),
(2, 'Intake-46-2025'),
(3, 'Intake-44-2024'),
(4, 'Intake-43-2023'),
(5, 'Intake-44-2024'),
(6, 'Intake-43-2023'),
(7, 'Intake-44-2024'),
(8, 'Intake-44-2024');

-- Instructors (No IDENTITY - references Persons)
INSERT INTO Instructors (ID, IsExternal) VALUES
(9, 0),
(10, 0),
(11, 1),
(12, 0);

-- Choices
--SET IDENTITY_INSERT Choices ON;

--INSERT INTO Choices (ID, Content, Question_ID) VALUES
--(1, 'function myFunction() {}', 1),
--(2, 'def myFunction():', 1),
--(3, 'function:myFunction() {}', 1),
--(4, 'func myFunction() {}', 1),
--(5, 'True', 2),
--(6, 'False', 2),
--(7, 'PUT', 3),
--(8, 'POST', 3),
--(9, 'GET', 3),
--(10, 'DELETE', 3),
--(11, 'True', 4),
--(12, 'False', 4),
--(13, '80', 5),
--(14, '443', 5),
--(15, '8080', 5),
--(16, '22', 5),
--(17, 'True', 6),
--(18, 'False', 6),
--(19, 'Structured Query Language', 7),
--(20, 'Simple Question Language', 7),
--(21, 'Standard Query Logic', 7),
--(22, 'System Query Language', 7),
--(23, 'WHERE', 8),
--(24, 'FILTER', 8),
--(25, 'HAVING', 8),
--(26, 'SELECT', 8),
--(27, 'True', 9),
--(28, 'False', 9),
--(29, 'Understanding user needs and pain points', 10),
--(30, 'Choosing color palettes', 10),
--(31, 'Writing code', 10),
--(32, 'Creating databases', 10),
--(33, 'True', 11),
--(34, 'False', 11),
--(35, 'Getting written permission before testing', 12),
--(36, 'Hiding your identity from the target', 12),
--(37, 'Documenting all findings', 12),
--(38, 'Respecting user privacy', 12);

--SET IDENTITY_INSERT Choices OFF;

-- Attempts
--SET IDENTITY_INSERT Attempts ON;

--INSERT INTO Attempts (ID, Started_At, Submitted_At, Score, Attempt_Number, Exam_ID, Student_ID) VALUES
--(1, '2024-10-15 09:00:00', '2024-10-15 10:15:00', 42.00, 1, 1, 1),
--(2, '2024-10-15 09:00:00', '2024-10-15 10:20:00', 35.00, 1, 1, 2),
--(3, '2024-10-15 10:00:00', '2024-10-15 11:10:00', 48.00, 2, 1, 1),
--(4, '2024-11-01 09:00:00', '2024-11-01 09:40:00', 25.00, 1, 3, 1),
--(5, '2024-11-01 09:00:00', '2024-11-01 09:38:00', 28.00, 1, 3, 3),
--(6, '2024-11-15 09:00:00', NULL, NULL, 1, 4, 4),
--(7, '2024-12-20 09:00:00', '2024-12-20 10:55:00', 85.00, 1, 2, 1),
--(8, '2024-10-20 10:00:00', '2024-10-20 10:50:00', 35.00, 1, 6, 5);

--SET IDENTITY_INSERT Attempts OFF;

-- Branch_Department (Junction table - no IDENTITY)
INSERT INTO Branch_Department (Branch_ID, Department_ID) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(1, 6),
(1, 7),
(2, 1),
(2, 2),
(2, 5),
(3, 1),
(3, 3),
(3, 7),
(4, 1),
(4, 2),
(4, 4);

-- Branch_Department_Person (Junction table - no IDENTITY)
INSERT INTO Branch_Department_Person (Department_ID, Branch_ID, Person_ID) VALUES
(1, 4, 1),
(1, 4, 2),
(2, 1, 3),
(3, 1, 4),
(1, 2, 5),
(5, 1, 6),
(1, 1, 7),
(4, 1, 8),
(1, 1, 9),
(2, 1, 10),
(6, 1, 11),
(3, 1, 12),
(1, 1, 13);

-- Course_Instructor (Junction table - no IDENTITY)
INSERT INTO Course_Instructor (Instructor_ID, Course_ID) VALUES
(9, 1),
(9, 2),
(10, 3),
(10, 4),
(12, 5),
(12, 6),
(11, 7),
(9, 8),
(10, 9);

-- Course_Topic (Junction table - no IDENTITY)
INSERT INTO Course_Topic (Topic_ID, Course_ID) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 2),
(5, 3),
(6, 3),
(6, 4),
(7, 5),
(8, 5),
(8, 6),
(9, 7),
(10, 7);

-- Course_Department (Junction table - no IDENTITY)
INSERT INTO Course_Department (Course_ID, Department_ID) VALUES
(1, 1),
(2, 1),
(3, 1),
(5, 1),
(3, 2),
(4, 2),
(5, 3),
(6, 3),
(7, 4),
(8, 7),
(9, 5);

-- Course_Student (Junction table - no IDENTITY)
INSERT INTO Course_Student (Course_ID, Student_ID) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 3),
(3, 3),
(3, 4),
(4, 4),
(5, 5),
(5, 6),
(6, 5),
(7, 8),
(8, 7),
(9, 6);

-- Exam_Question (Junction table - no IDENTITY)
--INSERT INTO Exam_Question (Exam_ID, Question_ID, Question_Order) VALUES
--(1, 1, 1),
--(1, 2, 2),
--(1, 3, 3),
--(2, 1, 1),
--(2, 2, 2),
--(2, 3, 3),
--(2, 4, 4),
--(3, 3, 1),
--(3, 4, 2),
--(4, 5, 1),
--(4, 6, 2),
--(5, 5, 1),
--(5, 6, 2),
--(5, 12, 3),
--(6, 7, 1),
--(6, 8, 2),
--(6, 9, 3),
--(7, 10, 1),
--(7, 11, 2);

---- Branch_Course_Department_Exam (Junction table - no IDENTITY)
--INSERT INTO Branch_Course_Department_Exam (Branch_ID, Course_ID, Exam_ID, Department_ID) VALUES
--(1, 1, 1, 1),
--(1, 1, 2, 1),
--(1, 2, 3, 1),
--(1, 3, 4, 2),
--(1, 4, 5, 2),
--(1, 5, 6, 3),
--(1, 7, 7, 4),
--(2, 1, 1, 1),
--(2, 3, 4, 2);

---- Model_Answer (No IDENTITY - Choice_ID is PK)
--INSERT INTO Model_Answer (Choice_ID, Question_ID) VALUES
--(1, 1),
--(6, 2),
--(7, 3),
--(12, 4),
--(14, 5),
--(18, 6),
--(19, 7),
--(23, 8),
--(28, 9),
--(29, 10),
--(34, 11),
--(36, 12);

---- Attempt_Response (Junction table - no IDENTITY)
--INSERT INTO Attempt_Response (Question_ID, Attempt_ID, Choice_ID) VALUES
--(1, 1, 1),
--(2, 1, 6),
--(3, 1, 8),
--(1, 2, 2),
--(2, 2, 6),
--(3, 2, 7),
--(1, 3, 1),
--(2, 3, 6),
--(3, 3, 7),
--(3, 4, 7),
--(4, 4, 11),
--(3, 5, 7),
--(4, 5, 12),
--(1, 7, 1),
--(2, 7, 6),
--(3, 7, 7),
--(4, 7, 12),
--(7, 8, 19),
--(8, 8, 23),
--(9, 8, 27);

---- Course_Question_Topic (Junction table - no IDENTITY)
--INSERT INTO Course_Question_Topic (Topic_ID, Course_ID, Question_ID) VALUES
--(2, 1, 1),
--(1, 1, 2),
--(4, 1, 3),
--(3, 2, 3),
--(3, 2, 4),
--(5, 3, 5),
--(6, 3, 6),
--(6, 4, 12),
--(7, 5, 7),
--(7, 5, 8),
--(8, 5, 9),
--(9, 7, 10),
--(10, 7, 11);