--Question 4: Write a stored procedure named usp_SearchContacts designed to facilitate the
--search for contacts based on name or email address, incorporating support for pagination. The
--procedure should return both the search results and the total count of matching records.

CREATE PROCEDURE usp_SearchContacts
    @SearchTerm NVARCHAR(255) = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 25,
    @IncludeArchived BIT = 0,
    @TotalRecords   INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    -- Fix invalid page values
    IF @PageNumber < 1 SET @PageNumber = 1;
    IF @PageSize < 1 OR @PageSize > 100 SET @PageSize   = 25;
    -- Pagination offset
    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    -- Total matching records
    SELECT @TotalRecords = COUNT(*)
    FROM Main.Contact c
    WHERE (@IncludeArchived = 1 OR c.Archived = 0)
      AND (@SearchTerm IS NULL
           OR c.Name  LIKE '%' + @SearchTerm + '%'
           OR c.Email LIKE '%' + @SearchTerm + '%');
    -- Contact list
    SELECT
        c.Id, c.Name, c.Email, c.Phone, c.Archived,
        @TotalRecords AS TotalRecords,
        CEILING(@TotalRecords * 1.0 / @PageSize) AS TotalPages,
        @PageNumber AS CurrentPage
    FROM Main.Contact c
    -- Apply filters
    WHERE (@IncludeArchived = 1 OR c.Archived = 0)
      AND (@SearchTerm IS NULL
           OR c.Name  LIKE '%' + @SearchTerm + '%'
           OR c.Email LIKE '%' + @SearchTerm + '%')
    ORDER BY c.Name -- Sort by name
    OFFSET @Offset ROWS -- Pagination
    FETCH NEXT @PageSize ROWS ONLY;
END

-- Search for 'john', page 1, 10 per page:
DECLARE @Total INT;
EXEC usp_SearchContacts
    @SearchTerm = 'john',
    @PageNumber = 1,
    @PageSize = 10,
    @IncludeArchived = 0,
    @TotalRecords = @Total OUTPUT;
SELECT @Total AS TotalMatches;

-- Default: all active contacts, page 1, 25 per page:
DECLARE @T INT;
EXEC usp_SearchContacts @TotalRecords = @T OUTPUT;
