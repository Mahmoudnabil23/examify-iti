const express = require("express");
const router = express.Router();
const { executeSP, executeQuery, sql } = require("../db/spHelper");
const { requireAuth, requireRole } = require("../middleware/auth");

// Apply admin role check to all routes
router.use(requireAuth, requireRole(["Admin"]));

// =============================================
// BRANCHES
// =============================================

// =============================================
// HELPER ROUTES
// =============================================

// GET all branch-department relationships
router.get("/branch-departments", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Branch_Department");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching branch-departments:", error);
    res.status(500).json({ error: "Failed to fetch branch-departments" });
  }
});

// =============================================
// BRANCHES
// =============================================

// GET all branches
router.get("/branches", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Branch");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching branches:", error);
    res.status(500).json({ error: "Failed to fetch branches" });
  }
});

// GET single branch
router.get("/branches/:id", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Branch", {
      ID: parseInt(req.params.id),
    });
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: "Branch not found" });
    }
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error fetching branch:", error);
    res.status(500).json({ error: "Failed to fetch branch" });
  }
});

// POST create branch
router.post("/branches", async (req, res) => {
  try {
    const { Name, Location } = req.body;
    const result = await executeSP("sp_Insert_Branch", {
      Name,
      Location,
      Created_At: new Date(),
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    console.error("Error creating branch:", error);
    res.status(500).json({ error: "Failed to create branch" });
  }
});

// PUT update branch
router.put("/branches/:id", async (req, res) => {
  try {
    const branchId = parseInt(req.params.id);
    const { Name, Location } = req.body;

    // Check if branch has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Branch_Department WHERE Branch_ID = ${branchId}) as DeptCount,
                (SELECT COUNT(*) FROM Branch_Department_Person WHERE Branch_ID = ${branchId}) as PersonCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Branch_ID = ${branchId}) as ExamCount
        `);

    const hasDepartments = usageCheck.recordset[0].DeptCount > 0;
    const hasPersons = usageCheck.recordset[0].PersonCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;

    if (hasDepartments || hasPersons || hasExams) {
      const reason = hasExams
        ? "This branch has exams assigned and cannot be modified."
        : hasPersons
        ? "This branch has persons assigned and cannot be modified."
        : "This branch has departments linked and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Branch has no relationships - allow update
    await executeSP("sp_Update_Branch", {
      ID: branchId,
      Name,
      Location,
      Created_At: new Date(),
    });

    res.json({ ID: branchId, Name, Location });
  } catch (error) {
    console.error("Error updating branch:", error);
    res.status(500).json({ error: "Failed to update branch" });
  }
});

// DELETE branch
router.delete("/branches/:id", async (req, res) => {
  try {
    const branchId = parseInt(req.params.id);

    // Check if branch has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Branch_Department WHERE Branch_ID = ${branchId}) as DeptCount,
                (SELECT COUNT(*) FROM Branch_Department_Person WHERE Branch_ID = ${branchId}) as PersonCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Branch_ID = ${branchId}) as ExamCount
        `);

    const hasDepartments = usageCheck.recordset[0].DeptCount > 0;
    const hasPersons = usageCheck.recordset[0].PersonCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;

    if (hasDepartments || hasPersons || hasExams) {
      const reason = hasExams
        ? "This branch has exams assigned and cannot be deleted. Please remove all exam assignments first."
        : hasPersons
        ? "This branch has persons assigned and cannot be deleted. Please remove all person assignments first."
        : "This branch has departments linked and cannot be deleted. Please unlink all departments first.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Branch has no relationships - allow delete
    await executeSP("sp_Delete_Branch", { ID: branchId });
    res.json({ message: "Branch deleted" });
  } catch (error) {
    console.error("Error deleting branch:", error);
    res.status(500).json({ error: "Failed to delete branch" });
  }
});

// =============================================
// DEPARTMENTS
// =============================================

router.get("/departments", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Department");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching departments:", error);
    res.status(500).json({ error: "Failed to fetch departments" });
  }
});

router.get("/departments/:id", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Department", {
      ID: parseInt(req.params.id),
    });
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: "Department not found" });
    }
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error fetching department:", error);
    res.status(500).json({ error: "Failed to fetch department" });
  }
});

