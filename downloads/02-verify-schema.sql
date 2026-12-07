-- READ ONLY. Run before and after each migration in the selected lab database.
IF DB_NAME() NOT IN (N'DBM_CodeFirst_MediaInventory',
    N'DBM_CodeFirst_MediaInventory_S10_Practice', N'DBM_CodeFirst_MediaInventory_S10_Instructor')
    THROW 51000, 'Select the Session 09/10 media catalog database.', 1;
SELECT DB_NAME() AS CurrentDatabase;
SELECT c.name AS ColumnName, t.name AS SqlType,
       CASE WHEN t.name IN ('nvarchar','nchar') AND c.max_length > 0
            THEN c.max_length / 2 ELSE c.max_length END AS MaxLength,
       c.precision, c.scale, c.is_nullable, c.is_identity,
       dc.definition AS DefaultDefinition
FROM sys.columns c JOIN sys.types t ON c.user_type_id = t.user_type_id
LEFT JOIN sys.default_constraints dc ON dc.parent_object_id = c.object_id
    AND dc.parent_column_id = c.column_id
WHERE c.object_id = OBJECT_ID('dbo.Items')
ORDER BY c.column_id;
SELECT i.name AS IndexName, i.is_unique, i.is_primary_key, i.is_unique_constraint,
       c.name AS KeyColumn, ic.key_ordinal
FROM sys.indexes i
JOIN sys.index_columns ic ON i.object_id = ic.object_id AND i.index_id = ic.index_id
JOIN sys.columns c ON ic.object_id = c.object_id AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.Items') AND ic.key_ordinal > 0
ORDER BY i.name, ic.key_ordinal;
SELECT name, definition, is_disabled, is_not_trusted
FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.Items');
SELECT MigrationId, ProductVersion FROM dbo.__EFMigrationsHistory ORDER BY MigrationId;
SELECT COUNT(*) AS ItemCount FROM dbo.Items;
SELECT * FROM dbo.Items ORDER BY Id;

-- After V4: additional table and FK metadata. Empty before V4.
SELECT c.name AS CategoryColumn, t.name AS SqlType, c.is_nullable, c.is_identity
FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
WHERE c.object_id=OBJECT_ID('dbo.Categories') ORDER BY c.column_id;
SELECT fk.name, COL_NAME(fc.parent_object_id,fc.parent_column_id) AS ForeignKeyColumn,
       OBJECT_NAME(fc.referenced_object_id) AS ParentTable,
       COL_NAME(fc.referenced_object_id,fc.referenced_column_id) AS ParentColumn,
       fk.delete_referential_action_desc
FROM sys.foreign_keys fk JOIN sys.foreign_key_columns fc ON fk.object_id=fc.constraint_object_id
WHERE fk.parent_object_id=OBJECT_ID('dbo.Items');
