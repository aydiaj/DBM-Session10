# Session 10 evidence

Submit your complete Visual Studio solution ZIP (include .sln, projects and all migration files; exclude bin, obj, .vs and private appsettings.Local.json).

1. Version 1: SSMS preflight showing migration history, count, IDs, all eight columns and original sale status.
2. Version 2: generated Up/Down and SQL script excerpt; SSMS metadata showing CatalogCode nullable, Description length 750, decimal(12,2), default definitions, unique name index and three CHECK constraints.
3. Version 2: before/after count and original IDs, sale status and values; console valid/invalid INSERT and UPDATE results (show rejection reason), SQL default result and test rollback.
4. Version 3: planned-code preflight, backfill in Up before AlterColumn; final metadata showing CatalogCode NOT NULL and unique; final history and preserved records.
5. Version 4: Categories with two columns, Items.CategoryId nullable and indexed, foreign key to Categories.Id, all original items preserved; show valid, NULL and invalid FK results; show Console option 4 and SSMS actual saved categories and two newly inserted related Items with their real CategoryId values.
6. Answer: Why did [Range] not create a CHECK? Why is a C# initializer different from DEFAULT? Why backfill before changing nullability? Which migrations does an untargeted database update apply? Why is CategoryId nullable? What is the difference between SaveChangesAsync and database update?

Independent extension (if time allows): plan a new condition that forbids blank CatalogCode, preflight existing rows, generate a migration and review the script. Do not apply it to an unrelated database; explain the effect of Down.