router.post("/departments", async (req, res) => {
  try {
    const { Name } = req.body;
    const result = await executeSP("sp_Insert_Department", {
      Name,
      Created_At: new Date(),
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    console.error("Error creating department:", error);
    res.status(500).json({ error: "Failed to create department" });
  }
});

router.put("/departments/:id", async (req, res) => {
  try {
    const deptId = parseInt(req.params.id);
    const { Name } = req.body;

    // Check if department has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Branch_Department WHERE Department_ID = ${deptId}) as BranchCount,
                (SELECT COUNT(*) FROM Course_Department WHERE Department_ID = ${deptId}) as CourseCount,
                (SELECT COUNT(*) FROM Branch_Department_Person WHERE Department_ID = ${deptId}) as PersonCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Department_ID = ${deptId}) as ExamCount
        `);

    const hasBranches = usageCheck.recordset[0].BranchCount > 0;
    const hasCourses = usageCheck.recordset[0].CourseCount > 0;
    const hasPersons = usageCheck.recordset[0].PersonCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;

    if (hasBranches || hasCourses || hasPersons || hasExams) {
      const reason = hasExams
        ? "This department has exams assigned and cannot be modified."
        : hasPersons
        ? "This department has persons assigned and cannot be modified."
        : hasCourses
        ? "This department has courses linked and cannot be modified."
        : "This department has branches linked and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Department has no relationships - allow update
    await executeSP("sp_Update_Department", {
      ID: deptId,
      Name,
      Created_At: new Date(),
    });

    res.json({ ID: deptId, Name });
  } catch (error) {
    console.error("Error updating department:", error);
    res.status(500).json({ error: "Failed to update department" });
  }
});

router.delete("/departments/:id", async (req, res) => {
  try {
    const deptId = parseInt(req.params.id);

    // Check if department has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Branch_Department WHERE Department_ID = ${deptId}) as BranchCount,
                (SELECT COUNT(*) FROM Course_Department WHERE Department_ID = ${deptId}) as CourseCount,
                (SELECT COUNT(*) FROM Branch_Department_Person WHERE Department_ID = ${deptId}) as PersonCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Department_ID = ${deptId}) as ExamCount
        `);

    const hasBranches = usageCheck.recordset[0].BranchCount > 0;
    const hasCourses = usageCheck.recordset[0].CourseCount > 0;
    const hasPersons = usageCheck.recordset[0].PersonCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;

    if (hasBranches || hasCourses || hasPersons || hasExams) {
      const reason = hasExams
        ? "This department has exams assigned and cannot be deleted. Please remove all exam assignments first."
        : hasPersons
        ? "This department has persons assigned and cannot be deleted. Please remove all person assignments first."
        : hasCourses
        ? "This department has courses linked and cannot be deleted. Please unlink all courses first."
        : "This department has branches linked and cannot be deleted. Please unlink all branches first.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Department has no relationships - allow delete
    await executeSP("sp_Delete_Department", { ID: deptId });
    res.json({ message: "Department deleted" });
  } catch (error) {
    console.error("Error deleting department:", error);
    res.status(500).json({ error: "Failed to delete department" });
  }
});

// GET courses in a department
router.get("/departments/:id/courses", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Course_Department", {
      Department_ID: parseInt(req.params.id),
    });

    // The SP results usually contain Course_ID only, we might want details.
    // BUT checking the schema, sp_Select_Course_Department returns Course_ID.
    // Ideally we want Course Names.
    // Let's check if we can join or if we have to fetch details.
    // For now, I'll return what the SP returns.
    // Wait, the UI needs names. I should probably do a JOIN query here or update the SP.
    // Since I can't update SPs easily (I'm avoiding DB schema changes if possible check "Provided database files"),
    // I will use a direct query to get course details for the department.

    const coursesResult = await executeQuery(`
        SELECT c.ID, c.Name, c.Code
        FROM Courses c
        INNER JOIN Course_Department cd ON c.ID = cd.Course_ID
        WHERE cd.Department_ID = ${parseInt(req.params.id)}
    `);

    res.json(coursesResult.recordset);
  } catch (error) {
    console.error("Error fetching department courses:", error);
    res.status(500).json({ error: "Failed to fetch department courses" });
  }
});

// =============================================
// COURSES
// =============================================

router.get("/courses", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Course");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching courses:", error);
    res.status(500).json({ error: "Failed to fetch courses" });
  }
});

router.get("/courses/:id", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Course", {
      ID: parseInt(req.params.id),
    });
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: "Course not found" });
    }
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error fetching course:", error);
    res.status(500).json({ error: "Failed to fetch course" });
  }
});

