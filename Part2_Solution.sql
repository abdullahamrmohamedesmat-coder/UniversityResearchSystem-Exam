--Question_#1
SELECT 
    r.Id AS ResearcherId,
    r.FirstName,
    r.LastName,
    p.Id AS ProjectId,
    p.Title AS ProjectTitle,
    w.Role,
    w.JoinDate,
    w.HoursPerWeek
FROM Researcher r
LEFT JOIN WorksOn w 
    ON r.Id = w.ResearcherId
LEFT JOIN ResearchProject p 
    ON w.ProjectId = p.Id;


-- Question 2
SELECT DISTINCT
    p.Title AS ProjectTitle,
    r.FirstName + ' ' + r.LastName AS FullName,
    r.Email
FROM ResearchProject p
JOIN Researcher r
    ON p.LeaderId = r.Id
JOIN Funds f
    ON p.Id = f.ProjectId;

--Question_3
    SELECT 
    r.FirstName,
    r.LastName,
    p.Title AS PublicationTitle
FROM Researcher r, Publication p;
--High Resource Consumption and Performance Issues: Generating and returning a massive amount of rows consumes excessive CPU
--Question_4
SELECT 
    sup.FirstName + ' ' + sup.LastName AS SupervisorName,
    sub.FirstName + ' ' + sub.LastName AS SupervisedResearcherName,
    s.SupervisionStartDate,
    s.Role
FROM Supervises s
JOIN Researcher sup ON s.SupervisorId = sup.Id
JOIN Researcher sub ON s.SupervisedId = sub.Id;

--Q5
SELECT DISTINCT r.Id, r.FirstName, r.LastName
FROM Researcher r
JOIN Publishes pub ON r.Id = pub.ResearcherId
WHERE r.Id NOT IN (
    SELECT w.ResearcherId
    FROM WorksOn w
    JOIN ResearchProject p ON w.ProjectId = p.Id
    WHERE p.Status = 'Active'
);

--Q6
SELECT TOP 5 WITH TIES *
FROM Publication
ORDER BY CitationCount DESC;

--Q7
SELECT *
FROM Researcher
ORDER BY LastName
OFFSET 10 ROWS FETCH NEXT 10 ROWS ONLY;

--Q8
--Yes, when paired with the same ORDER BY clause ORDER BY LastName and starting at OFFSET 0 ROWS FETCH NEXT 3 ROWS  both queries return the exact same first 3 rows
--Advantegs
--OFFSET allows skipping a specific number of rows  OFFSET 10 ROWS for page 2, whereas TOP always starts from the beginning of the result set
--Works cleanly with standard paging patterns alongside ORDER BY without needing extra workarounds for middle pages

--Q9

SELECT 
    FirstName,
    LastName,
    Building,
    DateOfBirth,
    ROW_NUMBER() OVER (
        PARTITION BY Building 
        ORDER BY DateOfBirth ASC
    ) AS SeqNumber
FROM Researcher;

--Q10
SELECT 
    Title,
    Type,
    CitationCount,
    RANK() OVER (PARTITION BY PublicationType ORDER BY CitationCount DESC) AS CitationRank
FROM Publication;

--Q11

SELECT 
    Title,
    Status,
    Budget,
    RANK() OVER (
        PARTITION BY Status 
        ORDER BY Budget DESC
    ) AS RankWithGaps,
    DENSE_RANK() OVER (
        PARTITION BY Status 
        ORDER BY Budget DESC
    ) AS RankWithoutGaps
FROM ResearchProject;

--Q12

SELECT 
    r.Id,
    r.FirstName + ' ' + r.LastName AS ResearcherName,
    COUNT(p.PublicationId) AS PublicationCount,
    NTILE(4) OVER (ORDER BY COUNT(p.PublicationId) DESC) AS GroupNumber
FROM Researcher r
LEFT JOIN Publishes p
    ON r.Id = p.ResearcherId
GROUP BY r.Id, r.FirstName, r.LastName;


--Q13
/*
from
Where
Group By
Having
Select
Order By
Top/OFFSET-FETCH
*/

