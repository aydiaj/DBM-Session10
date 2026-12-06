-- READ ONLY. In SSMS select your actual Session 09 or S10 practice database.
IF DB_NAME() NOT IN (N'DBM_CodeFirst_MediaCatalog',
    N'DBM_CodeFirst_MediaCatalog_S10_Practice', N'DBM_CodeFirst_MediaCatalog_S10_Instructor')
    THROW 51000, 'Select the Session 09/10 media catalog database.', 1;

SELECT DB_NAME() AS CurrentDatabase;
SELECT MigrationId, ProductVersion
FROM dbo.__EFMigrationsHistory ORDER BY MigrationId;
SELECT COUNT(*) AS OriginalCount FROM dbo.Items;
SELECT Id, Name, Quantity, IsActive, PurchasePrice, CurrentValue, Notes
FROM dbo.Items ORDER BY Id;

-- Each of the two result sets below should be EMPTY before ConfigureItemSchema.
SELECT Name, COUNT(*) AS Copies
FROM dbo.Items GROUP BY Name HAVING COUNT(*) > 1;

SELECT Id, Name, Quantity, PurchasePrice, CurrentValue
FROM dbo.Items
WHERE Quantity < 0 OR PurchasePrice < 0 OR CurrentValue < 0;

-- If there are violations, stop. Decide the correct business value before
-- performing any targeted UPDATE. Never truncate or delete the old rows.
