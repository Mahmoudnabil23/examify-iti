/**
 * API Helper Functions for ITI Examination System
 */

const API_BASE = "/api";

// Generic fetch wrapper
async function apiRequest(endpoint, options = {}) {
  const url = `${API_BASE}${endpoint}`;

  const config = {
    headers: {
      "Content-Type": "application/json",
      ...options.headers,
    },
    credentials: "include",
    ...options,
  };

  if (options.body && typeof options.body === "object") {
    config.body = JSON.stringify(options.body);
  }

  try {
    const response = await fetch(url, config);

    // Handle Auth Errors First
    if (response.status === 401 || response.status === 403) {
      const path = window.location.pathname;
      if (path !== "/" && path !== "/index.html") {
        window.location.href = "/";
      }
      throw new Error("Session expired. Please login again.");
    }

    let data;
    const contentType = response.headers.get("content-type");
    if (contentType && contentType.includes("application/json")) {
      data = await response.json();
    } else {
      if (!response.ok) {
        throw new Error(
          `Server Error (${response.status}): ${response.statusText}`
        );
      }
      data = await response.text();
    }

    if (!response.ok) {
      throw new Error(data.error || data.message || "Request failed");
    }

    return data;
  } catch (error) {
    console.error("API Error:", error);
    throw error;
  }
}

// Auth API
const auth = {
  login: (email, password) =>
    apiRequest("/auth/login", { method: "POST", body: { email, password } }),

  logout: () => apiRequest("/auth/logout", { method: "POST" }),

  me: () => apiRequest("/auth/me"),
};

// Admin API
const admin = {
  // Branches
  getBranches: () => apiRequest("/admin/branches"),
  getBranch: (id) => apiRequest(`/admin/branches/${id}`),
  createBranch: (data) =>
    apiRequest("/admin/branches", { method: "POST", body: data }),
  updateBranch: (id, data) =>
    apiRequest(`/admin/branches/${id}`, { method: "PUT", body: data }),
  deleteBranch: (id) =>
    apiRequest(`/admin/branches/${id}`, { method: "DELETE" }),

  // Branch-Department Relationships
  // Branch-Department Relationships
  getBranchDepartments: () => apiRequest("/admin/branch-departments"),
  createBranchDepartment: (data) =>
    apiRequest("/admin/branch-departments", { method: "POST", body: data }),
  deleteBranchDepartment: (data) =>
    apiRequest("/admin/branch-departments", { method: "DELETE", body: data }),

  // Departments
  getDepartments: () => apiRequest("/admin/departments"),
  getDepartment: (id) => apiRequest(`/admin/departments/${id}`),
  createDepartment: (data) =>
    apiRequest("/admin/departments", { method: "POST", body: data }),
  getDepartmentCourses: (id) => apiRequest(`/admin/departments/${id}/courses`),
  updateDepartment: (id, data) =>
    apiRequest(`/admin/departments/${id}`, { method: "PUT", body: data }),
  deleteDepartment: (id) =>
    apiRequest(`/admin/departments/${id}`, { method: "DELETE" }),

  // Courses
  getCourses: () => apiRequest("/admin/courses"),
  getCourse: (id) => apiRequest(`/admin/courses/${id}`),
  createCourse: (data) =>
    apiRequest("/admin/courses", { method: "POST", body: data }),
  updateCourse: (id, data) =>
    apiRequest(`/admin/courses/${id}`, { method: "PUT", body: data }),
  deleteCourse: (id) =>
    apiRequest(`/admin/courses/${id}`, { method: "DELETE" }),

  // Topics
  getTopics: () => apiRequest("/admin/topics"),
  createTopic: (data) =>
    apiRequest("/admin/topics", { method: "POST", body: data }),
  updateTopic: (id, data) =>
    apiRequest(`/admin/topics/${id}`, { method: "PUT", body: data }),
  deleteTopic: (id) => apiRequest(`/admin/topics/${id}`, { method: "DELETE" }),

  // Students
  getStudents: () => apiRequest("/admin/students"),
  createStudent: (data) =>
    apiRequest("/admin/students", { method: "POST", body: data }),
  updateStudent: (id, data) =>
    apiRequest(`/admin/students/${id}`, { method: "PUT", body: data }),
  deleteStudent: (id) =>
    apiRequest(`/admin/students/${id}`, { method: "DELETE" }),

  // Instructors
  getInstructors: () => apiRequest("/admin/instructors"),
  getInstructorCourses: (id) => apiRequest(`/admin/instructors/${id}/courses`),
  getInstructorBranches: (id) =>
    apiRequest(`/admin/instructors/${id}/branches`),
  createInstructor: (data) =>
    apiRequest("/admin/instructors", { method: "POST", body: data }),
  updateInstructor: (id, data) =>
    apiRequest(`/admin/instructors/${id}`, { method: "PUT", body: data }),
  deleteInstructor: (id) =>
    apiRequest(`/admin/instructors/${id}`, { method: "DELETE" }),

  // Assignments
  getCourseStudents: () => apiRequest("/admin/course-students"),
  assignStudentToCourse: (data) =>
    apiRequest("/admin/course-students", { method: "POST", body: data }),
  removeStudentFromCourse: (data) =>
    apiRequest("/admin/course-students", { method: "DELETE", body: data }),

  getCourseInstructors: () => apiRequest("/admin/course-instructors"),
  assignInstructorToCourse: (data) =>
    apiRequest("/admin/course-instructors", { method: "POST", body: data }),
  removeInstructorFromCourse: (data) =>
    apiRequest("/admin/course-instructors", { method: "DELETE", body: data }),

  // Exams (view only)
  getExams: () => apiRequest("/admin/exams"),
};