--Q14
/*The Where clause is executed before SELECT and GROUP BY
, so column aliases like ProjectCount do not exist yet, 
and aggregate functions like COUNT(*) cannot be used in WHERE
*/
SELECT ResearcherId, COUNT(*) AS ProjectCount
FROM WorksOn
GROUP BY ResearcherId
HAVING COUNT(*) > 2;

--Q15
SELECT 
    FirstName + ' ' + ISNULL(MiddleName + ' ', '') + LastName AS FullName,
    LOWER(Email) AS EmailLower,
    DATEDIFF(YEAR, DateOfBirth, GETDATE()) AS AgeInYears
FROM Researcher;

--Q16

SELECT 
    Title,
    DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE())) AS DurationInDays,
    MONTH(StartDate) AS StartMonth,
    YEAR(StartDate) AS StartYear
FROM ResearchProject;

--Q17

SELECT *
FROM Researcher
WHERE Email LIKE '%@university.edu';

--Q18

SELECT 
    Id,
    FirstName,
    ISNULL(MiddleName, 'N/A') AS MiddleName,
    LastName,
    Email,
    DateOfBirth,
    Building,
    ISNULL(RoomNumber, 'N/A') AS RoomNumber
FROM Researcher;

--Q19
SELECT 
    Title,
    Budget,
    CASE 
        WHEN Budget < 50000 THEN 'Small'
        WHEN Budget BETWEEN 50000 AND 150000 THEN 'Medium'
        WHEN Budget > 150000 THEN 'Large'
        ELSE 'N/A'
    END AS BudgetCategory
FROM ResearchProject;

--Q19

SELECT 
    Title,
    Budget,
    CASE 
        WHEN Budget < 50000 THEN 'Small'
        WHEN Budget BETWEEN 50000 AND 150000 THEN 'Medium'
        WHEN Budget > 150000 THEN 'Large'
        ELSE 'N/A'
    END AS BudgetCategory
FROM ResearchProject;

--Q20

SELECT 
    r.FirstName + ' ' + r.LastName AS FullName,
    SUM(p.Budget) AS TotalBudget
FROM Researcher r
JOIN ResearchProject p
    ON r.Id = p.LeaderId
GROUP BY r.Id, r.FirstName, r.LastName;

--Q21

SELECT 
    Building,
    COUNT(*) AS ResearcherCount
FROM Researcher
WHERE Building IS NOT NULL
GROUP BY Building
HAVING COUNT(*) > 3;

--Q22

SELECT 
    Type,
    AVG(CitationCount) AS AvgCitations,
    SUM(CitationCount) AS TotalCitations,
    COUNT(*) AS PublicationCount
FROM Publication
GROUP BY Type
HAVING AVG(CitationCount) > 50;

--Q23

SELECT 
    ResearcherId,
    COUNT(ProjectId) AS ProjectCount,
    SUM(HoursPerWeek) AS TotalHours
FROM WorksOn
GROUP BY ResearcherId
HAVING COUNT(ProjectId) > 2 AND SUM(HoursPerWeek) > 60;

--Q24

SELECT 
    p.Title,
    SUM(w.HoursPerWeek) AS TotalHours
FROM ResearchProject p
JOIN WorksOn w
    ON p.Id = w.ProjectId
WHERE p.Status = 'Active'
GROUP BY p.Id, p.Title
HAVING SUM(w.HoursPerWeek) > 50
ORDER BY TotalHours DESC;

--Q25
SELECT r.Id, r.FirstName, r.LastName, r.Building
FROM Researcher r
WHERE (
    SELECT COUNT(*)
    FROM Publishes p
    WHERE p.ResearcherId = r.Id
) > (
    SELECT AVG(PubCount)
    FROM (
        SELECT COUNT(p2.PublicationId) AS PubCount
        FROM Researcher r2
        LEFT JOIN Publishes p2 ON r2.Id = p2.ResearcherId
        WHERE r2.Building = r.Building
        GROUP BY r2.Id
    ) AS BuildingPubs
);

--Q26
SELECT r.Id, r.FirstName, r.LastName
FROM Researcher r
WHERE EXISTS (
    SELECT 1
    FROM Supervises s
    WHERE s.SupervisorId = r.Id
);

