--Question 1: Write a stored procedure named usp_GetEmployeeActivityLog, proposed to
--retrieve employee activity records. The procedure must accommodate optional filtering
--parameters, specifically: Employee ID, a defined date range, and a maximum row limit for the result set.


CREATE PROCEDURE usp_GetEmployeeActivityLog
    @EmployeeId BIGINT = NULL,
    @StartDate DATETIME2 = NULL,
    @EndDate DATETIME2 = NULL,
    @TopRows INT = 50
AS
BEGIN
    SET NOCOUNT ON; 
    IF @TopRows IS NULL OR @TopRows <= 0 SET @TopRows = 50; -- set default row limit
    IF @TopRows > 1000 SET @TopRows = 1000; -- limit max rows to avoid heavy load
    IF @EndDate IS NULL SET @EndDate = GETDATE(); -- default end date is today
    IF @StartDate IS NULL SET @StartDate = DATEADD(DAY, -30, @EndDate); --default start date is last 30 days
    IF @StartDate > @EndDate SET @StartDate = @EndDate; -- fix wrong date range

    -- get latest employee activity records
    SELECT TOP (@TopRows)
        al.Id, al.ActivityType, al.Action, al.Description, al.UpdatedOn,
        e.FirstName + ' ' + COALESCE(e.LastName, '') AS EmployeeName,
        e.Email, al.IP, al.Impersonated, al.EntityId
    FROM Main.ActivityLog al
    INNER JOIN Main.Employee e ON al.UpdatedBy = e.Id

    -- Apply optional filters
    WHERE  (@EmployeeId IS NULL OR al.UpdatedBy = @EmployeeId) 
      AND  al.UpdatedOn >= @StartDate
      AND  al.UpdatedOn <= @EndDate
      AND  e.Archived = 0
    ORDER BY al.UpdatedOn DESC; -- latest first
END

-- All optional params omitted (last 30 days, all employees, top 50):
EXEC usp_GetEmployeeActivityLog;

-- Filter by employee, custom date range, limit 100 rows:
EXEC usp_GetEmployeeActivityLog
    @EmployeeId = 158,
    @StartDate = '2025-01-01',
    @EndDate = '2025-12-31',
    @TopRows = 100;

