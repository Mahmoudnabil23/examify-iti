const express = require("express");
const router = express.Router();
const { executeSP, executeQuery, sql } = require("../db/spHelper");
const { requireAuth, requireRole } = require("../middleware/auth");

// Apply instructor role check to all routes
router.use(requireAuth, requireRole(["Instructor"]));

// =============================================
// QUESTION BANK
// =============================================

// GET all questions (filtered by instructor's courses if courseId provided)
router.get("/questions", async (req, res) => {
  try {
    const instructorId = req.session.user.ID;
    const courseId = req.query.courseId;

    let query = `
            SELECT DISTINCT q.*, c.Name as CourseName
            FROM Questions q
            LEFT JOIN Course_Question_Topic cqt ON q.ID = cqt.Question_ID
            LEFT JOIN Courses c ON cqt.Course_ID = c.ID
            INNER JOIN Course_Instructor ci ON c.ID = ci.Course_ID
            WHERE ci.Instructor_ID = ${instructorId}
        `;

    if (courseId) {
      query += ` AND c.ID = ${parseInt(courseId)}`;
    }

    query += ` ORDER BY q.ID DESC`;

    const result = await executeQuery(query);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching questions:", error);
    res.status(500).json({ error: "Failed to fetch questions" });
  }
});

// GET single question with choices
router.get("/questions/:id", async (req, res) => {
  try {
    const questionId = parseInt(req.params.id);
    const questionResult = await executeSP("sp_Select_Question", {
      ID: questionId,
    });
    if (questionResult.recordset.length === 0) {
      return res.status(404).json({ error: "Question not found" });
    }

    // Get choices for this question
    const choicesResult = await executeQuery(`
            SELECT c.ID, c.Content, 
                   CASE WHEN ma.Choice_ID IS NOT NULL THEN 1 ELSE 0 END as IsCorrect
            FROM Choices c
            LEFT JOIN Model_Answer ma ON c.ID = ma.Choice_ID
            WHERE c.Question_ID = ${questionId}
        `);

    // Get course and topic linkage
    const linkageResult = await executeQuery(`
            SELECT Course_ID, Topic_ID 
            FROM Course_Question_Topic 
            WHERE Question_ID = ${questionId}
        `);

    const question = {
      ...questionResult.recordset[0],
      Choices: choicesResult.recordset,
      Course_ID:
        linkageResult.recordset.length > 0
          ? linkageResult.recordset[0].Course_ID
          : null,
      Topic_ID:
        linkageResult.recordset.length > 0
          ? linkageResult.recordset[0].Topic_ID
          : null,
    };

    res.json(question);
  } catch (error) {
    console.error("Error fetching question:", error);
    res.status(500).json({ error: "Failed to fetch question" });
  }
});

// POST create question with choices and model answer
router.post("/questions", async (req, res) => {
  try {
    const {
      Content,
      Points,
      Type,
      Choices,
      CorrectChoiceIndex,
      CourseID,
      TopicID,
    } = req.body;

    // Create question
    const questionResult = await executeSP("sp_Insert_Question", {
      Content,
      Points: Points || 5,
      Type, // 'MCQ' or 'TrueFalse'
      Created_At: new Date(),
    });

    const questionId = questionResult.recordset[0].NewID;

    // Create choices
    const choiceIds = [];
    for (const choice of Choices) {
      const choiceResult = await executeSP("sp_Insert_Choice", {
        Content: choice,
        Question_ID: questionId,
      });
      choiceIds.push(choiceResult.recordset[0].NewID);
    }

    // Set model answer (correct choice)
    const correctChoiceId = choiceIds[CorrectChoiceIndex];
    await executeSP("sp_Insert_Model_Answer", {
      Choice_ID: correctChoiceId,
      Question_ID: questionId,
    });

    // Link question to course and topic
    if (CourseID && TopicID) {
      await executeSP("sp_Insert_Course_Question_Topic", {
        Topic_ID: TopicID,
        Course_ID: CourseID,
        Question_ID: questionId,
      });
    }

    res.status(201).json({
      ID: questionId,
      Content,
      Points,
      Type,
      ChoiceIds: choiceIds,
      CorrectChoiceId: correctChoiceId,
    });
  } catch (error) {
    console.error("Error creating question:", error);
    res.status(500).json({ error: "Failed to create question" });
  }
});

