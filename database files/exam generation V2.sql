-- =============================================
-- 1. Exam Generation Procedure
-- =============================================
CREATE OR ALTER PROCEDURE sp_GenerateExam
    @CourseName NVARCHAR(255),
    @NumTrueFalse INT,
    @NumMCQ INT,
    @ExamName NVARCHAR(255),
    @DurationMinutes INT,
    @AttemptsLimit INT,
    @GeneratedExamID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @CourseID INT;
    DECLARE @TotalQuestions INT = @NumTrueFalse + @NumMCQ;
    DECLARE @TotalMarks INT;
    DECLARE @ErrorMessage NVARCHAR(500);
    
    BEGIN TRANSACTION;
    
    BEGIN TRY
        SELECT @CourseID = ID 
        FROM Courses 
        WHERE Name = @CourseName;
        
        IF @CourseID IS NULL
        BEGIN
            RAISERROR('Course not found', 16, 1);
        END
        
        IF @NumTrueFalse < 0 OR @NumMCQ < 0
        BEGIN
            RAISERROR('Question counts must be non-negative', 16, 1);
        END
        
        IF @TotalQuestions = 0
        BEGIN
            RAISERROR('Total questions must be greater than zero', 16, 1);
        END
        
        DECLARE @AvailableTrueFalse INT;
        DECLARE @AvailableMCQ INT;
        
        SELECT @AvailableTrueFalse = COUNT(DISTINCT q.ID)
        FROM Questions q
        INNER JOIN Course_Question_Topic cqt ON q.ID = cqt.Question_ID
        WHERE cqt.Course_ID = @CourseID 
        AND q.Type = 'TrueFalse';
        
        SELECT @AvailableMCQ = COUNT(DISTINCT q.ID)
        FROM Questions q
        INNER JOIN Course_Question_Topic cqt ON q.ID = cqt.Question_ID
        WHERE cqt.Course_ID = @CourseID 
        AND q.Type = 'MCQ';
        
        IF @AvailableTrueFalse < @NumTrueFalse
        BEGIN
            SET @ErrorMessage = 'Insufficient TrueFalse questions. Available: ' + CAST(@AvailableTrueFalse AS NVARCHAR(10)) + ', Requested: ' + CAST(@NumTrueFalse AS NVARCHAR(10));
            RAISERROR(@ErrorMessage, 16, 1);
        END
        
        IF @AvailableMCQ < @NumMCQ
        BEGIN
            SET @ErrorMessage = 'Insufficient MCQ questions. Available: ' + CAST(@AvailableMCQ AS NVARCHAR(10)) + ', Requested: ' + CAST(@NumMCQ AS NVARCHAR(10));
            RAISERROR(@ErrorMessage, 16, 1);
        END
        
        DECLARE @SelectedQuestions TABLE (
            Question_ID INT,
            Points INT,
            QuestionOrder INT
        );
        
        INSERT INTO @SelectedQuestions (Question_ID, Points, QuestionOrder)
        SELECT TOP (@NumTrueFalse) 
            q.ID,
            q.Points,
            ROW_NUMBER() OVER (ORDER BY NEWID())
        FROM Questions q
        INNER JOIN Course_Question_Topic cqt ON q.ID = cqt.Question_ID
        WHERE cqt.Course_ID = @CourseID 
        AND q.Type = 'TrueFalse'
        ORDER BY NEWID();
        
        INSERT INTO @SelectedQuestions (Question_ID, Points, QuestionOrder)
        SELECT TOP (@NumMCQ)
            q.ID,
            q.Points,
            ROW_NUMBER() OVER (ORDER BY NEWID()) + @NumTrueFalse
        FROM Questions q
        INNER JOIN Course_Question_Topic cqt ON q.ID = cqt.Question_ID
        WHERE cqt.Course_ID = @CourseID 
        AND q.Type = 'MCQ'
        ORDER BY NEWID();
        
        SELECT @TotalMarks = SUM(Points) FROM @SelectedQuestions;
        
        IF @TotalMarks IS NULL OR @TotalMarks = 0
        BEGIN
            SET @TotalMarks = @TotalQuestions * 5;
        END
        
        INSERT INTO Exams (Name, Total_Marks, Attempts_Limit, Duration_Minutes, Created_At)
        VALUES (@ExamName, @TotalMarks, @AttemptsLimit, @DurationMinutes, GETDATE());
        
        SET @GeneratedExamID = SCOPE_IDENTITY();
        
        INSERT INTO Exam_Question (Exam_ID, Question_ID, Question_Order)
        SELECT @GeneratedExamID, Question_ID, QuestionOrder
        FROM @SelectedQuestions;
        
        COMMIT TRANSACTION;
        
        SELECT 
            @GeneratedExamID AS ExamID,
            @ExamName AS ExamName,
            @TotalMarks AS TotalMarks,
            @TotalQuestions AS TotalQuestions,
            @NumTrueFalse AS TrueFalseCount,
            @NumMCQ AS MCQCount;
            
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @Error NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@Error, 16, 1);
    END CATCH
END
GO


--@CourseName NVARCHAR(255),
--@NumTrueFalse INT,
--@NumMCQ INT,
--@ExamName NVARCHAR(255),
--@DurationMinutes INT,
--@AttemptsLimit INT,
--@GeneratedExamID INT OUTPUT

declare @examid int
exec sp_GenerateExam 'Full Stack Web Development',1, 1,'test',10,3,@examid output

select e.Name , q.Content , c.Content
from exams e join exam_question eq
on e.ID = eq.Exam_ID 
join Questions q on eq.Question_ID = q.ID
join Choices c on q.ID = c.Question_ID
where e.ID = 8