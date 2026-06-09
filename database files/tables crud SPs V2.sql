-- =============================================
-- PERSONS TABLE
-- =============================================

-- Insert Person
CREATE PROCEDURE sp_Insert_Person
	@Name NVARCHAR(200),
    @Password NVARCHAR(500),
    @Email NVARCHAR(255),
    @Type NVARCHAR(50),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        INSERT INTO Persons (Name, Password, Email, Type, Created_At)
        VALUES (@Name, @Password, @Email, @Type, @Created_At);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Person(s)
CREATE PROCEDURE sp_Select_Person
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Password, Email, Type, Created_At
            FROM Persons;
        END
        ELSE
        BEGIN
            SELECT ID, Password, Email, Type, Created_At
            FROM Persons
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Person
CREATE PROCEDURE sp_Update_Person
    @ID INT,
	@Name VARCHAR(200),
    @Password NVARCHAR(500),
    @Email NVARCHAR(255),
    @Type NVARCHAR(50),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Persons WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Person not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Persons
        SET Password = @Password,
			Name = @Name,
            Email = @Email,
            Type = @Type,
            Created_At = @Created_At
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Person
CREATE PROCEDURE sp_Delete_Person
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Persons WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Person not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Persons
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- DEPARTMENTS TABLE
-- =============================================

-- Insert Department
CREATE PROCEDURE sp_Insert_Department
    @Name NVARCHAR(255),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        INSERT INTO Departments (Name, Created_At)
        VALUES (@Name, @Created_At);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Department(s)
CREATE PROCEDURE sp_Select_Department
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Created_At
            FROM Departments;
        END
        ELSE
        BEGIN
            SELECT ID, Name, Created_At
            FROM Departments
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Department
CREATE PROCEDURE sp_Update_Department
    @ID INT,
    @Name NVARCHAR(255),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Departments
        SET Name = @Name,
            Created_At = @Created_At
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Department
CREATE PROCEDURE sp_Delete_Department
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Departments
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- BRANCHES TABLE
-- =============================================

-- Insert Branch
CREATE PROCEDURE sp_Insert_Branch
    @Name NVARCHAR(255),
    @Location NVARCHAR(255),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        INSERT INTO Branches (Name, Location, Created_At)
        VALUES (@Name, @Location, @Created_At);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Branch(es)
CREATE PROCEDURE sp_Select_Branch
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Location, Created_At
            FROM Branches;
        END
        ELSE
        BEGIN
            SELECT ID, Name, Location, Created_At
            FROM Branches
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Branch
CREATE PROCEDURE sp_Update_Branch
    @ID INT,
    @Name NVARCHAR(255),
    @Location NVARCHAR(255),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branches WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Branches
        SET Name = @Name,
            Location = @Location,
            Created_At = @Created_At
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Branch
CREATE PROCEDURE sp_Delete_Branch
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branches WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Branches
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSES TABLE
-- =============================================

-- Insert Course
CREATE PROCEDURE sp_Insert_Course
    @Name NVARCHAR(255),
    @Description NVARCHAR(MAX),
    @Created_At DATETIME2,
    @Code NVARCHAR(50)
AS
BEGIN
    BEGIN TRY
        INSERT INTO Courses (Name, Description, Created_At, Code)
        VALUES (@Name, @Description, @Created_At, @Code);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course(s)
CREATE PROCEDURE sp_Select_Course
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Description, Created_At, Code
            FROM Courses;
        END
        ELSE
        BEGIN
            SELECT ID, Name, Description, Created_At, Code
            FROM Courses
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course
CREATE PROCEDURE sp_Update_Course
    @ID INT,
    @Name NVARCHAR(255),
    @Description NVARCHAR(MAX),
    @Created_At DATETIME2,
    @Code NVARCHAR(50)
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Courses
        SET Name = @Name,
            Description = @Description,
            Created_At = @Created_At,
            Code = @Code
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course
CREATE PROCEDURE sp_Delete_Course
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Courses
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- TOPICS TABLE
-- =============================================

