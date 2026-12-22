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