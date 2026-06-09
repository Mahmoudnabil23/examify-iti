CREATE TABLE Persons (
    ID INT IDENTITY(1,1) PRIMARY KEY,  
	Name NVARCHAR(200),
	Password NVARCHAR(500) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    Type NVARCHAR(50) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_Person_Email UNIQUE (Email),
    CONSTRAINT CK_Person_Type CHECK (Type IN ('Student', 'Instructor', 'Admin'))
);

CREATE TABLE Departments (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Name NVARCHAR(255) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_Department_Name UNIQUE (Name)
);

CREATE TABLE Branches (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Name NVARCHAR(255) NOT NULL,
    Location NVARCHAR(255) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT UQ_Branch_Name UNIQUE (Name)
);

CREATE TABLE Courses (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    Code NVARCHAR(50) NOT NULL,
    CONSTRAINT UQ_Course_Code UNIQUE (Code)
);

CREATE TABLE Topics (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Name NVARCHAR(255) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    Description NVARCHAR(MAX) NULL
);

CREATE TABLE Exams (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Name NVARCHAR(255) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    Total_Marks INT NOT NULL,
    Attempts_Limit INT NOT NULL,
    Duration_Minutes INT NOT NULL,
    CONSTRAINT CK_Exam_Total_Marks CHECK (Total_Marks > 0),
    CONSTRAINT CK_Exam_Attempts_Limit CHECK (Attempts_Limit > 0),
    CONSTRAINT CK_Exam_Duration CHECK (Duration_Minutes > 0)
);

CREATE TABLE Questions (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Content NVARCHAR(MAX) NOT NULL,
    Points INT NOT NULL,
    Type NVARCHAR(50) NOT NULL,
    Created_At DATETIME2 NOT NULL DEFAULT GETDATE(),
    CONSTRAINT CK_Question_Points CHECK (Points >= 0),
    CONSTRAINT CK_Question_Type CHECK (Type IN ('MCQ', 'TrueFalse'))
);


CREATE TABLE Students (
    ID INT PRIMARY KEY,
    Intake NVARCHAR(50) NULL,
    CONSTRAINT FK_Student_Person FOREIGN KEY (ID) REFERENCES Persons(ID)
);

CREATE TABLE Instructors (
    ID INT PRIMARY KEY,
    IsExternal BIT NOT NULL,
    CONSTRAINT FK_Instructor_Person FOREIGN KEY (ID) REFERENCES Persons(ID)
);


CREATE TABLE Choices (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Content NVARCHAR(MAX) NOT NULL,
    Question_ID INT NOT NULL,
    CONSTRAINT FK_Choice_Question FOREIGN KEY (Question_ID) REFERENCES Questions(ID)
);

CREATE TABLE Attempts (
    ID INT IDENTITY(1,1) PRIMARY KEY,
	Started_At DATETIME2 NOT NULL,
    Submitted_At DATETIME2 NULL,
    Score DECIMAL(10,2) NULL,
    Attempt_Number INT NOT NULL,
    Exam_ID INT NOT NULL,
    Student_ID INT NOT NULL,
    CONSTRAINT FK_Attempt_Exam FOREIGN KEY (Exam_ID) REFERENCES Exams(ID),
    CONSTRAINT FK_Attempt_Student FOREIGN KEY (Student_ID) REFERENCES Students(ID),
    CONSTRAINT CK_Attempt_Number CHECK (Attempt_Number > 0),
    CONSTRAINT CK_Attempt_Score CHECK (Score IS NULL OR Score >= 0),
    CONSTRAINT CK_Attempt_Submitted CHECK (Submitted_At IS NULL OR Submitted_At >= Started_At)
);



CREATE TABLE Branch_Department (
    Branch_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    CONSTRAINT PK_Branch_Department PRIMARY KEY (Branch_ID, Department_ID),
    CONSTRAINT FK_Branch_Department_Branch FOREIGN KEY (Branch_ID) REFERENCES Branches(ID),
    CONSTRAINT FK_Branch_Department_Department FOREIGN KEY (Department_ID) REFERENCES Departments(ID)
);

CREATE TABLE Branch_Department_Person (
    Department_ID INT NOT NULL,
    Branch_ID INT NOT NULL,
    Person_ID INT NOT NULL,
    CONSTRAINT PK_Branch_Department_Person PRIMARY KEY (Department_ID, Branch_ID, Person_ID),
    CONSTRAINT FK_Branch_Department_Person_Department FOREIGN KEY (Department_ID) REFERENCES Departments(ID),
    CONSTRAINT FK_Branch_Department_Person_Branch FOREIGN KEY (Branch_ID) REFERENCES Branches(ID),
    CONSTRAINT FK_Branch_Department_Person_Person FOREIGN KEY (Person_ID) REFERENCES Persons(ID)
);

CREATE TABLE Course_Instructor (
    Instructor_ID INT NOT NULL,
    Course_ID INT NOT NULL,
    CONSTRAINT PK_Course_Instructor PRIMARY KEY (Instructor_ID, Course_ID),
    CONSTRAINT FK_Course_Instructor_Instructor FOREIGN KEY (Instructor_ID) REFERENCES Instructors(ID),
    CONSTRAINT FK_Course_Instructor_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID)
);

