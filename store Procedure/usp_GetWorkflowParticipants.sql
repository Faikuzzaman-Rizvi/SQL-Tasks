--Question 5: Write a stored procedure named usp_GetWorkflowParticipants that
--retrieves the participants associated with a given workflow, including their corresponding
--employee details, and orders the output according to the participant order.

CREATE PROCEDURE usp_GetWorkflowParticipants
    @WorkflowId BIGINT,
    @IncludeArchived BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    -- Check workflow exists
    IF NOT EXISTS (SELECT 1 FROM Workflow.Workflow WHERE Id = @WorkflowId)
    BEGIN
        RAISERROR('Workflow not found', 16, 1);
        RETURN;
    END
    -- Workflow participants
    SELECT
        p.Id AS ParticipantId,
        p.Name AS ParticipantName,
        p.WorkflowId,
        p.[Order] AS ParticipantOrder,
        p.WorkflowType,
        e.Id AS EmployeeId,
        e.FirstName + ' ' + ISNULL(e.LastName, '') AS EmployeeName,
        e.Email, e.Title, p.Archived, p.UpdatedOn
    FROM Workflow.Participant p
    INNER JOIN Main.Employee e ON p.UserId = e.Id
    -- Filter by workflow and Skip archived participants
    WHERE p.WorkflowId = @WorkflowId
      AND (@IncludeArchived = 1 OR p.Archived = 0)
    ORDER BY p.[Order], p.Id; -- Sort by participant order

    -- Participant summary
    SELECT
        COUNT(*) AS TotalParticipants,
        SUM(CASE WHEN p.Archived = 0 THEN 1 ELSE 0 END) AS ActiveParticipants,
        MAX(p.[Order]) AS MaxOrder
    FROM Workflow.Participant p
    WHERE p.WorkflowId = @WorkflowId;
END

-- Get active participants for workflow 2:
EXEC usp_GetWorkflowParticipants @WorkflowId = 2;

-- Include archived participants:
EXEC usp_GetWorkflowParticipants
    @WorkflowId = 3,
    @IncludeArchived = 1;
