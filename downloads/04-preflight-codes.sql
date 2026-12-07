-- READ ONLY. Run after ConfigureItemSchema, before RequireCatalogCode.
IF DB_NAME() NOT IN (N'DBM_CodeFirst_MediaInventory',
    N'DBM_CodeFirst_MediaInventory_S10_Practice', N'DBM_CodeFirst_MediaInventory_S10_Instructor')
    THROW 51000, 'Select the Session 09/10 media catalog database.', 1;
SELECT Id, Name, CatalogCode,
    COALESCE(CatalogCode, CONCAT(N'MEDIA-', CONVERT(nvarchar(11), Id))) AS PlannedCode
FROM dbo.Items ORDER BY Id;
-- Must be empty: check collisions under this database's collation.
SELECT COALESCE(CatalogCode, CONCAT(N'MEDIA-', CONVERT(nvarchar(11), Id))) AS PlannedCode,
    COUNT(*) AS Copies
FROM dbo.Items
GROUP BY COALESCE(CatalogCode, CONCAT(N'MEDIA-', CONVERT(nvarchar(11), Id)))
HAVING COUNT(*) > 1;