--Q27
SELECT 
    p.Id,
    p.Title,
    (
        SELECT COUNT(*)
        FROM WorksOn w
        WHERE w.ProjectId = p.Id
    ) AS ResearcherCount
FROM ResearchProject p;

--Q28
SELECT 
    p.Id,
    p.Title,
    (
        SELECT COUNT(*)
        FROM WorksOn w
        WHERE w.ProjectId = p.Id
    ) AS ResearcherCount
FROM ResearchProject p;

--Q29
SELECT DISTINCT r.Id, r.FirstName, r.LastName
FROM Researcher r
JOIN WorksOn w ON r.Id = w.ResearcherId
WHERE r.Id NOT IN (
    SELECT DISTINCT ResearcherId
    FROM Publishes
);

--Q30

SELECT DISTINCT r.Id, r.FirstName, r.LastName
FROM Researcher r
JOIN Supervises s 
    ON r.Id = s.SupervisedId
JOIN ResearchProject p 
    ON r.Id = p.LeaderId;

--Q31
CREATE FUNCTION dbo.fn_ProjectActiveDays (@ProjectId INT)
RETURNS INT
AS
BEGIN
    DECLARE @Days INT;

    SELECT @Days = DATEDIFF(DAY, StartDate, ISNULL(EndDate, GETDATE()))
    FROM ResearchProject
    WHERE Id = @ProjectId;

    RETURN @Days;
END;
GO

--Q32
CREATE FUNCTION dbo.fn_ResearcherProjects (@ResearcherId INT)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        p.Title,
        w.Role,
        w.HoursPerWeek
    FROM WorksOn w
    JOIN ResearchProject p ON w.ProjectId = p.Id
    WHERE w.ResearcherId = @ResearcherId
);
GO

--Q33
CREATE FUNCTION dbo.fn_ResearcherSummary (@ResearcherId INT)
RETURNS @Summary TABLE
(
    TotalProjects INT,
    TotalPublications INT,
    TotalHoursPerWeek INT,
    AvgCitationsPerPublication FLOAT
)
AS
BEGIN
    DECLARE @Projects INT = 0;
    DECLARE @Pubs INT = 0;
    DECLARE @Hours INT = 0;
    DECLARE @AvgCitations FLOAT = 0;

    SELECT 
        @Projects = COUNT(DISTINCT ProjectId),
        @Hours = ISNULL(SUM(HoursPerWeek), 0)
    FROM WorksOn
    WHERE ResearcherId = @ResearcherId;

    SELECT 
        @Pubs = COUNT(pub.Id),
        @AvgCitations = ISNULL(AVG(CAST(pub.CitationCount AS FLOAT)), 0)
    FROM Publishes pb
    JOIN Publication pub ON pb.PublicationId = pub.Id
    WHERE pb.ResearcherId = @ResearcherId;

    INSERT INTO @Summary
    VALUES (@Projects, @Pubs, @Hours, @AvgCitations);

    RETURN;
END;
GO
/*
When you need multiple steps, variables, IF/ELSE conditions, or loops before returning rows.
- When building the result requires combining separate calculations or temporary table-like logic inside the function.
*/

--Q34
CREATE NONCLUSTERED INDEX IX_ResearchProject_Status_StartDate
ON ResearchProject (Status, StartDate);

--Q35
/*
Difference between Clustered and Non-Clustered Index:
-Clustered Index: Sorts and stores the actual table rows in order based on the index key the table itself is the leaf level
 Non-Clustered Index: Creates a separate structure with index keys and pointers back to the actual table rows

How many clustered indexes can a table have?
- Only ONE clustered index per table, because the physical rows can only be sorted in one order

What happens to existing indexes when you create a clustered index?
- Non-clustered indexes on that table are automatically rebuilt so their row pointers point to the clustered index key instead of the old physical location/RID
*/

--Q36
CREATE NONCLUSTERED INDEX IX_Researcher_Email_Covering
ON Researcher (Email)
INCLUDE (FirstName, LastName);

/*
A covering index contains all columns needed by a query key columns + INCLUDE columns
It improves performance because SQL Server can get all data directly from the index without doing extra lookups on the main table
*/

