-- Run only in your Session 10 V4 database. All test changes roll back.
IF DB_NAME() NOT IN (N'DBM_CodeFirst_MediaInventory', N'DBM_CodeFirst_MediaInventory_S10_Practice', N'DBM_CodeFirst_MediaInventory_S10_Instructor')
    THROW 51000, 'Select your Session 10 practice database.', 1;
IF OBJECT_ID('dbo.Categories','U') IS NULL OR COL_LENGTH('dbo.Items','CategoryId') IS NULL
    THROW 51001, 'Apply AddCategoryRelationship first.', 1;
IF @@TRANCOUNT <> 0 THROW 51002, 'Use a fresh SSMS query session.', 1;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;
BEGIN TRY
    DECLARE @Token nvarchar(32) = CONCAT(N'S10-FK-', LEFT(REPLACE(CONVERT(nvarchar(36), NEWID()), N'-', N''), 12));
    INSERT dbo.Categories(Name) VALUES (@Token);
    DECLARE @CategoryId int = CONVERT(int,SCOPE_IDENTITY());
    INSERT dbo.Items(Name,Quantity,CatalogCode,CategoryId) VALUES (@Token,1,@Token,@CategoryId);
    DECLARE @ItemId int = CONVERT(int,SCOPE_IDENTITY());
    SELECT i.Id,i.Name,c.Name AS CategoryName FROM dbo.Items i JOIN dbo.Categories c ON c.Id=i.CategoryId WHERE i.Id=@ItemId;
    UPDATE dbo.Items SET CategoryId=NULL WHERE Id=@ItemId;
    SELECT CategoryId AS OptionalForeignKey FROM dbo.Items WHERE Id=@ItemId;
    DECLARE @MissingId int = 0;
    WHILE EXISTS (SELECT 1 FROM dbo.Categories WHERE Id=@MissingId) SET @MissingId=@MissingId-1;
    BEGIN TRY
        UPDATE dbo.Items SET CategoryId=@MissingId WHERE Id=@ItemId;
        SELECT N'UNEXPECTED: invalid foreign key accepted' AS Result;
    END TRY
    BEGIN CATCH
        IF ERROR_NUMBER() <> 547 THROW;
        SELECT N'Expected FK failure (547)' AS Test, ERROR_NUMBER() AS Actual, ERROR_MESSAGE() AS Reason;
    END CATCH;
    ROLLBACK TRANSACTION;
    SELECT N'Temporary category and item rolled back' AS Result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
