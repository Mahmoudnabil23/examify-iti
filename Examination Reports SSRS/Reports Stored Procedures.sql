CREATE OR ALTER PROCEDURE sp_Report_StudentsByDepartment
    @DepartmentID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        p.ID AS StudentID,
        p.Name,
        p.Email,
        s.Intake,
        d.Name AS Department,
        b.Name AS Branch,
        b.Location AS BranchLocation,
        p.Created_At AS EnrollmentDate
    FROM Persons p
    INNER JOIN Students s ON p.ID = s.ID
    INNER JOIN Branch_Department_Person bdp ON p.ID = bdp.Person_ID
    INNER JOIN Departments d ON bdp.Department_ID = d.ID
    INNER JOIN Branches b ON bdp.Branch_ID = b.ID
    WHERE d.ID = @DepartmentID
        AND p.Type = 'Student'
    ORDER BY s.Intake, p.Name
END;
GO
-----------------------------------------------------------

CREATE OR ALTER PROCEDURE sp_Report_StudentGrades
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT DISTINCT
        p.ID AS StudentID,
        p.Name AS StudentName,
        p.Email AS StudentEmail,
        s.Intake AS StudentIntake,
        c.Name AS CourseName,
        c.Code AS CourseCode,
        e.Name AS ExamName,
        a.Attempt_Number,
        a.Score AS StudentScore,
        e.Total_Marks AS TotalMarks,
        CASE 
            WHEN e.Total_Marks > 0 
            THEN CAST((a.Score / e.Total_Marks) * 100 AS DECIMAL(5,2))
            ELSE 0 
        END AS PercentageGrade,
        CASE 
            WHEN (a.Score / e.Total_Marks) * 100 >= 90 THEN 'A+'
            WHEN (a.Score / e.Total_Marks) * 100 >= 85 THEN 'A'
            WHEN (a.Score / e.Total_Marks) * 100 >= 80 THEN 'B+'
            WHEN (a.Score / e.Total_Marks) * 100 >= 75 THEN 'B'
            WHEN (a.Score / e.Total_Marks) * 100 >= 70 THEN 'C+'
            WHEN (a.Score / e.Total_Marks) * 100 >= 65 THEN 'C'
            WHEN (a.Score / e.Total_Marks) * 100 >= 60 THEN 'D'
            ELSE 'F'
        END AS LetterGrade,
        a.Started_At AS ExamDate,
        a.Submitted_At
    FROM Persons p
    INNER JOIN Students s ON p.ID = s.ID
    INNER JOIN Attempts a ON s.ID = a.Student_ID
    INNER JOIN Exams e ON a.Exam_ID = e.ID
    INNER JOIN Branch_Course_Department_Exam bcde ON e.ID = bcde.Exam_ID 
    INNER JOIN Courses c ON bcde.Course_ID = c.ID
    WHERE s.ID = @StudentID
        AND a.Score IS NOT NULL
    ORDER BY c.Name, e.Name, a.Attempt_Number;
END;
GO
sp_Report_StudentGrades 1
GO
SELECT *
FROM Attempts
WHERE Student_ID = 1 
ORDER BY Exam_ID, Attempt_Number;

-----------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_Report_InstructorCourses
    @InstructorID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        p.ID AS InstructorID,
        p.Name AS InstructorName,
        p.Email AS InstructorEmail,
        CASE WHEN i.IsExternal = 1 THEN 'External' ELSE 'Internal' END AS InstructorType,
        c.Name AS CourseName,
        c.Code AS CourseCode,
        c.Description AS CourseDescription,
        COUNT(DISTINCT cs.Student_ID) AS EnrolledStudents,
        COUNT(DISTINCT e.ID) AS TotalExams,
        d.Name AS Department
    FROM Persons p
    INNER JOIN Instructors i ON p.ID = i.ID
    INNER JOIN Course_Instructor ci ON i.ID = ci.Instructor_ID
    INNER JOIN Courses c ON ci.Course_ID = c.ID
    LEFT JOIN Course_Student cs ON c.ID = cs.Course_ID
    LEFT JOIN Branch_Course_Department_Exam bcde ON c.ID = bcde.Course_ID
    LEFT JOIN Exams e ON bcde.Exam_ID = e.ID
    LEFT JOIN Course_Department cd ON c.ID = cd.Course_ID
    LEFT JOIN Departments d ON cd.Department_ID = d.ID
    WHERE i.ID = @InstructorID AND p.Type = 'Instructor'
    GROUP BY 
        p.ID,
        p.Name,
        p.Email, 
        i.IsExternal,
        c.Name, 
        c.Code, 
        c.Description,
        d.Name
    ORDER BY c.Name;
