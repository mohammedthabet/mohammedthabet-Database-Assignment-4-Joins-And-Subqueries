USE LmsTrainingLab;
GO

-- Task 01
-- Course prices are unavailable in the provided database.
SELECT
    c.Code AS Code,
    UPPER(c.Title) AS Course,
    d.Name AS Department,
    c.CreditHours,
    CAST(NULL AS DECIMAL(12, 2)) AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON c.DepartmentId = d.Id
WHERE c.IsActive = 1
ORDER BY Price DESC, Code ASC;

-- Task 02
SELECT
    d.Code AS DeptCode,
    d.Name AS Department,
    c.Code AS CourseCode,
    COALESCE(c.Title, 'No Courses Available') AS Course
FROM academic.Departments AS d
LEFT JOIN academic.Courses AS c
    ON d.Id = c.DepartmentId
ORDER BY d.Name, c.Title;

-- Task 03
SELECT
    s.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    u.Email,
    COALESCE(u.PhoneNumber, 'Not Provided') AS Phone,
    s.AdmissionDate AS Admitted,
    DATEDIFF(DAY, s.AdmissionDate, SYSUTCDATETIME())
        AS DaysSinceAdmission,
    s.CurrentGpa AS GPA
FROM [identity].StudentProfiles AS s
INNER JOIN [identity].Users AS u
    ON s.UserId = u.Id
ORDER BY s.AdmissionDate DESC, s.StudentNumber;

-- Task 04
-- Course prices are unavailable in the provided database.
SELECT
    c.Code,
    c.Title AS Course,
    c.CreditHours,
    CAST(NULL AS DECIMAL(12, 2)) AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
    AND NOT EXISTS
    (
        SELECT 1
        FROM content.CourseModules AS m
        WHERE m.CourseId = c.Id
    )
ORDER BY c.CreditHours DESC, c.Title;

-- Task 05
SELECT
    s.StudentNumber AS StudentNo,
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS Total,
    i.PaidAmount AS Paid,
    i.TotalAmount - i.PaidAmount AS Remaining,
    i.DueAtUtc AS DueUtc,
    DATEDIFF(DAY, SYSUTCDATETIME(), i.DueAtUtc)
        AS DaysUntilDue
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS s
    ON i.StudentId = s.Id
WHERE i.TotalAmount > i.PaidAmount
ORDER BY Remaining DESC, i.InvoiceNumber;

-- Task 06
SELECT
    i.InvoiceNumber AS Invoice,
    i.TotalAmount AS InvoiceTotal,
    COALESCE(p.Amount, 0) AS Payment,
    p.PaidAtUtc,
    CASE
        WHEN p.Id IS NULL THEN 'No Qualifying Payment'
        ELSE 'Payment Recorded'
    END AS Status
FROM finance.Invoices AS i
LEFT JOIN finance.Payments AS p
    ON i.Id = p.InvoiceId
    AND p.Amount >= 500
ORDER BY i.InvoiceNumber, p.PaidAtUtc DESC;

-- Task 07
SELECT
    c.Title AS Course,
    CONCAT(c.Code, '-', s.SectionCode) AS Section,
    t.Name AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON s.CourseId = c.Id
INNER JOIN delivery.AcademicTerms AS t
    ON s.TermId = t.Id
WHERE c.IsActive = 1
ORDER BY t.StartDate DESC, Section;

-- Task 08
SELECT
    s.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS FullName,
    sec.SectionCode AS Section,
    e.EnrolledAtUtc,
    e.FinalScore,
    COALESCE(e.FinalGrade, 'Pending') AS Grade
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS s
    ON e.StudentId = s.Id
INNER JOIN [identity].Users AS u
    ON s.UserId = u.Id
INNER JOIN delivery.Sections AS sec
    ON e.SectionId = sec.Id
ORDER BY e.FinalScore DESC, s.StudentNumber;