// Instructor API
const instructor = {
  // My Courses
  getMyCourses: () => apiRequest("/instructor/my-courses"),

  // Questions
  getQuestions: (courseId) =>
    apiRequest(
      `/instructor/questions${courseId ? `?courseId=${courseId}` : ""}`
    ),
  getQuestion: (id) => apiRequest(`/instructor/questions/${id}`),
  createQuestion: (data) =>
    apiRequest("/instructor/questions", { method: "POST", body: data }),
  updateQuestion: (id, data) =>
    apiRequest(`/instructor/questions/${id}`, { method: "PUT", body: data }),
  deleteQuestion: (id) =>
    apiRequest(`/instructor/questions/${id}`, { method: "DELETE" }),

  // Topics
  getTopics: (courseId) =>
    apiRequest(`/instructor/topics${courseId ? `?courseId=${courseId}` : ""}`),

  // Exams
  getExams: () => apiRequest("/instructor/exams"),
  getExam: (id) => apiRequest(`/instructor/exams/${id}`),
  generateExam: (data) =>
    apiRequest("/instructor/generate-exam", { method: "POST", body: data }),

  // For exam linking
  getBranches: () => apiRequest("/instructor/branches"),
  getDepartments: () => apiRequest("/instructor/departments"),
};

// Student API
const student = {
  // My Courses
  getMyCourses: () => apiRequest("/student/my-courses"),

  // Exams
  getAvailableExams: () => apiRequest("/student/available-exams"),
  startExam: (examId) => apiRequest(`/student/exams/${examId}/start`),
  submitExam: (examId, answers) =>
    apiRequest(`/student/exams/${examId}/submit`, {
      method: "POST",
      body: { answers },
    }),
  getExamResults: (examId, attemptId) =>
    apiRequest(
      `/student/exams/${examId}/results${
        attemptId ? `?attemptId=${attemptId}` : ""
      }`
    ),

  // History
  getMyAttempts: () => apiRequest("/student/my-attempts"),
};

// Utility functions
function showLoader() {
  const loader = document.createElement("div");
  loader.id = "global-loader";
  loader.className = "loading-overlay";
  loader.innerHTML = '<div class="spinner"></div>';
  document.body.appendChild(loader);
}

function hideLoader() {
  const loader = document.getElementById("global-loader");
  if (loader) loader.remove();
}

function showAlert(message, type = "success") {
  const alertDiv = document.createElement("div");
  alertDiv.className = `alert alert-${type}`;
  alertDiv.textContent = message;
  alertDiv.style.position = "fixed";
  alertDiv.style.top = "20px";
  alertDiv.style.right = "20px";
  alertDiv.style.zIndex = "9999";
  alertDiv.style.maxWidth = "400px";
  document.body.appendChild(alertDiv);

  setTimeout(() => alertDiv.remove(), 3000);
}

function formatDate(dateString) {
  if (!dateString) return "-";
  return new Date(dateString).toLocaleString();
}

function redirectBasedOnRole(userType) {
  switch (userType) {
    case "Admin":
      window.location.href = "/admin/dashboard.html";
      break;
    case "Instructor":
      window.location.href = "/instructor/dashboard.html";
      break;
    case "Student":
      window.location.href = "/student/dashboard.html";
      break;
    default:
      window.location.href = "/";
  }
}

async function checkAuth() {
  try {
    const data = await auth.me();
    return data.user;
  } catch (error) {
    return null;
  }
}

async function logout() {
  try {
    await auth.logout();
    window.location.href = "/";
  } catch (error) {
    console.error("Logout error:", error);
    window.location.href = "/";
  }
}