--Q37
CREATE VIEW dbo.ActiveProjectSummary
AS
SELECT 
    p.Id AS ProjectId,
    p.Title AS ProjectTitle,
    r.FirstName + ' ' + r.LastName AS LeaderName,
    COUNT(w.ResearcherId) AS TeamMemberCount,
    ISNULL(SUM(w.HoursPerWeek), 0) AS TotalHoursPerWeek,
    p.Budget AS TotalBudget
FROM ResearchProject p
LEFT JOIN Researcher r ON p.LeaderId = r.Id
LEFT JOIN WorksOn w ON p.Id = w.ProjectId
WHERE p.Status = 'Active'
GROUP BY p.Id, p.Title, r.FirstName, r.LastName, p.Budget;
GO

--Q38
CREATE VIEW dbo.ResearcherPublicationStats
WITH SCHEMABINDING
AS
SELECT 
    r.Id AS ResearcherId,
    r.FirstName + ' ' + r.LastName AS FullName,
    COUNT_BIG(*) AS TotalPublications
FROM dbo.Researcher r
JOIN dbo.Publishes p ON r.Id = p.ResearcherId
GROUP BY r.Id, r.FirstName, r.LastName;
GO

CREATE UNIQUE CLUSTERED INDEX IX_ResearcherPublicationStats_Id
ON dbo.ResearcherPublicationStats (ResearcherId);



--Q39
/*
Must use WITH schemabinding and reference two-part names (dbo.TableName)
The first index created on the view must be unique clustered
*/


/*Stores the computed result physically on disk, making repeated reads very fast without recalculating joins/aggregations every time.

When to choose an indexed view over a regular view or a table:
- Over a regular view: when read performance is critical and the underlying aggregation/join is expensive to run repeatedly.
- Over a separate table: when you want SQL Server to maintain the data automatically on inserts/updates/deletes instead of writing manual sync code.
*/

--Q40
CREATE PROCEDURE dbo.AddResearcherToProject
    @ResearcherId VARCHAR(10),
    @ProjectId VARCHAR(10),
    @JoinDate DATE,
    @Role VARCHAR(100),
    @HoursPerWeek INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM Researcher WHERE Id = @ResearcherId)
        RETURN -1;

    IF NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId)
        RETURN -1;

    IF EXISTS (SELECT 1 FROM WorksOn WHERE ResearcherId = @ResearcherId AND ProjectId = @ProjectId)
        RETURN -1;

    INSERT INTO WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
    VALUES (@ResearcherId, @ProjectId, @JoinDate, @Role, @HoursPerWeek);

    RETURN 0;
END;
GO

--Q41
CREATE PROCEDURE dbo.UpdateProjectStatus
    @ProjectId VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM ResearchProject WHERE Id = @ProjectId AND Status = 'Pending')
        BEGIN
            THROW 50001, 'Project does not exist or its status is not Pending.', 1;
        END

        IF NOT EXISTS (SELECT 1 FROM WorksOn WHERE ProjectId = @ProjectId)
        BEGIN
            THROW 50002, 'Project must have at least one assigned researcher.', 1;
        END

        IF NOT EXISTS (SELECT 1 FROM Funds WHERE ProjectId = @ProjectId)
        BEGIN
            THROW 50003, 'Project must have at least one funding source.', 1;
        END

        UPDATE ResearchProject
        SET Status = 'Active'
        WHERE Id = @ProjectId;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

--Q42
CREATE PROCEDURE dbo.GetResearcherStats
    @ResearcherId INT,
    @TotalProjects INT OUTPUT,
    @TotalPublications INT OUTPUT,
    @TotalWeeklyHours INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        @TotalProjects = COUNT(DISTINCT ProjectId),
        @TotalWeeklyHours = ISNULL(SUM(HoursPerWeek), 0)
    FROM WorksOn
    WHERE ResearcherId = @ResearcherId;

    SELECT @TotalPublications = COUNT(*)
    FROM Publishes
    WHERE ResearcherId = @ResearcherId;
END;
GO

--Q43
CREATE TRIGGER dbo.trg_LimitResearcherProjects
ON WorksOn
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT w.ResearcherId
        FROM WorksOn w
        WHERE w.ResearcherId IN (SELECT DISTINCT ResearcherId FROM inserted)
        GROUP BY w.ResearcherId
        HAVING COUNT(DISTINCT w.ProjectId) > 5
    )
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR ('A researcher cannot be assigned to more than 5 projects.', 16, 1);
    END
