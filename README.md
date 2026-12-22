
# Database Assignment 4 — Connect, Summarize & Compare

## Student Information

- Name: Mohammed Thabet
- Track: Backend .NET
- Database: LmsTrainingLab

## How to Run

1. Open SQL Server Management Studio (SSMS).
2. Connect to the SQL Server instance.
3. Ensure that LmsTrainingLab is installed.
4. Open queries/assignment-4.sql.
5. Execute the script.

## Performance Investigation

The Task 20 performance report is available in [performance/TASK-20.md](performance/TASK-20.md).

## Database Limitation

The installed version of LmsTrainingLab does not contain a course-price column in academic.Courses.

The invoice items in this database instance also have no populated enrollment references that would allow course prices to be determined reliably.

Tasks 01, 04, and 16 therefore return NULL for unavailable course prices.

Tasks 15, 17, and 18 implement the required comparison logic, but meaningful price-based results cannot be determined from the available data.

No artificial prices were introduced, and the database schema was not modified.

