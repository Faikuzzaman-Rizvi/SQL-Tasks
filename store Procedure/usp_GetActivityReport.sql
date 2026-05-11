--Question 3: Write a stored procedure named usp_GetActivityReport that generates a
--report detailing activity counts stratified by type and action within a specified date range, 
--with aggregation performed by activity type.

CREATE PROCEDURE usp_GetActivityReport
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @MinimumCount INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    -- Set default dates
    IF @StartDate IS NULL SET @StartDate = DATEADD(MONTH, -1, GETDATE());
    IF @EndDate IS NULL SET @EndDate = GETDATE();

   -- Activity report
    SELECT
        al.ActivityType,
        al.Action,
        COUNT(*) AS ActivityCount,
        COUNT(DISTINCT al.UpdatedBy) AS UniqueUsers,
        MIN(al.UpdatedOn) AS FirstActivity,
        MAX(al.UpdatedOn) AS LastActivity
    FROM Main.ActivityLog al
    -- Filter by date and Group by activity type and action and Minimum activity filter
    WHERE al.UpdatedOn BETWEEN @StartDate AND @EndDate
    GROUP BY al.ActivityType, al.Action
    HAVING COUNT(*) >= @MinimumCount
    ORDER BY ActivityCount DESC, al.ActivityType, al.Action; --Show highest activity first

    -- Report summary
    SELECT
        COUNT(*) AS TotalActivities,
        COUNT(DISTINCT UpdatedBy) AS TotalUniqueUsers,
        COUNT(DISTINCT ActivityType) AS TotalActivityTypes,
        DATEDIFF(DAY, @StartDate, @EndDate) AS DaysInRange
    FROM Main.ActivityLog
    -- Filter by date
    WHERE UpdatedOn BETWEEN @StartDate AND @EndDate;
END

-- Default last month, all activities:
EXEC usp_GetActivityReport;

-- Custom date range, only types with 5+ occurrences:
EXEC usp_GetActivityReport
    @StartDate = '2024-06-01',
    @EndDate = '2024-06-30',
    @MinimumCount = 5;