-- Insert Topic
CREATE PROCEDURE sp_Insert_Topic
    @Name NVARCHAR(255),
    @Created_At DATETIME2,
    @Description NVARCHAR(MAX)
AS
BEGIN
    BEGIN TRY
        INSERT INTO Topics (Name, Created_At, Description)
        VALUES (@Name, @Created_At, @Description);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Topic(s)
CREATE PROCEDURE sp_Select_Topic
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Created_At, Description
            FROM Topics;
        END
        ELSE
        BEGIN
            SELECT ID, Name, Created_At, Description
            FROM Topics
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Topic
CREATE PROCEDURE sp_Update_Topic
    @ID INT,
    @Name NVARCHAR(255),
    @Created_At DATETIME2,
    @Description NVARCHAR(MAX)
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topics WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Topics
        SET Name = @Name,
            Created_At = @Created_At,
            Description = @Description
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Topic
CREATE PROCEDURE sp_Delete_Topic
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topics WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Topics
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- EXAMS TABLE
-- =============================================

-- Insert Exam
CREATE PROCEDURE sp_Insert_Exam
    @Name NVARCHAR(255),
    @Created_At DATETIME2,
    @Total_Marks INT,
    @Attempts_Limit INT,
    @Duration_Minutes INT
AS
BEGIN
    BEGIN TRY
        INSERT INTO Exams (Name, Created_At, Total_Marks, Attempts_Limit, Duration_Minutes)
        VALUES (@Name, @Created_At, @Total_Marks, @Attempts_Limit, @Duration_Minutes);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Exam(s)
CREATE PROCEDURE sp_Select_Exam
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Name, Created_At, Total_Marks, Attempts_Limit, Duration_Minutes
            FROM Exams;
        END
        ELSE
        BEGIN
            SELECT ID, Name, Created_At, Total_Marks, Attempts_Limit, Duration_Minutes
            FROM Exams
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Exam
CREATE PROCEDURE sp_Update_Exam
    @ID INT,
    @Name NVARCHAR(255),
    @Created_At DATETIME2,
    @Total_Marks INT,
    @Attempts_Limit INT,
    @Duration_Minutes INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Exams
        SET Name = @Name,
            Created_At = @Created_At,
            Total_Marks = @Total_Marks,
            Attempts_Limit = @Attempts_Limit,
            Duration_Minutes = @Duration_Minutes
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Exam
CREATE PROCEDURE sp_Delete_Exam
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Exams
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- QUESTIONS TABLE
-- =============================================

-- Insert Question
CREATE PROCEDURE sp_Insert_Question
    @Content NVARCHAR(MAX),
    @Points INT,
    @Type NVARCHAR(50),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        INSERT INTO Questions (Content, Points, Type, Created_At)
        VALUES (@Content, @Points, @Type, @Created_At);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Question(s)
CREATE PROCEDURE sp_Select_Question
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Content, Points, Type, Created_At
            FROM Questions;
        END
        ELSE
        BEGIN
            SELECT ID, Content, Points, Type, Created_At
            FROM Questions
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Question
CREATE PROCEDURE sp_Update_Question
    @ID INT,
    @Content NVARCHAR(MAX),
    @Points INT,
    @Type NVARCHAR(50),
    @Created_At DATETIME2
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Questions
        SET Content = @Content,
            Points = @Points,
            Type = @Type,
            Created_At = @Created_At
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Question
CREATE PROCEDURE sp_Delete_Question
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Questions
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- STUDENTS TABLE
-- =============================================

-- Insert Student
CREATE PROCEDURE sp_Insert_Student
    @ID INT,
    @Intake NVARCHAR(50)
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Persons WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Person not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Students (ID, Intake)
        VALUES (@ID, @Intake);
        
        SELECT @ID AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Student(s)
CREATE PROCEDURE sp_Select_Student
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Intake
            FROM Students;
        END
        ELSE
        BEGIN
            SELECT ID, Intake
            FROM Students
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Student
CREATE PROCEDURE sp_Update_Student
    @ID INT,
    @Intake NVARCHAR(50)
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Student not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Students
        SET Intake = @Intake
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Student
CREATE PROCEDURE sp_Delete_Student
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Student not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Students
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- INSTRUCTORS TABLE
-- =============================================