END;
GO
-------------------------------------------------------------------
CREATE OR ALTER PROCEDURE sp_Report_CourseTopics
    @CourseID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        c.Name AS CourseName,
        c.Code AS CourseCode,
        c.Description AS CourseDescription,
        t.Name AS TopicName,
        t.Description AS TopicDescription,
        COUNT(DISTINCT cqt.Question_ID) AS QuestionsCount
    FROM Courses c
    INNER JOIN Course_Topic ct ON c.ID = ct.Course_ID
    INNER JOIN Topics t ON ct.Topic_ID = t.ID
    LEFT JOIN Course_Question_Topic cqt ON t.ID = cqt.Topic_ID AND c.ID = cqt.Course_ID
    WHERE c.ID = @CourseID
    GROUP BY 
        c.Name,
        c.Code,
        c.Description,
        t.Name,
        t.Description
    ORDER BY t.Name;
END;
GO

-----------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_Report_GetExamQuestionsWithChoices
    @ExamID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        e.ID AS ExamID,
        e.Name AS ExamName,
        q.ID AS QuestionID,
        q.Content AS QuestionContent,
        q.Type AS QuestionType,
        q.Points AS QuestionPoints,
        eq.Question_Order,
        c.ID AS ChoiceID,
        c.Content AS ChoiceContent
    FROM 
        Exams e
    INNER JOIN 
        Exam_Question eq ON e.ID = eq.Exam_ID
    INNER JOIN 
        Questions q ON eq.Question_ID = q.ID
    LEFT JOIN 
        Choices c ON q.ID = c.Question_ID
    WHERE 
        e.ID = @ExamID
    ORDER BY 
        eq.Question_Order ASC, q.ID ASC, c.ID ASC;
END;
GO

-----------------------------------------------------------
CREATE OR ALTER PROCEDURE SP_Report_GetStudentExamAnswers
    @ExamID INT,
    @StudentID INT
AS
BEGIN
    SET NOCOUNT ON;


    DECLARE @AttemptID INT;
    SELECT TOP 1 @AttemptID = ID 
    FROM Attempts 
    WHERE Exam_ID = @ExamID AND Student_ID = @StudentID
    ORDER BY ID DESC;

    SELECT 
        e.Name AS ExamName,
        p.Name AS StudentName,
        p.Email AS StudentEmail,
        q.ID AS QuestionID,
        q.Content AS QuestionContent,
        q.Type AS QuestionType,
        q.Points AS QuestionPoints,
        eq.Question_Order,
        c.ID AS ChoiceID,
        c.Content AS ChoiceContent,
        

        CASE 
            WHEN ar.Choice_ID IS NOT NULL THEN 1 
            ELSE 0 
        END AS IsSelected,


        CASE 
            WHEN ma.Choice_ID IS NOT NULL THEN 1 
            ELSE 0 
        END AS IsCorrectAnswer,
        (
            SELECT STRING_AGG(c2.Content, ', ') WITHIN GROUP (ORDER BY c2.ID)
            FROM Model_Answer ma2
            INNER JOIN Choices c2 ON ma2.Choice_ID = c2.ID
            WHERE ma2.Question_ID = q.ID
        ) AS RightAnswerText
    FROM 
        Exams e
    INNER JOIN 
        Students s ON s.ID = @StudentID
    INNER JOIN 
        Persons p ON p.ID = s.ID
    INNER JOIN 
        Exam_Question eq ON e.ID = eq.Exam_ID
    INNER JOIN 
        Questions q ON eq.Question_ID = q.ID
    LEFT JOIN 
        Choices c ON q.ID = c.Question_ID

    LEFT JOIN 
        Attempt_Response ar ON ar.Attempt_ID = @AttemptID 
                            AND ar.Question_ID = q.ID 
                            AND ar.Choice_ID = c.ID
    LEFT JOIN 
        Model_Answer ma ON ma.Question_ID = q.ID 
                        AND ma.Choice_ID = c.ID
    WHERE 
        e.ID = @ExamID
    ORDER BY 
        eq.Question_Order ASC, q.ID ASC, c.ID ASC;
END;
GO