router.post("/courses", async (req, res) => {
  try {
    const { Name, Description, Code } = req.body;
    const result = await executeSP("sp_Insert_Course", {
      Name,
      Description,
      Created_At: new Date(),
      Code,
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    console.error("Error creating course:", error);
    res.status(500).json({ error: "Failed to create course" });
  }
});

// PUT update course
router.put("/courses/:id", async (req, res) => {
  try {
    const courseId = parseInt(req.params.id);
    const { Name, Description, Code } = req.body;

    // Check if course has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Student WHERE Course_ID = ${courseId}) as StudentCount,
                (SELECT COUNT(*) FROM Course_Instructor WHERE Course_ID = ${courseId}) as InstructorCount,
                (SELECT COUNT(*) FROM Course_Topic WHERE Course_ID = ${courseId}) as TopicCount,
                (SELECT COUNT(*) FROM Course_Department WHERE Course_ID = ${courseId}) as DeptCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Course_ID = ${courseId}) as ExamCount,
                (SELECT COUNT(*) FROM Course_Question_Topic WHERE Course_ID = ${courseId}) as QuestionCount
        `);

    const hasStudents = usageCheck.recordset[0].StudentCount > 0;
    const hasInstructors = usageCheck.recordset[0].InstructorCount > 0;
    const hasTopics = usageCheck.recordset[0].TopicCount > 0;
    const hasDepartments = usageCheck.recordset[0].DeptCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;
    const hasQuestions = usageCheck.recordset[0].QuestionCount > 0;

    if (
      hasStudents ||
      hasInstructors ||
      hasTopics ||
      hasDepartments ||
      hasExams ||
      hasQuestions
    ) {
      const reason = hasStudents
        ? "This course has enrolled students and cannot be modified."
        : hasInstructors
        ? "This course has assigned instructors and cannot be modified."
        : hasExams
        ? "This course has exams and cannot be modified."
        : hasQuestions
        ? "This course has questions and cannot be modified."
        : hasTopics
        ? "This course has topics assigned and cannot be modified."
        : "This course has departments linked and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Course has no relationships - allow update
    await executeSP("sp_Update_Course", {
      ID: courseId,
      Name,
      Description,
      Code,
      Created_At: new Date(),
    });

    res.json({ ID: courseId, Name, Description, Code });
  } catch (error) {
    console.error("Error updating course:", error);
    res.status(500).json({ error: "Failed to update course" });
  }
});

// DELETE course
router.delete("/courses/:id", async (req, res) => {
  try {
    const courseId = parseInt(req.params.id);

    // Check if course has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Student WHERE Course_ID = ${courseId}) as StudentCount,
                (SELECT COUNT(*) FROM Course_Instructor WHERE Course_ID = ${courseId}) as InstructorCount,
                (SELECT COUNT(*) FROM Course_Topic WHERE Course_ID = ${courseId}) as TopicCount,
                (SELECT COUNT(*) FROM Course_Department WHERE Course_ID = ${courseId}) as DeptCount,
                (SELECT COUNT(*) FROM Branch_Course_Department_Exam WHERE Course_ID = ${courseId}) as ExamCount,
                (SELECT COUNT(*) FROM Course_Question_Topic WHERE Course_ID = ${courseId}) as QuestionCount
        `);

    const hasStudents = usageCheck.recordset[0].StudentCount > 0;
    const hasInstructors = usageCheck.recordset[0].InstructorCount > 0;
    const hasTopics = usageCheck.recordset[0].TopicCount > 0;
    const hasDepartments = usageCheck.recordset[0].DeptCount > 0;
    const hasExams = usageCheck.recordset[0].ExamCount > 0;
    const hasQuestions = usageCheck.recordset[0].QuestionCount > 0;

    if (
      hasStudents ||
      hasInstructors ||
      hasTopics ||
      hasDepartments ||
      hasExams ||
      hasQuestions
    ) {
      const reason = hasStudents
        ? "This course has enrolled students and cannot be deleted. Please unenroll all students first."
        : hasInstructors
        ? "This course has assigned instructors and cannot be deleted. Please remove all instructor assignments first."
        : hasExams
        ? "This course has exams and cannot be deleted. Please remove all exams first."
        : hasQuestions
        ? "This course has questions and cannot be deleted. Please remove all questions first."
        : hasTopics
        ? "This course has topics assigned and cannot be deleted. Please remove all topic assignments first."
        : "This course has departments linked and cannot be deleted. Please unlink all departments first.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Course has no relationships - allow delete
    await executeSP("sp_Delete_Course", { ID: courseId });
    res.json({ message: "Course deleted" });
  } catch (error) {
    console.error("Error deleting course:", error);
    res.status(500).json({ error: "Failed to delete course" });
  }
});

// =============================================
// TOPICS
// =============================================

router.get("/topics", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Topic");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching topics:", error);
    res.status(500).json({ error: "Failed to fetch topics" });
  }
});

