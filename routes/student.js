const express = require('express');
const router = express.Router();
const { executeSP, executeSPWithTVP, executeQuery, sql } = require('../db/spHelper');
const { requireAuth, requireRole } = require('../middleware/auth');

// Apply student role check to all routes
router.use(requireAuth, requireRole(['Student']));

// =============================================
// STUDENT'S ENROLLED COURSES
// =============================================

router.get('/my-courses', async (req, res) => {
    try {
        const studentId = req.session.user.ID;
        const result = await executeQuery(`
            SELECT c.ID, c.Name, c.Description, c.Code
            FROM Courses c
            JOIN Course_Student cs ON c.ID = cs.Course_ID
            WHERE cs.Student_ID = ${studentId}
        `);
        res.json(result.recordset);
    } catch (error) {
        console.error('Error fetching student courses:', error);
        res.status(500).json({ error: 'Failed to fetch courses' });
    }
});

// =============================================
// AVAILABLE EXAMS
// =============================================

// GET all available exams for student's enrolled courses
router.get('/available-exams', async (req, res) => {
    try {
        const studentId = req.session.user.ID;
        
        const result = await executeQuery(`
            SELECT DISTINCT e.ID, e.Name, e.Total_Marks, e.Attempts_Limit, 
                   e.Duration_Minutes, e.Created_At, c.Name as CourseName, c.ID as CourseID,
                   (SELECT COUNT(*) FROM Attempts a 
                    WHERE a.Exam_ID = e.ID AND a.Student_ID = ${studentId} 
                    AND a.Submitted_At IS NOT NULL) as AttemptsTaken
            FROM Exams e
            JOIN Branch_Course_Department_Exam bcde ON e.ID = bcde.Exam_ID
            JOIN Courses c ON bcde.Course_ID = c.ID
            JOIN Course_Student cs ON c.ID = cs.Course_ID
            WHERE cs.Student_ID = ${studentId}
            ORDER BY e.Created_At DESC
        `);
        
        // Add remaining attempts info
        const exams = result.recordset.map(exam => ({
            ...exam,
            RemainingAttempts: exam.Attempts_Limit - exam.AttemptsTaken,
            CanAttempt: exam.AttemptsTaken < exam.Attempts_Limit
        }));
        
        res.json(exams);
    } catch (error) {
        console.error('Error fetching available exams:', error);
        res.status(500).json({ error: 'Failed to fetch exams' });
    }
});

// =============================================
// START EXAM (Get Questions)
// =============================================

// GET exam questions for taking the exam
router.get('/exams/:id/start', async (req, res) => {
    try {
        const examId = parseInt(req.params.id);
        const studentId = req.session.user.ID;
        
        // Check if student can take this exam
        const accessCheck = await executeQuery(`
            SELECT e.ID, e.Name, e.Duration_Minutes, e.Attempts_Limit, e.Total_Marks,
                   (SELECT COUNT(*) FROM Attempts a 
                    WHERE a.Exam_ID = e.ID AND a.Student_ID = ${studentId}
                    AND a.Submitted_At IS NOT NULL) as AttemptsTaken
            FROM Exams e
            JOIN Branch_Course_Department_Exam bcde ON e.ID = bcde.Exam_ID
            JOIN Course_Student cs ON bcde.Course_ID = cs.Course_ID
            WHERE e.ID = ${examId} AND cs.Student_ID = ${studentId}
        `);
        
        if (accessCheck.recordset.length === 0) {
            return res.status(403).json({ error: 'You are not enrolled in the course for this exam' });
        }
        
        const examInfo = accessCheck.recordset[0];
        
        if (examInfo.AttemptsTaken >= examInfo.Attempts_Limit) {
            return res.status(403).json({ error: 'You have exhausted all attempts for this exam' });
        }
        
        // Get questions with choices (without revealing correct answers)
        const questionsResult = await executeQuery(`
            SELECT q.ID, q.Content, q.Points, q.Type, eq.Question_Order
            FROM Questions q
            JOIN Exam_Question eq ON q.ID = eq.Question_ID
            WHERE eq.Exam_ID = ${examId}
            ORDER BY eq.Question_Order
        `);
        
        // Get choices for each question
        const questions = [];
        for (const q of questionsResult.recordset) {
            const choicesResult = await executeQuery(`
                SELECT ID, Content FROM Choices WHERE Question_ID = ${q.ID}
            `);
            questions.push({
                ...q,
                Choices: choicesResult.recordset
            });
        }
        
        res.json({
            ExamID: examInfo.ID,
            ExamName: examInfo.Name,
            DurationMinutes: examInfo.Duration_Minutes,
            TotalMarks: examInfo.Total_Marks,
            AttemptNumber: examInfo.AttemptsTaken + 1,
            Questions: questions
        });
    } catch (error) {
        console.error('Error starting exam:', error);
        res.status(500).json({ error: 'Failed to start exam' });
    }
});

