-- Run ONLY after ConfigureItemSchema, in the selected lab database.
-- The INSERTs and UPDATEs are inside one transaction that is always rolled back.
-- Identity numbers may have gaps after rollback; stored rows are not changed.
IF DB_NAME() NOT IN (N'DBM_CodeFirst_MediaCatalog',
    N'DBM_CodeFirst_MediaCatalog_S10_Practice', N'DBM_CodeFirst_MediaCatalog_S10_Instructor')
    THROW 51000, 'Select the Session 09/10 media catalog database.', 1;
IF COL_LENGTH('dbo.Items','CatalogCode') IS NULL
    THROW 51001, 'Apply ConfigureItemSchema first.', 1;
IF @@TRANCOUNT <> 0
    THROW 51002, 'Use a fresh SSMS query session with no open transaction.', 1;

SET XACT_ABORT OFF;
BEGIN TRANSACTION;
BEGIN TRY
    DECLARE @Token nvarchar(32) = CONCAT(N'S10-', LEFT(REPLACE(CONVERT(nvarchar(36), NEWID()), N'-', N''), 12));
    -- Defaults apply to omitted columns: no IsActive, IsOnSale or CreatedDate.
    INSERT dbo.Items (Name, Quantity, CatalogCode, CreatedByUserId)
    VALUES (@Token, 1, @Token, N'session10-probe');
    DECLARE @Id int = CONVERT(int, SCOPE_IDENTITY());
    SELECT Id, Name, Quantity, IsActive, IsOnSale, CreatedDate
    FROM dbo.Items WHERE Id = @Id;

    UPDATE dbo.Items SET Quantity = 5 WHERE Id = @Id;
    SELECT Quantity AS ValidUpdate FROM dbo.Items WHERE Id = @Id;
    UPDATE dbo.Items SET IsActive = 0, PurchasePrice = 100000000.00 WHERE Id = @Id;
    UPDATE dbo.Items SET Quantity = 6 WHERE Id = @Id;
    SELECT IsActive, PurchasePrice FROM dbo.Items WHERE Id = @Id; -- 0; decimal(12,2)
    UPDATE dbo.Items SET IsActive = DEFAULT WHERE Id = @Id;
    SELECT IsActive AS ExplicitDefault FROM dbo.Items WHERE Id = @Id; -- 1

    BEGIN TRY
        UPDATE dbo.Items SET Quantity = -5 WHERE Id = @Id;
        SELECT N'UNEXPECTED: negative update accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected CHECK failure (547)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    BEGIN TRY
        INSERT dbo.Items (Name, Quantity, CatalogCode, CreatedByUserId)
        VALUES (CONCAT(@Token, N'-negative'), -1, CONCAT(@Token, N'-n'), N'session10-probe');
        SELECT N'UNEXPECTED: negative insert accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected CHECK failure (547)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    BEGIN TRY
        INSERT dbo.Items (Name, Quantity, CatalogCode, CreatedByUserId)
        VALUES (@Token, 1, CONCAT(@Token, N'-d'), N'session10-probe');
        SELECT N'UNEXPECTED: duplicate name accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected UNIQUE failure (2601/2627)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    BEGIN TRY
        INSERT dbo.Items (Name, Quantity, CatalogCode, CreatedByUserId)
        VALUES (NULL, 1, CONCAT(@Token, N'-null'), N'session10-probe');
        SELECT N'UNEXPECTED: NULL name accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected NOT NULL failure (515)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    BEGIN TRY
        UPDATE dbo.Items SET Name = REPLICATE(N'X', 101) WHERE Id = @Id;
        SELECT N'UNEXPECTED: overlong name accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected length failure (2628/8152)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    BEGIN TRY
        UPDATE dbo.Items SET PurchasePrice = -0.01 WHERE Id = @Id;
        SELECT N'UNEXPECTED: negative price accepted' AS Result;
    END TRY
    BEGIN CATCH
        SELECT N'Expected CHECK failure (547)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;

    ROLLBACK TRANSACTION;
    SELECT N'Test rows rolled back' AS Result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
