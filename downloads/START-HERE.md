# Session 10 — Model configuration, constraints and schema evolution

**Preferred:** keep your OWN completed Session 09 solution and database (DBM_CodeFirst_MediaCatalog). Do not copy this fallback's initial migration over your own. Your migration identifiers and database history must match. Follow the Session 10 website, use the downloads and edit your own Item and InventoryDbContext.

**Fallback only:** if you could not finish Session 09, this starter includes its completed 15-property model and a reference InitialCreate. It targets an isolated **DBM_CodeFirst_MediaCatalog_S10_Practice**, never the original database. Open EF10InventoryManager.sln; set YOUR_SERVER in EF10_InventoryManager/appsettings.json. Check that the database is a new practice database or already belongs to this exact fallback. Do not reset an unrelated database.

From the solution root:

```
dotnet tool restore
dotnet build
cd EF10_InventoryManager
dotnet ef database update --project ../EF10_InventoryDBLibrary --startup-project .
dotnet run
```

The original Session 09 app seeds five named items, including one inactive item. Record their IDs, quantity, status and count in SSMS with 01-preflight.sql.

## Next steps

1. Version 1 → 2: complete TODO 01 in Item.cs (CatalogCode nullable length 32, Notes 750, remove price column-type annotations, Range on Quantity).
2. Complete TODO 02 in InventoryDbContext.cs; configure precision, defaults, unique Name index and three CHECK constraints.
3. Build then generate ConfigureItemSchema, inspect Up/Down and the SQL script, apply, verify count and values have not changed.
4. Copy Application.Session10.cs.txt to EF10_InventoryManager/Application.cs only after Version 2 exists. Run the console menu and 03-test-constraints.sql. All write probes roll back.
5. Version 2 → 3: after the collision check, make CatalogCode required, add a unique index, generate RequireCatalogCode. Insert a targeted backfill at the start of Up before the column becomes NOT NULL. Review the migration and remove any scaffolded empty-string default for CatalogCode.
6. Apply the new migration, verify every original ID and field, and confirm every item has a unique code. Optional extension: explore rename/drop only on a separate disposable copy.

Never use EnsureCreated alongside migrations, delete migration history, or run database update against a different solution's history. Use the matching model and migrations; do not copy the private instructor solution into a student database.
