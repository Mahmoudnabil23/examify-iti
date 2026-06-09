-- =============================================
-- 3. Exam Correction Procedure
-- =============================================
CREATE OR ALTER PROCEDURE sp_CorrectExam
    @ExamID INT,
    @StudentID INT,
    @AttemptID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @TotalScore DECIMAL(10,2) = 0;
    DECLARE @TotalMarks INT;
    DECLARE @Percentage DECIMAL(5,2);
    DECLARE @ErrorMessage NVARCHAR(500);
    DECLARE @ActualAttemptID INT;
    
    BEGIN TRANSACTION;
    
    BEGIN TRY
        IF @AttemptID IS NULL
        BEGIN
            SELECT TOP 1 @ActualAttemptID = ID
            FROM Attempts
            WHERE Exam_ID = @ExamID 
            AND Student_ID = @StudentID
            AND Submitted_At IS NOT NULL
            ORDER BY Submitted_At DESC;
        END
        ELSE
        BEGIN
            SET @ActualAttemptID = @AttemptID;
        END
        
        IF @ActualAttemptID IS NULL
        BEGIN
            RAISERROR('No submitted attempt found for this student and exam', 16, 1);
        END
        
        IF NOT EXISTS (
            SELECT 1 
            FROM Attempts 
            WHERE ID = @ActualAttemptID 
            AND Exam_ID = @ExamID 
            AND Student_ID = @StudentID
        )
        BEGIN
            RAISERROR('Attempt does not match the specified exam and student', 16, 1);
        END
        
        SELECT @TotalMarks = Total_Marks
        FROM Exams
        WHERE ID = @ExamID;
        
        DECLARE @QuestionResults TABLE (
            Question_ID INT,
            Question_Content NVARCHAR(MAX),
            Question_Points INT,
            Student_Choice_ID INT,
            Correct_Choice_ID INT,
            Is_Correct BIT,
            Points_Earned DECIMAL(10,2)
        );
        
        INSERT INTO @QuestionResults (
            Question_ID,
            Question_Content,
            Question_Points,
            Student_Choice_ID,
            Correct_Choice_ID,
            Is_Correct,
            Points_Earned
        )
        SELECT 
            q.ID,
            q.Content,
            q.Points,
            ar.Choice_ID,
            ma.Choice_ID,
            CASE 
                WHEN ar.Choice_ID = ma.Choice_ID THEN 1 
                ELSE 0 
            END,
            CASE 
                WHEN ar.Choice_ID = ma.Choice_ID THEN q.Points 
                ELSE 0 
            END
        FROM Exam_Question eq
        INNER JOIN Questions q ON eq.Question_ID = q.ID
        LEFT JOIN Attempt_Response ar ON ar.Question_ID = q.ID AND ar.Attempt_ID = @ActualAttemptID
        LEFT JOIN Model_Answer ma ON ma.Question_ID = q.ID
        WHERE eq.Exam_ID = @ExamID;
        
        SELECT @TotalScore = SUM(Points_Earned)
        FROM @QuestionResults;
        
        SET @TotalScore = ISNULL(@TotalScore, 0);
        
        IF @TotalMarks > 0
        BEGIN
            SET @Percentage = (@TotalScore / @TotalMarks) * 100;
        END
        ELSE
        BEGIN
            SET @Percentage = 0;
        END
        
        UPDATE Attempts
        SET Score = @TotalScore
        WHERE ID = @ActualAttemptID;
        
        COMMIT TRANSACTION;
        
        SELECT 
            @ActualAttemptID AS AttemptID,
            @ExamID AS ExamID,
            @StudentID AS StudentID,
            @TotalScore AS TotalScore,
            @TotalMarks AS TotalMarks,
            @Percentage AS Percentage,
            (SELECT COUNT(*) FROM @QuestionResults WHERE Is_Correct = 1) AS CorrectAnswers,
            (SELECT COUNT(*) FROM @QuestionResults) AS TotalQuestions;
        
        SELECT 
            Question_ID,
            Question_Content,
            Question_Points,
            Student_Choice_ID,
            Correct_Choice_ID,
            Is_Correct,
            Points_Earned
        FROM @QuestionResults
        ORDER BY Question_ID;
        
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
--@AttemptID INT = NULL


select * 
from Attempts a join Attempt_Response ar
on a.ID = ar.Attempt_ID 

exec sp_CorrectExam 1, 2