router.get("/topics/:id", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Topic", {
      ID: parseInt(req.params.id),
    });
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: "Topic not found" });
    }
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error fetching topic:", error);
    res.status(500).json({ error: "Failed to fetch topic" });
  }
});

router.post("/topics", async (req, res) => {
  try {
    const { Name, Description } = req.body;
    const result = await executeSP("sp_Insert_Topic", {
      Name,
      Created_At: new Date(),
      Description,
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    console.error("Error creating topic:", error);
    res.status(500).json({ error: "Failed to create topic" });
  }
});

// PUT update topic
router.put("/topics/:id", async (req, res) => {
  try {
    const topicId = parseInt(req.params.id);
    const { Name, Description } = req.body;

    // Check if topic has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Topic WHERE Topic_ID = ${topicId}) as CourseCount,
                (SELECT COUNT(*) FROM Course_Question_Topic WHERE Topic_ID = ${topicId}) as QuestionCount
        `);

    const hasCourses = usageCheck.recordset[0].CourseCount > 0;
    const hasQuestions = usageCheck.recordset[0].QuestionCount > 0;

    if (hasCourses || hasQuestions) {
      const reason = hasQuestions
        ? "This topic has questions assigned and cannot be modified."
        : "This topic is linked to courses and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Topic has no relationships - allow update
    await executeSP("sp_Update_Topic", {
      ID: topicId,
      Name,
      Description,
      Created_At: new Date(),
    });

    res.json({ ID: topicId, Name, Description });
  } catch (error) {
    console.error("Error updating topic:", error);
    res.status(500).json({ error: "Failed to update topic" });
  }
});

// DELETE topic
router.delete("/topics/:id", async (req, res) => {
  try {
    const topicId = parseInt(req.params.id);

    // Check if topic has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Topic WHERE Topic_ID = ${topicId}) as CourseCount,
                (SELECT COUNT(*) FROM Course_Question_Topic WHERE Topic_ID = ${topicId}) as QuestionCount
        `);

    const hasCourses = usageCheck.recordset[0].CourseCount > 0;
    const hasQuestions = usageCheck.recordset[0].QuestionCount > 0;

    if (hasCourses || hasQuestions) {
      const reason = hasQuestions
        ? "This topic has questions assigned and cannot be deleted. Please remove all question assignments first."
        : "This topic is linked to courses and cannot be deleted. Please unlink all courses first.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Topic has no relationships - allow delete
    await executeSP("sp_Delete_Topic", { ID: topicId });
    res.json({ message: "Topic deleted" });
  } catch (error) {
    console.error("Error deleting topic:", error);
    res.status(500).json({ error: "Failed to delete topic" });
  }
});

// =============================================
// PERSONS (for managing users)
// =============================================

router.get("/persons", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Person");
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching persons:", error);
    res.status(500).json({ error: "Failed to fetch persons" });
  }
});

