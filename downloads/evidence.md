# Session 10 evidence

Submit your complete Visual Studio solution ZIP (include .sln, projects and all migration files; exclude bin, obj, .vs and private appsettings.Local.json).

1. Version 1: SSMS preflight showing migration history, count, IDs and at least one inactive item when using the baseline seed.
2. Version 2: generated Up/Down and SQL script excerpt; SSMS metadata showing CatalogCode nullable, Notes length 750, decimal(12,2), default definitions, unique name index and three CHECK constraints.
3. Version 2: before/after count and original IDs, status and values; console valid/invalid INSERT and UPDATE results (show rejection reason), SQL default result and test rollback.
4. Version 3: planned-code preflight, backfill in Up before AlterColumn; final metadata showing CatalogCode NOT NULL and unique; final history and preserved records.
5. Answer: Why did [Range] not create a CHECK? Why is a C# initializer different from DEFAULT? Why backfill before changing nullability? What is the difference between SaveChangesAsync and database update?

Independent extension (if time allows): plan a new condition that forbids blank CatalogCode, preflight existing rows, generate a migration and review the script. Do not apply it to an unrelated database; explain the effect of Down.