CREATE TABLE Course_Topic (
    Topic_ID INT NOT NULL,
    Course_ID INT NOT NULL,
    CONSTRAINT PK_Course_Topic PRIMARY KEY (Topic_ID, Course_ID),
    CONSTRAINT FK_Course_Topic_Topic FOREIGN KEY (Topic_ID) REFERENCES Topics(ID),
    CONSTRAINT FK_Course_Topic_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID)
);

CREATE TABLE Course_Department (
    Course_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    CONSTRAINT PK_Course_Department PRIMARY KEY (Course_ID, Department_ID),
    CONSTRAINT FK_Course_Department_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID),
    CONSTRAINT FK_Course_Department_Department FOREIGN KEY (Department_ID) REFERENCES Departments(ID)
);

CREATE TABLE Course_Student (
    Course_ID INT NOT NULL,
    Student_ID INT NOT NULL,
    CONSTRAINT PK_Course_Student PRIMARY KEY (Course_ID, Student_ID),
    CONSTRAINT FK_Course_Student_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID),
    CONSTRAINT FK_Course_Student_Student FOREIGN KEY (Student_ID) REFERENCES Students(ID)
);

CREATE TABLE Exam_Question (
    Exam_ID INT NOT NULL,
    Question_ID INT NOT NULL,
    Question_Order INT NULL,
    CONSTRAINT PK_Exam_Question PRIMARY KEY (Exam_ID, Question_ID),
    CONSTRAINT FK_Exam_Question_Exam FOREIGN KEY (Exam_ID) REFERENCES Exams(ID),
    CONSTRAINT FK_Exam_Question_Question FOREIGN KEY (Question_ID) REFERENCES Questions(ID),
    CONSTRAINT CK_Exam_Question_Order CHECK (Question_Order IS NULL OR Question_Order > 0)
);

CREATE TABLE Branch_Course_Department_Exam (
    Branch_ID INT NOT NULL,
    Course_ID INT NOT NULL,
    Exam_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    CONSTRAINT PK_Branch_Course_Department_Exam PRIMARY KEY (Branch_ID, Course_ID, Exam_ID, Department_ID),
    CONSTRAINT FK_Branch_Course_Department_Exam_Branch FOREIGN KEY (Branch_ID) REFERENCES Branches(ID),
    CONSTRAINT FK_Branch_Course_Department_Exam_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID),
    CONSTRAINT FK_Branch_Course_Department_Exam_Exam FOREIGN KEY (Exam_ID) REFERENCES Exams(ID),
    CONSTRAINT FK_Branch_Course_Department_Exam_Department FOREIGN KEY (Department_ID) REFERENCES Departments(ID)
);

CREATE TABLE Model_Answer (
    Choice_ID INT PRIMARY KEY,
    Question_ID INT NOT NULL,
    CONSTRAINT FK_Model_Answer_Choice FOREIGN KEY (Choice_ID) REFERENCES Choices(ID),
    CONSTRAINT FK_Model_Answer_Question FOREIGN KEY (Question_ID) REFERENCES Questions(ID)
);


CREATE TABLE Attempt_Response (
    Question_ID INT NOT NULL,
    Attempt_ID INT NOT NULL,
    Choice_ID INT NOT NULL,
    CONSTRAINT PK_Attempt_Response PRIMARY KEY (Question_ID, Attempt_ID, Choice_ID),
    CONSTRAINT FK_Attempt_Response_Question FOREIGN KEY (Question_ID) REFERENCES Questions(ID),
    CONSTRAINT FK_Attempt_Response_Attempt FOREIGN KEY (Attempt_ID) REFERENCES Attempts(ID),
    CONSTRAINT FK_Attempt_Response_Choice FOREIGN KEY (Choice_ID) REFERENCES Choices(ID)
);

CREATE TABLE Course_Question_Topic (
    Topic_ID INT NOT NULL,
    Course_ID INT NOT NULL,
    Question_ID INT NOT NULL,
    CONSTRAINT PK_Course_Question_Topic PRIMARY KEY (Topic_ID, Course_ID, Question_ID),
    CONSTRAINT FK_Course_Question_Topic_Topic FOREIGN KEY (Topic_ID) REFERENCES Topics(ID),
    CONSTRAINT FK_Course_Question_Topic_Course FOREIGN KEY (Course_ID) REFERENCES Courses(ID),
    CONSTRAINT FK_Course_Question_Topic_Question FOREIGN KEY (Question_ID) REFERENCES Questions(ID)
);



CREATE INDEX IX_Student_Person ON Students(ID);
CREATE INDEX IX_Instructor_Person ON Instructors(ID);
CREATE INDEX IX_Choice_Question ON Choices(Question_ID);
CREATE INDEX IX_Attempt_Exam ON Attempts(Exam_ID);
CREATE INDEX IX_Attempt_Student ON Attempts(Student_ID);
CREATE INDEX IX_Person_Email ON Persons(Email);
CREATE INDEX IX_Course_Code ON Courses(Code);
CREATE INDEX IX_Exam_Question_Question ON Exam_Question(Question_ID);
CREATE INDEX IX_Attempt_Response_Attempt ON Attempt_Response(Attempt_ID);
CREATE INDEX IX_Attempt_Response_Choice ON Attempt_Response(Choice_ID);




ALTER TABLE Model_Answer
ADD CONSTRAINT UQ_Model_Answer UNIQUE (Question_ID);