-- Insert Instructor
CREATE PROCEDURE sp_Insert_Instructor
    @ID INT,
    @IsExternal BIT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Persons WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Person not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Instructors (ID, IsExternal)
        VALUES (@ID, @IsExternal);
        
        SELECT @ID AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Instructor(s)
CREATE PROCEDURE sp_Select_Instructor
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, IsExternal
            FROM Instructors;
        END
        ELSE
        BEGIN
            SELECT ID, IsExternal
            FROM Instructors
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Instructor
CREATE PROCEDURE sp_Update_Instructor
    @ID INT,
    @IsExternal BIT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Instructors WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Instructor not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Instructors
        SET IsExternal = @IsExternal
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Instructor
CREATE PROCEDURE sp_Delete_Instructor
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Instructors WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Instructor not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Instructors
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- CHOICES TABLE
-- =============================================

-- Insert Choice
CREATE PROCEDURE sp_Insert_Choice
    @Content NVARCHAR(MAX),
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Choices (Content, Question_ID)
        VALUES (@Content, @Question_ID);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Choice(s)
CREATE PROCEDURE sp_Select_Choice
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Content, Question_ID
            FROM Choices;
        END
        ELSE
        BEGIN
            SELECT ID, Content, Question_ID
            FROM Choices
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Choice
CREATE PROCEDURE sp_Update_Choice
    @ID INT,
    @Content NVARCHAR(MAX),
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Choices WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Choice not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Choices
        SET Content = @Content,
            Question_ID = @Question_ID
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Choice
CREATE PROCEDURE sp_Delete_Choice
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Choices WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Choice not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Choices
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- ATTEMPTS TABLE
-- =============================================

-- Insert Attempt
CREATE PROCEDURE sp_Insert_Attempt
    @Started_At DATETIME2,
    @Submitted_At DATETIME2,
    @Score DECIMAL(10,2),
    @Attempt_Number INT,
    @Exam_ID INT,
    @Student_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @Exam_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @Student_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Student not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Attempts (Started_At, Submitted_At, Score, Attempt_Number, Exam_ID, Student_ID)
        VALUES (@Started_At, @Submitted_At, @Score, @Attempt_Number, @Exam_ID, @Student_ID);
        
        SELECT SCOPE_IDENTITY() AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Attempt(s)
CREATE PROCEDURE sp_Select_Attempt
    @ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @ID IS NULL
        BEGIN
            SELECT ID, Started_At, Submitted_At, Score, Attempt_Number, Exam_ID, Student_ID
            FROM Attempts;
        END
        ELSE
        BEGIN
            SELECT ID, Started_At, Submitted_At, Score, Attempt_Number, Exam_ID, Student_ID
            FROM Attempts
            WHERE ID = @ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Attempt
CREATE PROCEDURE sp_Update_Attempt
    @ID INT,
    @Started_At DATETIME2,
    @Submitted_At DATETIME2,
    @Score DECIMAL(10,2),
    @Attempt_Number INT,
    @Exam_ID INT,
    @Student_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Attempts WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Attempt not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @Exam_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @Student_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Student not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Attempts
        SET Started_At = @Started_At,
            Submitted_At = @Submitted_At,
            Score = @Score,
            Attempt_Number = @Attempt_Number,
            Exam_ID = @Exam_ID,
            Student_ID = @Student_ID
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Attempt
CREATE PROCEDURE sp_Delete_Attempt
    @ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Attempts WHERE ID = @ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Attempt not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Attempts
        WHERE ID = @ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- BRANCH_DEPARTMENT TABLE
-- =============================================

