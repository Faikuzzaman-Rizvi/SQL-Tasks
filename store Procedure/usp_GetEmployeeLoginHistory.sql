--Question 6: Write a stored procedure named usp_GetEmployeeLoginHistory that returns
--the most recent login dates for employees, offering options to filter the results by a date range
--and to restrict the output to only those employees who have not logged in recently.

CREATE PROCEDURE usp_GetEmployeeLoginHistory
    @DaysSinceLastLogin INT = NULL,
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @IncludeNeverLoggedIn BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    -- Set default dates
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -6, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();

    -- Employee login history
    SELECT
        e.Id, e.EmployeeId,
        e.FirstName + ' ' + ISNULL(e.LastName, '') AS EmployeeName,
        e.Email, e.LastLogin,
         -- Days since last login
        CASE WHEN e.LastLogin IS NULL THEN NULL
             ELSE DATEDIFF(DAY, e.LastLogin, GETDATE())
        END AS DaysSinceLastLogin,
        e.Status, e.Archived,
        -- Employee activity status
        CASE
            WHEN e.LastLogin IS NULL THEN 'Never Logged In'
            WHEN DATEDIFF(DAY, e.LastLogin, GETDATE()) > 90 THEN 'Inactive'
            WHEN DATEDIFF(DAY, e.LastLogin, GETDATE()) > 30 THEN 'Low Activity'
            ELSE 'Active'
        END AS ActivityStatus
    FROM Main.Employee e
    WHERE e.Archived = 0 -- Skip archived employees and Apply filters
      AND ( (@IncludeNeverLoggedIn = 1 AND e.LastLogin IS NULL)
          OR (e.LastLogin BETWEEN @StartDate AND @EndDate)
          OR (@DaysSinceLastLogin IS NOT NULL
              AND DATEDIFF(DAY, e.LastLogin, GETDATE()) >= @DaysSinceLastLogin)  )
    ORDER BY CASE WHEN e.LastLogin IS NULL THEN 1 ELSE 0 END, e.LastLogin DESC; -- Latest login first

    -- Login summary
    SELECT
        COUNT(*) AS TotalEmployees,
        SUM(CASE WHEN LastLogin IS NULL THEN 1 ELSE 0 END) AS NeverLoggedIn,
        SUM(CASE WHEN DATEDIFF(DAY, LastLogin, GETDATE()) > 90 THEN 1 ELSE 0 END) AS InactiveOver90Days,
        SUM(CASE WHEN DATEDIFF(DAY, LastLogin, GETDATE()) <= 30 THEN 1 ELSE 0 END) AS ActiveLast30Days
    FROM [Main].[Employee]
    WHERE Archived = 0;
END

-- Default: all active employees, last 6 months:
EXEC usp_GetEmployeeLoginHistory;

-- Employees inactive for 60+ days:
EXEC usp_GetEmployeeLoginHistory
    @DaysSinceLastLogin = 60,
    @IncludeNeverLoggedIn = 1;

-- Custom date range:
EXEC usp_GetEmployeeLoginHistory
    @StartDate = '2024-01-01',
    @EndDate = '2024-06-30';