router.post("/persons", async (req, res) => {
  try {
    const { Name, Password, Email, Type } = req.body;
    const result = await executeSP("sp_Insert_Person", {
      Name,
      Password,
      Email,
      Type,
      Created_At: new Date(),
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    console.error("Error creating person:", error);
    res.status(500).json({ error: "Failed to create person" });
  }
});

router.put("/persons/:id", async (req, res) => {
  try {
    const { Name, Password, Email, Type } = req.body;
    const result = await executeSP("sp_Update_Person", {
      ID: parseInt(req.params.id),
      Name,
      Password,
      Email,
      Type,
      Created_At: new Date(),
    });
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error updating person:", error);
    res.status(500).json({ error: "Failed to update person" });
  }
});

router.delete("/persons/:id", async (req, res) => {
  try {
    const result = await executeSP("sp_Delete_Person", {
      ID: parseInt(req.params.id),
    });
    res.json(result.recordset[0]);
  } catch (error) {
    console.error("Error deleting person:", error);
    res.status(500).json({ error: "Failed to delete person" });
  }
});

// =============================================
// STUDENTS
// =============================================

router.get("/students", async (req, res) => {
  try {
    // Get students with their person info
    const result = await executeQuery(`
            SELECT s.ID, s.Intake, p.Name, p.Email, p.Created_At
            FROM Students s
            JOIN Persons p ON s.ID = p.ID
        `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching students:", error);
    res.status(500).json({ error: "Failed to fetch students" });
  }
});

router.post("/students", async (req, res) => {
  try {
    const { Name, Password, Email, Intake, BranchID, DepartmentID } = req.body;

    // Validate Branch-Department link
    if (BranchID && DepartmentID) {
      const linkCheck = await executeSP("sp_Select_Branch_Department", {
        Branch_ID: parseInt(BranchID),
        Department_ID: parseInt(DepartmentID),
      });

      if (linkCheck.recordset.length === 0) {
        return res.status(400).json({
          error: "Selected Department is not available in the selected Branch",
        });
      }
    }

    // First create person
    const personResult = await executeSP("sp_Insert_Person", {
      Name,
      Password,
      Email,
      Type: "Student",
      Created_At: new Date(),
    });

    const personId = personResult.recordset[0].NewID;

    // Then create student
    await executeSP("sp_Insert_Student", {
      ID: personId,
      Intake,
    });

    // Assign to Branch and Department
    if (BranchID && DepartmentID) {
      await executeSP("sp_Insert_Branch_Department_Person", {
        Department_ID: parseInt(DepartmentID),
        Branch_ID: parseInt(BranchID),
        Person_ID: personId,
      });

      // Assign to all courses in the department
      const coursesResult = await executeSP("sp_Select_Course_Department", {
        Department_ID: parseInt(DepartmentID),
      });

      const courses = coursesResult.recordset;
      for (const course of courses) {
        // Check if student is already enrolled (shouldn't be, but good practice)
        // Since it's a new student, we can just insert
        try {
          await executeSP("sp_Insert_Course_Student", {
            Course_ID: course.Course_ID,
            Student_ID: personId,
          });
        } catch (err) {
          console.error(
            `Failed to assign course ${course.Course_ID} to student ${personId}`,
            err
          );
          // Continue assigning other courses even if one fails
        }
      }
    }

    res.status(201).json({ ID: personId, Name, Email, Intake });
  } catch (error) {
    console.error("Error creating student:", error);
    res.status(500).json({ error: "Failed to create student" });
  }
});

// PUT update student
router.put("/students/:id", async (req, res) => {
  try {
    const { Name, Email, Intake } = req.body;
    const studentId = parseInt(req.params.id);

    // Check if student has any course enrollments or exam attempts
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Student WHERE Student_ID = ${studentId}) as EnrollmentCount,
                (SELECT COUNT(*) FROM Attempts WHERE Student_ID = ${studentId}) as AttemptCount
        `);

    const hasEnrollments = usageCheck.recordset[0].EnrollmentCount > 0;
    const hasAttempts = usageCheck.recordset[0].AttemptCount > 0;

    if (hasEnrollments || hasAttempts) {
      const reason = hasAttempts
        ? "This student has exam attempts and cannot be modified."
        : "This student is enrolled in courses and cannot be modified.";

      return res.status(403).json({
        error: reason,
        canEdit: false,
      });
    }

    // Student has no enrollments or attempts - allow update
    const personResult = await executeQuery(`
            SELECT Password FROM Persons WHERE ID = ${studentId}
        `);

    if (personResult.recordset.length === 0) {
      return res.status(404).json({ error: "Student not found" });
    }

    await executeSP("sp_Update_Person", {
      ID: studentId,
      Name,
      Password: personResult.recordset[0].Password,
      Email,
      Type: "Student",
      Created_At: new Date(),
    });

    await executeSP("sp_Update_Student", {
      ID: studentId,
      Intake,
    });

    res.json({ ID: studentId, Name, Email, Intake });
  } catch (error) {
    console.error("Error updating student:", error);
    res.status(500).json({ error: "Failed to update student" });
  }
});

router.delete("/students/:id", async (req, res) => {
  try {
    const studentId = parseInt(req.params.id);

    // Check if student has any relationships
    const usageCheck = await executeQuery(`
            SELECT 
                (SELECT COUNT(*) FROM Course_Student WHERE Student_ID = ${studentId}) as EnrollmentCount,
                (SELECT COUNT(*) FROM Attempts WHERE Student_ID = ${studentId}) as AttemptCount
        `);

    const hasEnrollments = usageCheck.recordset[0].EnrollmentCount > 0;
    const hasAttempts = usageCheck.recordset[0].AttemptCount > 0;

    if (hasEnrollments || hasAttempts) {
      const reason = hasAttempts
        ? "This student has exam attempts and cannot be deleted. Please remove all exam attempts first."
        : "This student is enrolled in courses and cannot be deleted. Please unenroll the student first.";

      return res.status(403).json({
        error: reason,
        canDelete: false,
      });
    }

    // Student has no relationships - allow delete
    await executeSP("sp_Delete_Student", { ID: studentId });
    await executeSP("sp_Delete_Person", { ID: studentId });
    res.json({ message: "Student deleted" });
  } catch (error) {
    console.error("Error deleting student:", error);
    res.status(500).json({ error: "Failed to delete student" });
  }
});

// =============================================
// INSTRUCTORS
// =============================================

router.get("/instructors", async (req, res) => {
  try {
    const result = await executeQuery(`
            SELECT i.ID, i.IsExternal, p.Name, p.Email, p.Created_At
            FROM Instructors i
            JOIN Persons p ON i.ID = p.ID
        `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching instructors:", error);
    res.status(500).json({ error: "Failed to fetch instructors" });
  }
});

router.get("/instructors/:id/courses", async (req, res) => {
  try {
    const instructorId = parseInt(req.params.id);
    const result = await executeQuery(`
        SELECT Course_ID FROM Course_Instructor WHERE Instructor_ID = ${instructorId}
    `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching instructor courses:", error);
    res.status(500).json({ error: "Failed to fetch instructor courses" });
  }
});

router.get("/instructors/:id/branches", async (req, res) => {
  try {
    const instructorId = parseInt(req.params.id);
    const result = await executeQuery(`
            SELECT b.ID, b.Name
            FROM Branches b
            JOIN Branch_Department_Person bdp ON b.ID = bdp.Branch_ID
            WHERE bdp.Person_ID = ${instructorId}
            GROUP BY b.ID, b.Name
        `);
    res.json(result.recordset);
  } catch (error) {
    console.error("Error fetching instructor branches:", error);
    res.status(500).json({ error: "Failed to fetch instructor branches" });
  }
});

router.post("/instructors", async (req, res) => {
  try {
    const {
      Name,
      Password,
      Email,
      IsExternal,
      BranchID,
      DepartmentID,
      CourseIDs,
    } = req.body;

    // Validate Branch-Department link
    if (BranchID && DepartmentID) {
      const linkCheck = await executeSP("sp_Select_Branch_Department", {
        Branch_ID: parseInt(BranchID),
        Department_ID: parseInt(DepartmentID),
      });

      if (linkCheck.recordset.length === 0) {
        return res.status(400).json({
          error: "Selected Department is not available in the selected Branch",
        });
      }
    }

    // First create person
    const personResult = await executeSP("sp_Insert_Person", {
      Name,
      Password,
      Email,
      Type: "Instructor",
      Created_At: new Date(),
    });

    const personId = personResult.recordset[0].NewID;

    // Then create instructor
    await executeSP("sp_Insert_Instructor", {
      ID: personId,
      IsExternal: IsExternal ? 1 : 0,
    });

    // Assign to Branch and Department
    if (BranchID && DepartmentID) {
      await executeSP("sp_Insert_Branch_Department_Person", {
        Department_ID: parseInt(DepartmentID),
        Branch_ID: parseInt(BranchID),
        Person_ID: personId,
      });
    }

    res.status(201).json({ ID: personId, Name, Email, IsExternal });
  } catch (error) {
    console.error("Error creating instructor:", error);
    res.status(500).json({ error: "Failed to create instructor" });
  }
});

// PUT update instructor
router.put("/instructors/:id", async (req, res) => {
  try {
    const { Name, Email, IsExternal } = req.body;
    const instructorId = parseInt(req.params.id);

    // Check if instructor is assigned to any courses
    const usageCheck = await executeQuery(`
            SELECT COUNT(*) as AssignmentCount
            FROM Course_Instructor 
            WHERE Instructor_ID = ${instructorId}
        `);

    const hasAssignments = usageCheck.recordset[0].AssignmentCount > 0;

    if (hasAssignments) {
      return res.status(403).json({
        error: "This instructor is assigned to courses and cannot be modified.",
        canEdit: false,
      });
    }

    // Instructor has no course assignments - allow update
    const personResult = await executeQuery(`
            SELECT Password FROM Persons WHERE ID = ${instructorId}
        `);

    if (personResult.recordset.length === 0) {
      return res.status(404).json({ error: "Instructor not found" });
    }

    await executeSP("sp_Update_Person", {
      ID: instructorId,
      Name,
      Password: personResult.recordset[0].Password, // Keep existing password
      Email,
      Type: "Instructor",
      Created_At: new Date(),
    });

    // Update instructor info
    await executeSP("sp_Update_Instructor", {
      ID: instructorId,
      IsExternal: IsExternal ? 1 : 0,
    });

    res.json({ ID: instructorId, Name, Email, IsExternal });
  } catch (error) {
    console.error("Error updating instructor:", error);
    res.status(500).json({ error: "Failed to update instructor" });
  }
});

router.delete("/instructors/:id", async (req, res) => {
  try {
    const instructorId = parseInt(req.params.id);

    // Check if instructor has any course assignments
    const usageCheck = await executeQuery(`
            SELECT COUNT(*) as AssignmentCount
            FROM Course_Instructor 
            WHERE Instructor_ID = ${instructorId}
        `);

    const hasAssignments = usageCheck.recordset[0].AssignmentCount > 0;

    if (hasAssignments) {
      return res.status(403).json({
        error:
          "This instructor is assigned to courses and cannot be deleted. Please remove all course assignments first.",
        canDelete: false,
      });
    }

    // Instructor has no assignments - allow delete
    await executeSP("sp_Delete_Instructor", { ID: instructorId });
    await executeSP("sp_Delete_Person", { ID: instructorId });
    res.json({ message: "Instructor deleted" });
  } catch (error) {
    console.error("Error deleting instructor:", error);
    res.status(500).json({ error: "Failed to delete instructor" });
  }
});

// =============================================
// ASSIGNMENTS (Junction Tables)
// =============================================

// Branch-Department
router.get("/branch-departments", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Branch_Department");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch branch-departments" });
  }
});

router.post("/branch-departments", async (req, res) => {
  try {
    const { Branch_ID, Department_ID } = req.body;
    const result = await executeSP("sp_Insert_Branch_Department", {
      Branch_ID,
      Department_ID,
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to create branch-department" });
  }
});

router.delete("/branch-departments", async (req, res) => {
  try {
    const { Branch_ID, Department_ID } = req.body;
    const result = await executeSP("sp_Delete_Branch_Department", {
      Branch_ID,
      Department_ID,
    });
    res.json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to delete branch-department" });
  }
});

// Course-Student
router.get("/course-students", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Course_Student");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch course-students" });
  }
});

router.post("/course-students", async (req, res) => {
  try {
    const { Course_ID, Student_ID } = req.body;
    const result = await executeSP("sp_Insert_Course_Student", {
      Course_ID,
      Student_ID,
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to assign student to course" });
  }
});

router.delete("/course-students", async (req, res) => {
  try {
    const { Course_ID, Student_ID } = req.body;
    const result = await executeSP("sp_Delete_Course_Student", {
      Course_ID,
      Student_ID,
    });
    res.json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to remove student from course" });
  }
});

// Course-Instructor
router.get("/course-instructors", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Course_Instructor");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch course-instructors" });
  }
});

router.post("/course-instructors", async (req, res) => {
  try {
    const { Instructor_ID, Course_ID } = req.body;
    const result = await executeSP("sp_Insert_Course_Instructor", {
      Instructor_ID,
      Course_ID,
    });
    res.status(201).json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to assign instructor to course" });
  }
});

router.delete("/course-instructors", async (req, res) => {
  try {
    const { Instructor_ID, Course_ID } = req.body;
    const result = await executeSP("sp_Delete_Course_Instructor", {
      Instructor_ID,
      Course_ID,
    });
    res.json(result.recordset[0]);
  } catch (error) {
    res.status(500).json({ error: "Failed to remove instructor from course" });
  }
});

// Exams (view only for admin)
router.get("/exams", async (req, res) => {
  try {
    const result = await executeSP("sp_Select_Exam");
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: "Failed to fetch exams" });
  }
});

module.exports = router;