-- Task 09
SELECT
    c.Title AS Course,
    m.Title AS Module,
    l.Title AS Lesson,
    COALESCE(l.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN m.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 0 THEN 'Draft'
        ELSE 'Ready'
    END AS Status
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS m
    ON c.Id = m.CourseId
LEFT JOIN content.Lessons AS l
    ON m.Id = l.ModuleId
ORDER BY c.Title, m.SortOrder, l.SortOrder;

-- Task 10
SELECT
    i.EmployeeNumber AS EmployeeNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Instructor,
    i.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, i.HireDate, SYSUTCDATETIME())
        AS MonthsOfService,
    CASE
        WHEN si.Id IS NULL THEN NULL
        WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS Responsibility
FROM [identity].InstructorProfiles AS i
INNER JOIN [identity].Users AS u
    ON i.UserId = u.Id
LEFT JOIN delivery.SectionInstructors AS si
    ON i.Id = si.InstructorId
LEFT JOIN delivery.Sections AS s
    ON si.SectionId = s.Id
LEFT JOIN academic.Courses AS c
    ON s.CourseId = c.Id
ORDER BY i.HireDate, Instructor;

-- Task 11
SELECT
    s.StudentNumber AS StudentNo,
    CONCAT(u.FirstName, ' ', u.LastName) AS Name,
    c.Code,
    c.Title AS Course,
    sec.SectionCode AS Section,
    c.PassingScore AS PassMark,
    e.FinalScore AS Score,
    e.FinalScore - c.PassingScore AS Difference,
    CASE
        WHEN e.FinalScore IS NULL THEN 'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
        ELSE 'Failed'
    END AS Result
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS s
    ON e.StudentId = s.Id
INNER JOIN [identity].Users AS u
    ON s.UserId = u.Id
INNER JOIN delivery.Sections AS sec
    ON e.SectionId = sec.Id
INNER JOIN academic.Courses AS c
    ON sec.CourseId = c.Id
ORDER BY c.Title, e.FinalScore DESC;

-- Task 12
SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity,
    COUNT(*) AS SeatsTaken,
    s.Capacity - COUNT(*) AS SeatsLeft,
    CAST(
        COUNT(*) * 100.0 / NULLIF(s.Capacity, 0)
        AS DECIMAL(10, 2)
    ) AS OccupancyPercent
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e
    ON s.Id = e.SectionId
INNER JOIN ref.EnrollmentStatuses AS es
    ON e.EnrollmentStatusId = es.Id
WHERE c.IsActive = 1
    AND es.CountsTowardCapacity = 1
GROUP BY s.Id, c.Title, s.SectionCode, s.Capacity
HAVING COUNT(*) >= 20
ORDER BY OccupancyPercent DESC, s.SectionCode;

-- Task 13
SELECT
    c.Code,
    c.Title AS Course,
    COUNT(*) AS Graded,
    MAX(e.FinalScore) AS Highest,
    MIN(e.FinalScore) AS Lowest,
    CAST(AVG(e.FinalScore) AS DECIMAL(5, 2)) AS Average,
    SUM(
        CASE WHEN e.FinalScore >= c.PassingScore
            THEN 1 ELSE 0 END
    ) AS Passed,
    SUM(
        CASE WHEN e.FinalScore < c.PassingScore
            THEN 1 ELSE 0 END
    ) AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s
    ON c.Id = s.CourseId
INNER JOIN delivery.Enrollments AS e
    ON s.Id = e.SectionId
WHERE c.IsActive = 1
    AND e.FinalScore IS NOT NULL
GROUP BY c.Id, c.Code, c.Title
HAVING COUNT(*) >= 10
    AND AVG(e.FinalScore) >= 85
ORDER BY Average DESC, c.Code;

-- Task 14
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS MonthNo,
    DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s
    ON e.SectionId = s.Id
WHERE e.EnrolledAtUtc >= DATEFROMPARTS(
    YEAR(SYSUTCDATETIME()), 1, 1
)
AND e.EnrolledAtUtc < DATEFROMPARTS(
    YEAR(SYSUTCDATETIME()) + 1, 1, 1
)
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc),
    DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY [Year], MonthNo;

-- Task 15
-- Course prices are unavailable in the provided database.
;WITH OpenCourses AS
(
    SELECT
        Code,
        Title,
        CAST(NULL AS DECIMAL(12, 2)) AS Price
    FROM academic.Courses
    WHERE IsActive = 1
)
SELECT
    Code,
    Title AS Course,
    Price