// =============================================
// SUBMIT EXAM ANSWERS (via stored procedure)
// =============================================

// POST submit answers - uses sp_SubmitExamAnswers stored procedure
router.post('/exams/:id/submit', async (req, res) => {
    try {
        const examId = parseInt(req.params.id);
        const studentId = req.session.user.ID;
        const { answers } = req.body; // Array of { questionId, choiceId }
        
        if (!answers || !Array.isArray(answers)) {
            return res.status(400).json({ error: 'Answers array is required' });
        }

        // Call sp_SubmitExamAnswers with table-valued parameter
        const { getPool, sql: sqlLib } = require('../db/connection');
        const pool = await getPool();
        const request = pool.request();
        
        // Create TVP for StudentAnswerType
        const tvp = new sqlLib.Table('StudentAnswerType');
        tvp.columns.add('Question_ID', sqlLib.Int);
        tvp.columns.add('Choice_ID', sqlLib.Int);
        
        for (const answer of answers) {
            tvp.rows.add(answer.questionId, answer.choiceId);
        }
        
        request.input('ExamID', sqlLib.Int, examId);
        request.input('StudentID', sqlLib.Int, studentId);
        request.input('Answers', tvp);
        request.output('AttemptID', sqlLib.Int);
        
        const result = await request.execute('sp_SubmitExamAnswers');
        
        const attemptId = result.output.AttemptID || result.recordset[0]?.AttemptID;
        
        res.json({
            message: 'Exam submitted successfully',
            AttemptID: attemptId,
            ...result.recordset[0]
        });
    } catch (error) {
        console.error('Error submitting exam:', error);
        res.status(500).json({ error: error.message || 'Failed to submit exam' });
    }
});

// =============================================
// GET EXAM RESULTS (via stored procedure)
// =============================================

// GET correction results - uses sp_CorrectExam stored procedure
router.get('/exams/:id/results', async (req, res) => {
    try {
        const examId = parseInt(req.params.id);
        const studentId = req.session.user.ID;
        const attemptId = req.query.attemptId ? parseInt(req.query.attemptId) : null;

        // Call sp_CorrectExam stored procedure
        const { getPool, sql: sqlLib } = require('../db/connection');
        const pool = await getPool();
        const request = pool.request();
        
        request.input('ExamID', sqlLib.Int, examId);
        request.input('StudentID', sqlLib.Int, studentId);
        if (attemptId) {
            request.input('AttemptID', sqlLib.Int, attemptId);
        }
        
        const result = await request.execute('sp_CorrectExam');
        
        // First recordset contains overall results
        const overallResults = result.recordsets[0]?.[0] || {};
        
        // Second recordset contains question details
        const questionResults = result.recordsets[1] || [];
        
        // Get choice content for better display
        const enrichedQuestions = [];
        for (const q of questionResults) {
            let studentChoice = null;
            let correctChoice = null;
            
            if (q.Student_Choice_ID) {
                const scResult = await executeQuery(`SELECT Content FROM Choices WHERE ID = ${q.Student_Choice_ID}`);
                studentChoice = scResult.recordset[0]?.Content;
            }
            if (q.Correct_Choice_ID) {
                const ccResult = await executeQuery(`SELECT Content FROM Choices WHERE ID = ${q.Correct_Choice_ID}`);
                correctChoice = ccResult.recordset[0]?.Content;
            }
            
            enrichedQuestions.push({
                ...q,
                StudentAnswer: studentChoice,
                CorrectAnswer: correctChoice
            });
        }
        
        res.json({
            ...overallResults,
            QuestionDetails: enrichedQuestions
        });
    } catch (error) {
        console.error('Error getting exam results:', error);
        res.status(500).json({ error: error.message || 'Failed to get results' });
    }
});

// =============================================
// EXAM HISTORY
// =============================================

// GET all attempts history for student
router.get('/my-attempts', async (req, res) => {
    try {
        const studentId = req.session.user.ID;
        
        const result = await executeQuery(`
            SELECT a.ID, a.Started_At, a.Submitted_At, a.Score, a.Attempt_Number,
                   e.ID as ExamID, e.Name as ExamName, e.Total_Marks,
                   c.Name as CourseName
            FROM Attempts a
            JOIN Exams e ON a.Exam_ID = e.ID
            JOIN Branch_Course_Department_Exam bcde ON e.ID = bcde.Exam_ID
            JOIN Courses c ON bcde.Course_ID = c.ID
            WHERE a.Student_ID = ${studentId}
            ORDER BY a.Started_At DESC
        `);
        
        res.json(result.recordset);
    } catch (error) {
        console.error('Error fetching attempts:', error);
        res.status(500).json({ error: 'Failed to fetch attempt history' });
    }
});

module.exports = router;