-- Insert Branch_Department
CREATE PROCEDURE sp_Insert_Branch_Department
    @Branch_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branches WHERE ID = @Branch_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Branch_Department (Branch_ID, Department_ID)
        VALUES (@Branch_ID, @Department_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Branch_Department
CREATE PROCEDURE sp_Select_Branch_Department
    @Branch_ID INT = NULL,
    @Department_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Branch_ID IS NULL AND @Department_ID IS NULL
        BEGIN
            SELECT Branch_ID, Department_ID
            FROM Branch_Department;
        END
        ELSE
        BEGIN
            SELECT Branch_ID, Department_ID
            FROM Branch_Department
            WHERE (@Branch_ID IS NULL OR Branch_ID = @Branch_ID)
              AND (@Department_ID IS NULL OR Department_ID = @Department_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Branch_Department
CREATE PROCEDURE sp_Update_Branch_Department
    @Branch_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Department WHERE Branch_ID = @Branch_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Department not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Branch_Department
        SET Branch_ID = @Branch_ID,
            Department_ID = @Department_ID
        WHERE Branch_ID = @Branch_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Branch_Department
CREATE PROCEDURE sp_Delete_Branch_Department
    @Branch_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Department WHERE Branch_ID = @Branch_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Department not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Branch_Department
        WHERE Branch_ID = @Branch_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- BRANCH_DEPARTMENT_PERSON TABLE
-- =============================================

-- Insert Branch_Department_Person
CREATE PROCEDURE sp_Insert_Branch_Department_Person
    @Department_ID INT,
    @Branch_ID INT,
    @Person_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Branches WHERE ID = @Branch_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Persons WHERE ID = @Person_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Person not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Branch_Department_Person (Department_ID, Branch_ID, Person_ID)
        VALUES (@Department_ID, @Branch_ID, @Person_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Branch_Department_Person
CREATE PROCEDURE sp_Select_Branch_Department_Person
    @Department_ID INT = NULL,
    @Branch_ID INT = NULL,
    @Person_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Department_ID IS NULL AND @Branch_ID IS NULL AND @Person_ID IS NULL
        BEGIN
            SELECT Department_ID, Branch_ID, Person_ID
            FROM Branch_Department_Person;
        END
        ELSE
        BEGIN
            SELECT Department_ID, Branch_ID, Person_ID
            FROM Branch_Department_Person
            WHERE (@Department_ID IS NULL OR Department_ID = @Department_ID)
              AND (@Branch_ID IS NULL OR Branch_ID = @Branch_ID)
              AND (@Person_ID IS NULL OR Person_ID = @Person_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Branch_Department_Person
CREATE PROCEDURE sp_Update_Branch_Department_Person
    @Department_ID INT,
    @Branch_ID INT,
    @Person_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Department_Person WHERE Department_ID = @Department_ID AND Branch_ID = @Branch_ID AND Person_ID = @Person_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Department_Person not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Branch_Department_Person
        SET Department_ID = @Department_ID,
            Branch_ID = @Branch_ID,
            Person_ID = @Person_ID
        WHERE Department_ID = @Department_ID
          AND Branch_ID = @Branch_ID
          AND Person_ID = @Person_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Branch_Department_Person
CREATE PROCEDURE sp_Delete_Branch_Department_Person
    @Department_ID INT,
    @Branch_ID INT,
    @Person_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Department_Person WHERE Department_ID = @Department_ID AND Branch_ID = @Branch_ID AND Person_ID = @Person_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Department_Person not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Branch_Department_Person
        WHERE Department_ID = @Department_ID
          AND Branch_ID = @Branch_ID
          AND Person_ID = @Person_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSE_INSTRUCTOR TABLE
-- =============================================

-- Insert Course_Instructor
CREATE PROCEDURE sp_Insert_Course_Instructor
    @Instructor_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Instructors WHERE ID = @Instructor_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Instructor not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Course_Instructor (Instructor_ID, Course_ID)
        VALUES (@Instructor_ID, @Course_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course_Instructor
CREATE PROCEDURE sp_Select_Course_Instructor
    @Instructor_ID INT = NULL,
    @Course_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Instructor_ID IS NULL AND @Course_ID IS NULL
        BEGIN
            SELECT Instructor_ID, Course_ID
            FROM Course_Instructor;
        END
        ELSE
        BEGIN
            SELECT Instructor_ID, Course_ID
            FROM Course_Instructor
            WHERE (@Instructor_ID IS NULL OR Instructor_ID = @Instructor_ID)
              AND (@Course_ID IS NULL OR Course_ID = @Course_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course_Instructor
CREATE PROCEDURE sp_Update_Course_Instructor
    @Instructor_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Instructor WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Instructor not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Course_Instructor
        SET Instructor_ID = @Instructor_ID,
            Course_ID = @Course_ID
        WHERE Instructor_ID = @Instructor_ID
          AND Course_ID = @Course_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course_Instructor
CREATE PROCEDURE sp_Delete_Course_Instructor
    @Instructor_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Instructor WHERE Instructor_ID = @Instructor_ID AND Course_ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Instructor not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Course_Instructor
        WHERE Instructor_ID = @Instructor_ID
          AND Course_ID = @Course_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSE_TOPIC TABLE
-- =============================================

-- Insert Course_Topic
CREATE PROCEDURE sp_Insert_Course_Topic
    @Topic_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topics WHERE ID = @Topic_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Course_Topic (Topic_ID, Course_ID)
        VALUES (@Topic_ID, @Course_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course_Topic
CREATE PROCEDURE sp_Select_Course_Topic
    @Topic_ID INT = NULL,
    @Course_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Topic_ID IS NULL AND @Course_ID IS NULL
        BEGIN
            SELECT Topic_ID, Course_ID
            FROM Course_Topic;
        END
        ELSE
        BEGIN
            SELECT Topic_ID, Course_ID
            FROM Course_Topic
            WHERE (@Topic_ID IS NULL OR Topic_ID = @Topic_ID)
              AND (@Course_ID IS NULL OR Course_ID = @Course_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course_Topic
CREATE PROCEDURE sp_Update_Course_Topic
    @Topic_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Topic WHERE Topic_ID = @Topic_ID AND Course_ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Course_Topic
        SET Topic_ID = @Topic_ID,
            Course_ID = @Course_ID
        WHERE Topic_ID = @Topic_ID
          AND Course_ID = @Course_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course_Topic
CREATE PROCEDURE sp_Delete_Course_Topic
    @Topic_ID INT,
    @Course_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Topic WHERE Topic_ID = @Topic_ID AND Course_ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Course_Topic
        WHERE Topic_ID = @Topic_ID
          AND Course_ID = @Course_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSE_DEPARTMENT TABLE
-- =============================================

-- Insert Course_Department
CREATE PROCEDURE sp_Insert_Course_Department
    @Course_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Course_Department (Course_ID, Department_ID)
        VALUES (@Course_ID, @Department_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course_Department
CREATE PROCEDURE sp_Select_Course_Department
    @Course_ID INT = NULL,
    @Department_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Course_ID IS NULL AND @Department_ID IS NULL
        BEGIN
            SELECT Course_ID, Department_ID
            FROM Course_Department;
        END
        ELSE
        BEGIN
            SELECT Course_ID, Department_ID
            FROM Course_Department
            WHERE (@Course_ID IS NULL OR Course_ID = @Course_ID)
              AND (@Department_ID IS NULL OR Department_ID = @Department_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course_Department
CREATE PROCEDURE sp_Update_Course_Department
    @Course_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Department WHERE Course_ID = @Course_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Department not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Course_Department
        SET Course_ID = @Course_ID,
            Department_ID = @Department_ID
        WHERE Course_ID = @Course_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course_Department
CREATE PROCEDURE sp_Delete_Course_Department
    @Course_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Department WHERE Course_ID = @Course_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Department not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Course_Department
        WHERE Course_ID = @Course_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSE_STUDENT TABLE
-- =============================================

-- Insert Course_Student
CREATE PROCEDURE sp_Insert_Course_Student
    @Course_ID INT,
    @Student_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @Student_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Student not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Course_Student (Course_ID, Student_ID)
        VALUES (@Course_ID, @Student_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course_Student
CREATE PROCEDURE sp_Select_Course_Student
    @Course_ID INT = NULL,
    @Student_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Course_ID IS NULL AND @Student_ID IS NULL
        BEGIN
            SELECT Course_ID, Student_ID
            FROM Course_Student;
        END
        ELSE
        BEGIN
            SELECT Course_ID, Student_ID
            FROM Course_Student
            WHERE (@Course_ID IS NULL OR Course_ID = @Course_ID)
              AND (@Student_ID IS NULL OR Student_ID = @Student_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course_Student
CREATE PROCEDURE sp_Update_Course_Student
    @Course_ID INT,
    @Student_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Student WHERE Course_ID = @Course_ID AND Student_ID = @Student_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Student not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Course_Student
        SET Course_ID = @Course_ID,
            Student_ID = @Student_ID
        WHERE Course_ID = @Course_ID
          AND Student_ID = @Student_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course_Student
CREATE PROCEDURE sp_Delete_Course_Student
    @Course_ID INT,
    @Student_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Student WHERE Course_ID = @Course_ID AND Student_ID = @Student_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Student not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Course_Student
        WHERE Course_ID = @Course_ID
          AND Student_ID = @Student_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- EXAM_QUESTION TABLE
-- =============================================

-- Insert Exam_Question
CREATE PROCEDURE sp_Insert_Exam_Question
    @Exam_ID INT,
    @Question_ID INT,
    @Question_Order INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @Exam_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Exam_Question (Exam_ID, Question_ID, Question_Order)
        VALUES (@Exam_ID, @Question_ID, @Question_Order);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Exam_Question
CREATE PROCEDURE sp_Select_Exam_Question
    @Exam_ID INT = NULL,
    @Question_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Exam_ID IS NULL AND @Question_ID IS NULL
        BEGIN
            SELECT Exam_ID, Question_ID, Question_Order
            FROM Exam_Question;
        END
        ELSE
        BEGIN
            SELECT Exam_ID, Question_ID, Question_Order
            FROM Exam_Question
            WHERE (@Exam_ID IS NULL OR Exam_ID = @Exam_ID)
              AND (@Question_ID IS NULL OR Question_ID = @Question_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Exam_Question
CREATE PROCEDURE sp_Update_Exam_Question
    @Exam_ID INT,
    @Question_ID INT,
    @Question_Order INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exam_Question WHERE Exam_ID = @Exam_ID AND Question_ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam_Question not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Exam_Question
        SET Question_Order = @Question_Order
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Exam_Question
CREATE PROCEDURE sp_Delete_Exam_Question
    @Exam_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exam_Question WHERE Exam_ID = @Exam_ID AND Question_ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam_Question not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Exam_Question
        WHERE Exam_ID = @Exam_ID
          AND Question_ID = @Question_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- BRANCH_COURSE_DEPARTMENT_EXAM TABLE
-- =============================================

-- Insert Branch_Course_Department_Exam
CREATE PROCEDURE sp_Insert_Branch_Course_Department_Exam
    @Branch_ID INT,
    @Course_ID INT,
    @Exam_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branches WHERE ID = @Branch_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @Exam_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Departments WHERE ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Department not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Branch_Course_Department_Exam (Branch_ID, Course_ID, Exam_ID, Department_ID)
        VALUES (@Branch_ID, @Course_ID, @Exam_ID, @Department_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Branch_Course_Department_Exam
CREATE PROCEDURE sp_Select_Branch_Course_Department_Exam
    @Branch_ID INT = NULL,
    @Course_ID INT = NULL,
    @Exam_ID INT = NULL,
    @Department_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Branch_ID IS NULL AND @Course_ID IS NULL AND @Exam_ID IS NULL AND @Department_ID IS NULL
        BEGIN
            SELECT Branch_ID, Course_ID, Exam_ID, Department_ID
            FROM Branch_Course_Department_Exam;
        END
        ELSE
        BEGIN
            SELECT Branch_ID, Course_ID, Exam_ID, Department_ID
            FROM Branch_Course_Department_Exam
            WHERE (@Branch_ID IS NULL OR Branch_ID = @Branch_ID)
              AND (@Course_ID IS NULL OR Course_ID = @Course_ID)
              AND (@Exam_ID IS NULL OR Exam_ID = @Exam_ID)
              AND (@Department_ID IS NULL OR Department_ID = @Department_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Branch_Course_Department_Exam
CREATE PROCEDURE sp_Update_Branch_Course_Department_Exam
    @Branch_ID INT,
    @Course_ID INT,
    @Exam_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Course_Department_Exam WHERE Branch_ID = @Branch_ID AND Course_ID = @Course_ID AND Exam_ID = @Exam_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Course_Department_Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Branch_Course_Department_Exam
        SET Branch_ID = @Branch_ID,
            Course_ID = @Course_ID,
            Exam_ID = @Exam_ID,
            Department_ID = @Department_ID
        WHERE Branch_ID = @Branch_ID
          AND Course_ID = @Course_ID
          AND Exam_ID = @Exam_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Branch_Course_Department_Exam
CREATE PROCEDURE sp_Delete_Branch_Course_Department_Exam
    @Branch_ID INT,
    @Course_ID INT,
    @Exam_ID INT,
    @Department_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Branch_Course_Department_Exam WHERE Branch_ID = @Branch_ID AND Course_ID = @Course_ID AND Exam_ID = @Exam_ID AND Department_ID = @Department_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Branch_Course_Department_Exam not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Branch_Course_Department_Exam
        WHERE Branch_ID = @Branch_ID
          AND Course_ID = @Course_ID
          AND Exam_ID = @Exam_ID
          AND Department_ID = @Department_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- MODEL_ANSWER TABLE
-- =============================================

-- Insert Model_Answer
CREATE PROCEDURE sp_Insert_Model_Answer
    @Choice_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Choices WHERE ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Choice not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Model_Answer (Choice_ID, Question_ID)
        VALUES (@Choice_ID, @Question_ID);
        
        SELECT @Choice_ID AS NewID;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Model_Answer
CREATE PROCEDURE sp_Select_Model_Answer
    @Choice_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Choice_ID IS NULL
        BEGIN
            SELECT Choice_ID, Question_ID
            FROM Model_Answer;
        END
        ELSE
        BEGIN
            SELECT Choice_ID, Question_ID
            FROM Model_Answer
            WHERE Choice_ID = @Choice_ID;
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Model_Answer
CREATE PROCEDURE sp_Update_Model_Answer
    @Choice_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Model_Answer WHERE Choice_ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Model_Answer not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Model_Answer
        SET Question_ID = @Question_ID
        WHERE Choice_ID = @Choice_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Model_Answer
CREATE PROCEDURE sp_Delete_Model_Answer
    @Choice_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Model_Answer WHERE Choice_ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Model_Answer not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Model_Answer
        WHERE Choice_ID = @Choice_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- ATTEMPT_RESPONSE TABLE
-- =============================================

-- Insert Attempt_Response
CREATE PROCEDURE sp_Insert_Attempt_Response
    @Question_ID INT,
    @Attempt_ID INT,
    @Choice_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Attempts WHERE ID = @Attempt_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Attempt not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Choices WHERE ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Choice not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Attempt_Response (Question_ID, Attempt_ID, Choice_ID)
        VALUES (@Question_ID, @Attempt_ID, @Choice_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Attempt_Response
CREATE PROCEDURE sp_Select_Attempt_Response
    @Question_ID INT = NULL,
    @Attempt_ID INT = NULL,
    @Choice_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Question_ID IS NULL AND @Attempt_ID IS NULL AND @Choice_ID IS NULL
        BEGIN
            SELECT Question_ID, Attempt_ID, Choice_ID
            FROM Attempt_Response;
        END
        ELSE
        BEGIN
            SELECT Question_ID, Attempt_ID, Choice_ID
            FROM Attempt_Response
            WHERE (@Question_ID IS NULL OR Question_ID = @Question_ID)
              AND (@Attempt_ID IS NULL OR Attempt_ID = @Attempt_ID)
              AND (@Choice_ID IS NULL OR Choice_ID = @Choice_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Attempt_Response
CREATE PROCEDURE sp_Update_Attempt_Response
    @Question_ID INT,
    @Attempt_ID INT,
    @Choice_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Attempt_Response WHERE Question_ID = @Question_ID AND Attempt_ID = @Attempt_ID AND Choice_ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Attempt_Response not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Attempt_Response
        SET Question_ID = @Question_ID,
            Attempt_ID = @Attempt_ID,
            Choice_ID = @Choice_ID
        WHERE Question_ID = @Question_ID
          AND Attempt_ID = @Attempt_ID
          AND Choice_ID = @Choice_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Attempt_Response
CREATE PROCEDURE sp_Delete_Attempt_Response
    @Question_ID INT,
    @Attempt_ID INT,
    @Choice_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Attempt_Response WHERE Question_ID = @Question_ID AND Attempt_ID = @Attempt_ID AND Choice_ID = @Choice_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Attempt_Response not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Attempt_Response
        WHERE Question_ID = @Question_ID
          AND Attempt_ID = @Attempt_ID
          AND Choice_ID = @Choice_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- =============================================
-- COURSE_QUESTION_TOPIC TABLE
-- =============================================

-- Insert Course_Question_Topic
CREATE PROCEDURE sp_Insert_Course_Question_Topic
    @Topic_ID INT,
    @Course_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Topics WHERE ID = @Topic_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Courses WHERE ID = @Course_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course not found' AS ErrorMessage;
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Questions WHERE ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Question not found' AS ErrorMessage;
            RETURN;
        END
        
        INSERT INTO Course_Question_Topic (Topic_ID, Course_ID, Question_ID)
        VALUES (@Topic_ID, @Course_ID, @Question_ID);
        
        SELECT 1 AS Success;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Select Course_Question_Topic
CREATE PROCEDURE sp_Select_Course_Question_Topic
    @Topic_ID INT = NULL,
    @Course_ID INT = NULL,
    @Question_ID INT = NULL
AS
BEGIN
    BEGIN TRY
        IF @Topic_ID IS NULL AND @Course_ID IS NULL AND @Question_ID IS NULL
        BEGIN
            SELECT Topic_ID, Course_ID, Question_ID
            FROM Course_Question_Topic;
        END
        ELSE
        BEGIN
            SELECT Topic_ID, Course_ID, Question_ID
            FROM Course_Question_Topic
            WHERE (@Topic_ID IS NULL OR Topic_ID = @Topic_ID)
              AND (@Course_ID IS NULL OR Course_ID = @Course_ID)
              AND (@Question_ID IS NULL OR Question_ID = @Question_ID);
        END
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Update Course_Question_Topic
CREATE PROCEDURE sp_Update_Course_Question_Topic
    @Topic_ID INT,
    @Course_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Question_Topic WHERE Topic_ID = @Topic_ID AND Course_ID = @Course_ID AND Question_ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Question_Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        UPDATE Course_Question_Topic
        SET Topic_ID = @Topic_ID,
            Course_ID = @Course_ID,
            Question_ID = @Question_ID
        WHERE Topic_ID = @Topic_ID
          AND Course_ID = @Course_ID
          AND Question_ID = @Question_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO

-- Delete Course_Question_Topic
CREATE PROCEDURE sp_Delete_Course_Question_Topic
    @Topic_ID INT,
    @Course_ID INT,
    @Question_ID INT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Course_Question_Topic WHERE Topic_ID = @Topic_ID AND Course_ID = @Course_ID AND Question_ID = @Question_ID)
        BEGIN
            SELECT -1 AS ErrorNumber, 'Course_Question_Topic not found' AS ErrorMessage;
            RETURN;
        END
        
        DELETE FROM Course_Question_Topic
        WHERE Topic_ID = @Topic_ID
          AND Course_ID = @Course_ID
          AND Question_ID = @Question_ID;
        
        SELECT @@ROWCOUNT AS RowsAffected;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
    END CATCH
END;
GO