// PUT update question with choices and model answer
router.put("/questions/:id", async (req, res) => {
  try {
    const questionId = parseInt(req.params.id);
    const {
      Content,
      Points,
      Type,
      Choices,
      CorrectChoiceIndex,
      CourseID,
      TopicID,
    } = req.body;

    // Check if this question has been used in any exam or submitted attempts
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Exam_Question WHERE Question_ID = ${questionId}) as InExamCount,
                (SELECT COUNT(*) 
                 FROM Attempt_Response ar
                 JOIN Choices c ON ar.Choice_ID = c.ID
                 WHERE c.Question_ID = ${questionId}) as AttemptCount
        `);

    const inExam = usageCheck.recordset[0].InExamCount > 0;
    const hasAttempts = usageCheck.recordset[0].AttemptCount > 0;

    if (inExam || hasAttempts) {
      // Question is in an exam or has been answered - do not allow ANY edits
      const reason = inExam
        ? "This question is already included in an exam and cannot be modified."
        : "This question has been answered by students and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Question hasn't been used yet - allow full update including choices

    // Update question
    await executeSP("sp_Update_Question", {
      ID: questionId,
      Content,
      Points: Points || 5,
      Type,
      Created_At: new Date(),
    });

    // Delete existing choices and model answer
    await executeQuery(
      `DELETE FROM Model_Answer WHERE Question_ID = ${questionId}`
    );
    await executeQuery(`DELETE FROM Choices WHERE Question_ID = ${questionId}`);

    // Create new choices
    const choiceIds = [];
    for (const choice of Choices) {
      const choiceResult = await executeSP("sp_Insert_Choice", {
        Content: choice,
        Question_ID: questionId,
      });
      choiceIds.push(choiceResult.recordset[0].NewID);
    }

    // Set new model answer
    const correctChoiceId = choiceIds[CorrectChoiceIndex];
    await executeSP("sp_Insert_Model_Answer", {
      Choice_ID: correctChoiceId,
      Question_ID: questionId,
    });

    // Update course-topic link if provided
    if (CourseID && TopicID) {
      await executeQuery(
        `DELETE FROM Course_Question_Topic WHERE Question_ID = ${questionId}`
      );
      await executeSP("sp_Insert_Course_Question_Topic", {
        Topic_ID: TopicID,
        Course_ID: CourseID,
        Question_ID: questionId,
      });
    }

    res.json({
      ID: questionId,
      Content,
      Points,
      Type,
      ChoiceIds: choiceIds,
      CorrectChoiceId: correctChoiceId,
    });
  } catch (error) {
    console.error("Error updating question:", error);
    res.status(500).json({ error: "Failed to update question" });
  }
});

// DELETE question
router.delete("/questions/:id", async (req, res) => {
  try {
    const questionId = parseInt(req.params.id);

    // Check if question is in any exam or has been answered
    const usageCheck = await executeQuery(`
      SELECT 
        (SELECT COUNT(*) FROM Exam_Question WHERE Question_ID = ${questionId}) as InExamCount,
        (SELECT COUNT(*) 
         FROM Attempt_Response ar
         JOIN Choices c ON ar.Choice_ID = c.ID
         WHERE c.Question_ID = ${questionId}) as AttemptCount
    `);

    const inExam = usageCheck.recordset[0].InExamCount > 0;
    const hasAttempts = usageCheck.recordset[0].AttemptCount > 0;

    if (inExam || hasAttempts) {
      const reason = inExam
        ? "This question is included in exams and cannot be deleted. Please remove it from all exams first."
        : "This question has been answered by students and cannot be deleted.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Question has no usage - allow delete
    await executeQuery(
      `DELETE FROM Course_Question_Topic WHERE Question_ID = ${questionId}`
    );
    await executeQuery(
      `DELETE FROM Model_Answer WHERE Question_ID = ${questionId}`
    );
    await executeQuery(`DELETE FROM Choices WHERE Question_ID = ${questionId}`);

    // Delete question
    const result = await executeSP("sp_Delete_Question", { ID: questionId });
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error deleting question:", error);
    res.status(500).json({ error: "Failed to delete question" });
  }
});

// =============================================
// COURSES (for instructor's assigned courses)
// =============================================

router.get("/my-courses", async (req, res) => {
  try {
    const instructorId = req.session.user.ID;
    const result = await executeQuery(`
            SELECT DISTINCT
                c.ID, 
                c.Name, 
                c.Description, 
                c.Code,
                d.Name as DepartmentName,
                b.Name as BranchName
            FROM Courses c
            JOIN Course_Instructor ci ON c.ID = ci.Course_ID
            JOIN Course_Department cd ON c.ID = cd.Course_ID
            JOIN Departments d ON cd.Department_ID = d.ID
            JOIN Branch_Department bd ON bd.Department_ID = d.ID
            JOIN Branch_Department_Person bdp ON bdp.Branch_ID = bd.Branch_ID AND bdp.Person_ID = ci.Instructor_ID
            JOIN Branches b ON b.ID = bd.Branch_ID
            WHERE ci.Instructor_ID = ${instructorId}
        `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching instructor courses:", error);
    res.status(500).json({ error: "Failed to fetch courses" });
  }
});

// =============================================
// TOPICS (for question creation)
// =============================================

router.get("/topics", async (req, res) => {
  try {
    const { courseId } = req.query;
    let query = `SELECT t.ID, t.Name, t.Description FROM Topics t`;

    if (courseId) {
      query = `
                SELECT t.ID, t.Name, t.Description
                FROM Topics t
                JOIN Course_Topic ct ON t.ID = ct.Topic_ID
                WHERE ct.Course_ID = ${parseInt(courseId)}
            `;
    }

    const result = await executeQuery(query);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching topics:", error);
    res.status(500).json({ error: "Failed to fetch topics" });
  }
});

// =============================================
// EXAM GENERATION (via stored procedure)
// =============================================

// GET exams created for instructor's courses
router.get("/exams", async (req, res) => {
  try {
    const instructorId = req.session.user.ID;
    const result = await executeQuery(`
            SELECT DISTINCT e.ID, e.Name, e.Total_Marks, e.Attempts_Limit, 
                   e.Duration_Minutes, e.Created_At, c.Name as CourseName
            FROM Exams e
            JOIN Branch_Course_Department_Exam bcde ON e.ID = bcde.Exam_ID
            JOIN Courses c ON bcde.Course_ID = c.ID
            JOIN Course_Instructor ci ON c.ID = ci.Course_ID
            WHERE ci.Instructor_ID = ${instructorId}
            ORDER BY e.Created_At DESC
        `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching exams:", error);
    res.status(500).json({ error: "Failed to fetch exams" });
  }
});

// POST generate exam - uses sp_GenerateExam stored procedure
router.post("/generate-exam", async (req, res) => {
  try {
    const {
      CourseName,
      NumTrueFalse,
      NumMCQ,
      ExamName,
      DurationMinutes,
      AttemptsLimit,
      BranchID,
      DepartmentID,
    } = req.body;

    // Validate inputs
    if (
      !CourseName ||
      !ExamName ||
      !DurationMinutes ||
      !AttemptsLimit ||
      !BranchID ||
      !DepartmentID
    ) {
      return res.status(400).json({
        error: "Missing required fields (including Branch and Department)",
      });
    }

    // Get Course ID for linking
    const courseResult = await executeQuery(`
            SELECT ID FROM Courses WHERE Name = '${CourseName.replace(
              /'/g,
              "''"
            )}'
        `);

    if (courseResult.recordset.length === 0) {
      return res.status(400).json({ error: "Course not found" });
    }
    const courseId = courseResult.recordset[0].ID;

    // Call the sp_GenerateExam stored procedure
    const { getPool, sql } = require("../db/connection");
    const pool = await getPool();
    const request = pool.request();

    request.input("CourseName", sql.NVarChar(255), CourseName);
    request.input("NumTrueFalse", sql.Int, NumTrueFalse || 0);
    request.input("NumMCQ", sql.Int, NumMCQ || 0);
    request.input("ExamName", sql.NVarChar(255), ExamName);
    request.input("DurationMinutes", sql.Int, DurationMinutes);
    request.input("AttemptsLimit", sql.Int, AttemptsLimit);
    request.output("GeneratedExamID", sql.Int);

    const result = await request.execute("sp_GenerateExam");

    const generatedExamId =
      result.output.GeneratedExamID || result.recordset[0]?.ExamID;

    // Link exam to branch, course, department
    if (generatedExamId && BranchID && DepartmentID) {
      await executeSP("sp_Insert_Branch_Course_Department_Exam", {
        Branch_ID: BranchID,
        Course_ID: courseId,
        Exam_ID: generatedExamId,
        Department_ID: DepartmentID,
      });
    }

    res.status(201).json({
      message: "Exam generated successfully",
      ExamID: generatedExamId,
      ...result.recordset[0],
    });
  } catch (error) {
    console.error("Error generating exam:", error);
    res.status(500).json({ error: error.message || "Failed to generate exam" });
  }
});

// GET exam details with questions
router.get("/exams/:id", async (req, res) => {
  try {
    const examId = parseInt(req.params.id);

    // Get exam info
    const examResult = await executeSP("sp_Select_Exam", { ID: examId });
    if (examResult.recordset.length === 0) {
      return res.status(404).json({ error: "Exam not found" });
    }

    // Get questions for this exam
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
                SELECT c.ID, c.Content,
                       CASE WHEN ma.Choice_ID IS NOT NULL THEN 1 ELSE 0 END as IsCorrect
                FROM Choices c
                LEFT JOIN Model_Answer ma ON c.ID = ma.Choice_ID
                WHERE c.Question_ID = ${q.ID}
            `);
      questions.push({
        ...q,
        Choices: choicesResult.recordset,
      });
    }

    res.json({
      ...examResult.recordset[0],
      Questions: questions,
    });
  } catch (error) {
    console.error("Error fetching exam:", error);
    res.status(500).json({ error: "Failed to fetch exam" });
  }
});

// GET available branches and departments for exam linking
router.get("/branches", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Branch");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch branches" });
  }
});

router.get("/departments", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Department");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch departments" });
  }
});

module.exports = router;
