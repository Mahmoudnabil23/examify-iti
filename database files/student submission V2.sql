
-- =============================================
-- 2. Exam Answer Submission Procedure
-- =============================================
CREATE TYPE StudentAnswerType AS TABLE (
    Question_ID INT,
    Choice_ID INT
);
GO

CREATE OR ALTER PROCEDURE sp_SubmitExamAnswers
    @ExamID INT,
    @StudentID INT,
    @Answers StudentAnswerType READONLY,
    @AttemptID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @CourseID INT;
    DECLARE @AttemptsUsed INT;
    DECLARE @AttemptsLimit INT;
    DECLARE @ErrorMessage NVARCHAR(500);
    
    BEGIN TRANSACTION;
    
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Exams WHERE ID = @ExamID)
        BEGIN
            RAISERROR('Exam does not exist', 16, 1);
        END
        
        IF NOT EXISTS (SELECT 1 FROM Students WHERE ID = @StudentID)
        BEGIN
            RAISERROR('Student does not exist', 16, 1);
        END
        
        SELECT TOP 1 @CourseID = bcde.Course_ID
        FROM Branch_Course_Department_Exam bcde
        WHERE bcde.Exam_ID = @ExamID;
        
        IF @CourseID IS NULL
        BEGIN
            RAISERROR('Exam is not associated with any course', 16, 1);
        END
        
        IF NOT EXISTS (
            SELECT 1 
            FROM Course_Student cs
            WHERE cs.Student_ID = @StudentID 
            AND cs.Course_ID = @CourseID
        )
        BEGIN
            RAISERROR('Student is not enrolled in the course for this exam', 16, 1);
        END
        
        SELECT @AttemptsLimit = Attempts_Limit
        FROM Exams
        WHERE ID = @ExamID;
        
        SELECT @AttemptsUsed = COUNT(*)
        FROM Attempts
        WHERE Exam_ID = @ExamID 
        AND Student_ID = @StudentID
        AND Submitted_At IS NOT NULL;
        
        IF @AttemptsUsed >= @AttemptsLimit
        BEGIN
            SET @ErrorMessage = 'Student has exhausted all attempts. Used: ' + CAST(@AttemptsUsed AS NVARCHAR(10)) + ', Limit: ' + CAST(@AttemptsLimit AS NVARCHAR(10));
            RAISERROR(@ErrorMessage, 16, 1);
        END
        
        DECLARE @InvalidQuestions INT;
        SELECT @InvalidQuestions = COUNT(*)
        FROM @Answers a
        WHERE NOT EXISTS (
            SELECT 1 
            FROM Exam_Question eq
            WHERE eq.Exam_ID = @ExamID 
            AND eq.Question_ID = a.Question_ID
        );
        
        IF @InvalidQuestions > 0
        BEGIN
            RAISERROR('One or more answers reference questions not in this exam', 16, 1);
        END
        
        DECLARE @InvalidChoices INT;
        SELECT @InvalidChoices = COUNT(*)
        FROM @Answers a
        WHERE NOT EXISTS (
            SELECT 1 
            FROM Choices c
            WHERE c.ID = a.Choice_ID 
            AND c.Question_ID = a.Question_ID
        );
        
        IF @InvalidChoices > 0
        BEGIN
            RAISERROR('One or more answers reference invalid choices for their questions', 16, 1);
        END
        
        DECLARE @NewAttemptNumber INT;
        SELECT @NewAttemptNumber = ISNULL(MAX(Attempt_Number), 0) + 1
        FROM Attempts
        WHERE Exam_ID = @ExamID 
        AND Student_ID = @StudentID;
        
        INSERT INTO Attempts (Started_At, Submitted_At, Score, Attempt_Number, Exam_ID, Student_ID)
        VALUES (GETDATE(), GETDATE(), NULL, @NewAttemptNumber, @ExamID, @StudentID);
        
        SET @AttemptID = SCOPE_IDENTITY();
        
        INSERT INTO Attempt_Response (Question_ID, Attempt_ID, Choice_ID)
        SELECT Question_ID, @AttemptID, Choice_ID
        FROM @Answers;
        
        COMMIT TRANSACTION;
        
        SELECT 
            @AttemptID AS AttemptID,
            @ExamID AS ExamID,
            @StudentID AS StudentID,
            @NewAttemptNumber AS AttemptNumber,
            (SELECT COUNT(*) FROM @Answers) AS AnswersSubmitted;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @Error NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@Error, 16, 1);
    END CATCH
END
GO



--@ExamID INT,
--@StudentID INT,
--@Answers StudentAnswerType READONLY,
--@AttemptID INT OUTPUT


declare @AttemptID INT
declare @answers StudentAnswerType
insert into @answers values(1, 1),(2, 5);
exec sp_SubmitExamAnswers 1, 2 , @answers, @AttemptID output

select * 
from Attempts a join Attempt_Response ar
on a.ID = ar.Attempt_ID 
where a.ID = @AttemptID
go

select * from Branch_Course_Department_Exam
select * from Exams where ID = 1
select * from Exam_Question where Exam_ID = 1
select * from Course_Student where Course_ID = 1
select * from Questions q join Choices c on q.ID = c.Question_ID 
where q.ID in (1 , 2 , 3)