END;
GO

--Q44
CREATE TRIGGER dbo.trg_CompleteProjectOnPastEndDate
ON ResearchProject
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET p.Status = 'Completed'
    FROM ResearchProject p
    JOIN inserted i ON p.Id = i.Id
    WHERE i.EndDate IS NOT NULL
      AND i.EndDate < CAST(GETDATE() AS DATE);
END;
GO
/*
AFTER trigger is great here because the row is already inserted/updated,
and we can cleanly update Status to 'Completed' for rows whose EndDate is in the past.
*/


--Q45
CREATE TABLE dbo.GrantsAudit (
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    GrantId INT,
    OldAmount DECIMAL(18,2),
    NewAmount DECIMAL(18,2),
    ModifiedBy NVARCHAR(128),
    ModifiedDate DATETIME
);
GO

CREATE TRIGGER dbo.trg_AuditGrantsUpdate
ON Grants
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(Amount)
    BEGIN
        INSERT INTO dbo.GrantsAudit (GrantId, OldAmount, NewAmount, ModifiedBy, ModifiedDate)
        SELECT 
            i.Id,
            d.Amount,
            i.Amount,
            SYSTEM_USER,
            GETDATE()
        FROM inserted i
        JOIN deleted d ON i.Id = d.Id
        WHERE ISNULL(d.Amount, -1) <> ISNULL(i.Amount, -1);
    END
END;
GO

--Q46
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @LeaderId INT = 1;
    DECLARE @GrantId INT = 1;
    DECLARE @NewProjectId INT;

 
    INSERT INTO ResearchProject (Title, Status, Budget, StartDate, LeaderId)
    VALUES ('Smart Campus Analytics', 'Pending', 120000, GETDATE(), @LeaderId);

    SET @NewProjectId = SCOPE_IDENTITY();

    
    INSERT INTO WorksOn (ResearcherId, ProjectId, JoinDate, Role, HoursPerWeek)
    VALUES (@LeaderId, @NewProjectId, GETDATE(), 'Lead Researcher', 15);

    
    INSERT INTO Funds (ProjectId, GrantId)
    VALUES (@NewProjectId, @GrantId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;


--Q48
-- Query A
SELECT r.*
FROM Researcher r
WHERE r.Id IN (SELECT ResearcherId FROM WorksOn WHERE ProjectId = 'P001');

-- Query B
SELECT r.*
FROM Researcher r
WHERE EXISTS (SELECT 1 FROM WorksOn w WHERE w.ResearcherId = r.Id AND w.ProjectId = 'P001');

--Q49
CREATE NONCLUSTERED INDEX IX_ResearchProject_Status_StartDate
ON ResearchProject (Status, StartDate DESC)
INCLUDE (Title);

--Q50
--Q50: Top 10 Most Cited Publications - Comparing the 4 Options

-- Option A: Write the query every time
-- Pros: Very easy and fast to write at first; no extra object needed in the database.
-- Cons: Repeats the same code everywhere, hard to update later, and not clean to reuse.

-- Option B: Create a View
-- Pros: Keeps the query in one place, easy to reuse, and always shows up-to-date data.
-- Cons: Runs the joins and sorting again every time you select from it.

-- Option C: Create a Stored Procedure
-- Pros: Groups the logic in one place, reuses the execution plan, and is easy to maintain or add parameters to later.
-- Cons: You call it with EXEC instead of querying it directly like a table or view.

-- Option D: Create an Indexed View
-- Pros: Can be very fast for reads because data is stored on disk.
-- Cons: Not a good fit here because SQL Server does not allow TOP or ORDER BY inside an indexed view, and it slows down INSERT/UPDATE operations.

-- Best Choice & Why:
-- Option C (Stored Procedure) or Option B (View) is better than an Indexed View here.
-- Why: It keeps the code clean and reusable, shows fresh citation data, avoids indexed view limits with TOP/ORDER BY, and works well when paired with proper indexes on the citation column and join keys.