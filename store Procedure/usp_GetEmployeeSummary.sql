--Question 2: Write a stored procedure named usp_GetEmployeeSummary that furnishes
--employee statistical data, including the total number of employees, active employees, and
--archived employees, with optional filtering capability by account.

CREATE PROCEDURE usp_GetEmployeeSummary
    @AccountId BIGINT = NULL,
    @TotalCount INT OUTPUT,
    @ActiveCount INT OUTPUT,
    @ArchivedCount INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
     -- calculate employee counts
    SELECT
        @TotalCount = COUNT(*),
        @ActiveCount = SUM(CASE WHEN Archived = 0 THEN 1 ELSE 0 END),
        @ArchivedCount = SUM(CASE WHEN Archived = 1 THEN 1 ELSE 0 END)
    FROM Main.Employee
    WHERE @AccountId IS NULL OR AccountId = @AccountId;

    -- return summary result
    SELECT
        COALESCE(@AccountId, 0) AS AccountId,
        COALESCE(@TotalCount, 0) AS TotalEmployees,
        COALESCE(@ActiveCount, 0) AS ActiveEmployees,
        COALESCE(@ArchivedCount, 0) AS ArchivedEmployees,
        CAST((@ActiveCount * 100.0 / NULLIF(@TotalCount, 0)) AS DECIMAL(5,2)) AS ActivePercentage;
END

-- Using OUTPUT parameters:
DECLARE @Total INT, @Active INT, @Archived INT;
EXEC usp_GetEmployeeSummary
    @AccountId = NULL,
    @TotalCount = @Total OUTPUT,
    @ActiveCount = @Active OUTPUT,
    @ArchivedCount = @Archived OUTPUT;
SELECT @Total AS Total, @Active AS Active, @Archived AS Archived;

-- Filter by a specific account:
DECLARE @T INT, @A INT, @R INT;
EXEC usp_GetEmployeeSummary @AccountId=3, @TotalCount=@T OUTPUT, @ActiveCount=@A OUTPUT, @ArchivedCount=@R OUTPUT;