FROM OpenCourses
WHERE Price > (
    SELECT AVG(Price)
    FROM OpenCourses
    WHERE Price IS NOT NULL
)
ORDER BY Price DESC, Code;

-- Task 16
-- Course prices are unavailable in the provided database.
SELECT
    c.Code,
    c.Title AS Course,
    c.CreditHours,
    CAST(NULL AS DECIMAL(12, 2)) AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
    AND c.CreditHours IN
    (
        SELECT DISTINCT TOP (2)
            CreditHours
        FROM academic.Courses
        WHERE IsActive = 1
        ORDER BY CreditHours DESC
    )
ORDER BY c.CreditHours DESC, Price DESC, c.Code;

-- Task 17
-- Course prices are unavailable in the provided database.
;WITH OpenCourses AS
(
    SELECT
        Code,
        Title,
        CreditHours,
        CAST(NULL AS DECIMAL(12, 2)) AS Price
    FROM academic.Courses
    WHERE IsActive = 1
)
SELECT
    Code,
    Title AS Course,
    CreditHours,
    Price
FROM OpenCourses
WHERE Price =
(
    SELECT MAX(Price)
    FROM OpenCourses
    WHERE Price < (
        SELECT MAX(Price)
        FROM OpenCourses
        WHERE Price IS NOT NULL
    )
)
ORDER BY CreditHours DESC, Course, Code;

-- Task 18
-- Course prices are unavailable in the provided database.
;WITH OpenCourses AS
(
    SELECT
        DepartmentId,
        Code,
        Title,
        CAST(NULL AS DECIMAL(12, 2)) AS Price
    FROM academic.Courses
    WHERE IsActive = 1
)
SELECT
    UPPER(d.Name) AS Department,
    c.Code,
    c.Title AS Course,
    c.Price
FROM OpenCourses AS c
INNER JOIN academic.Departments AS d
    ON c.DepartmentId = d.Id
WHERE c.Price =
(
    SELECT MAX(c2.Price)
    FROM OpenCourses AS c2
    WHERE c2.DepartmentId = c.DepartmentId
        AND c2.Price IS NOT NULL
)
ORDER BY d.Name, c.Title, c.Code;


-- Task 19
SELECT
    d.Name AS Department,
    COUNT(*) AS GradedCourses,
    CAST(
        AVG(ca.CourseAverage) AS DECIMAL(5, 2)
    ) AS DepartmentAverage
FROM
(
    SELECT
        c.Id AS CourseId,
        c.DepartmentId,
        AVG(e.FinalScore) AS CourseAverage
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON c.Id = s.CourseId
    INNER JOIN delivery.Enrollments AS e
        ON s.Id = e.SectionId
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.Id, c.DepartmentId
) AS ca
INNER JOIN academic.Departments AS d
    ON ca.DepartmentId = d.Id
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, d.Name;

-- Task 20

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;


-- Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

-- Verify that both developers return identical results

;WITH A AS
(
    SELECT DISTINCT
        s.Id,
        s.StudentNumber
    FROM [identity].StudentProfiles AS s
    INNER JOIN delivery.Enrollments AS e
        ON e.StudentId = s.Id
),
B AS
(
    SELECT
        s.Id,
        s.StudentNumber
    FROM [identity].StudentProfiles AS s
    WHERE EXISTS
    (
        SELECT 1
        FROM delivery.Enrollments AS e
        WHERE e.StudentId = s.Id
    )
),
AOnly AS
(
    SELECT Id, StudentNumber FROM A
    EXCEPT
    SELECT Id, StudentNumber FROM B
),
BOnly AS
(
    SELECT Id, StudentNumber FROM B
    EXCEPT
    SELECT Id, StudentNumber FROM A
)
SELECT
    (SELECT COUNT(*) FROM A) AS RowsA,
    (SELECT COUNT(*) FROM B) AS RowsB,
    (SELECT COUNT(*) FROM AOnly) AS AOnly,
    (SELECT COUNT(*) FROM BOnly) AS BOnly;