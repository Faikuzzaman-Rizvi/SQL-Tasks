--Question 7: Write a stored procedure named usp_GenerateActivityDashboard that
--compiles a comprehensive dashboard showcasing activity metrics per employee, encompassing
--activity counts, the timestamp of the last activity, and the distribution of activity types.

CREATE PROCEDURE usp_GenerateActivityDashboard
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @TopEmployees INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    -- Set default date range
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();
    -- Limit employee count
    IF @TopEmployees < 1 OR @TopEmployees > 100 SET @TopEmployees = 10;

    -- Get most active employees for the selected period
    SELECT TOP (@TopEmployees)
        e.Id AS EmployeeId,
        e.FirstName + ' ' + ISNULL(e.LastName, '') AS EmployeeName,
        e.Email, e.Title,
        COUNT(al.Id) AS TotalActivities,
        MAX(al.UpdatedOn) AS LastActivity,
        COUNT(DISTINCT al.ActivityType) AS UniqueActivityTypes,
        COUNT(DISTINCT CAST(al.UpdatedOn AS DATE)) AS ActiveDays
    FROM Main.Employee e
    INNER JOIN Main.ActivityLog al ON e.Id = al.UpdatedBy
    -- Filter by date and Skip archived employees
    WHERE al.UpdatedOn BETWEEN @StartDate AND @EndDate
      AND e.Archived = 0 
    GROUP BY e.Id, e.FirstName, e.LastName, e.Email, e.Title
    ORDER BY TotalActivities DESC;

    -- Activity breakdown
    SELECT
        al.ActivityType, al.Action,
        COUNT(*) AS Count,
        COUNT(DISTINCT al.UpdatedBy) AS UniqueUsers,
        CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER() AS DECIMAL(5,2)) AS Percentage -- Calculate activity percentage
    FROM Main.ActivityLog al
    WHERE al.UpdatedOn BETWEEN @StartDate AND @EndDate
    GROUP BY al.ActivityType, al.Action
    ORDER BY Count DESC;

    -- Daily activity report
    SELECT
        CAST(UpdatedOn AS DATE) AS ActivityDate,
        COUNT(*) AS ActivityCount,
        COUNT(DISTINCT UpdatedBy) AS UniqueUsers
    FROM Main.ActivityLog
    WHERE UpdatedOn BETWEEN @StartDate AND @EndDate
    GROUP BY CAST(UpdatedOn AS DATE) -- Group by day
    ORDER BY ActivityDate;

    -- Dashboard summary
    SELECT
        COUNT(*) AS TotalActivities,
        COUNT(DISTINCT UpdatedBy) AS TotalUniqueUsers,
        COUNT(DISTINCT ActivityType) AS TotalActivityTypes,
        MIN(UpdatedOn) AS FirstActivity,
        MAX(UpdatedOn) AS LastActivity,
        DATEDIFF(DAY, @StartDate, @EndDate) AS DaysInRange,
        CAST(COUNT(*) * 1.0 / NULLIF(DATEDIFF(DAY, @StartDate, @EndDate), 0)
            AS DECIMAL(10,2)) AS AvgActivitiesPerDay
    FROM Main.ActivityLog
    WHERE UpdatedOn BETWEEN @StartDate AND @EndDate;
END

-- Default dashboard (last month, top 10 employees):
EXEC usp_GenerateActivityDashboard;

-- Custom period, top 5 employees:
EXEC usp_GenerateActivityDashboard
    @StartDate = '2024-01-01',
    @EndDate = '2024-03-31',
    @TopEmployees = 5;
