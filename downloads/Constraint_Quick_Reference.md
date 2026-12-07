# DBM · Session 10 · SQL Server ↔ EF Core configuration

The SQL is a prediction/reference. EF migrations, not manual DDL, manage the lab schema.

| SQL concept | Data annotations / convention | Fluent API in OnModelCreating |
|---|---|---|
| Table/column mapping | Table, Column | ToTable, HasColumnName |
| Primary key | Id/<Entity>Id convention; Key | HasKey(i => i.Id) |
| Composite PK | PrimaryKey attribute (EF Core) | HasKey(i => new { i.A, i.B }) |
| IDENTITY(1,1) | Integer PK convention; DatabaseGenerated(Identity) | Property(i => i.Id).UseIdentityColumn(1,1) |
| Manually assigned key | DatabaseGenerated(None) | ValueGeneratedNever() |
| NOT NULL | Non-nullable C# types, Required | IsRequired() |
| NULL | string?, int?, decimal? | IsRequired(false) for nullable-capable property |
| NVARCHAR(n) | StringLength, MaxLength | HasMaxLength(n) |
| VARCHAR(n) | Column(TypeName = "varchar(n)") | IsUnicode(false).HasMaxLength(n) |
| Exact SQL type | Column(TypeName = "decimal(12,2)") | HasColumnType("decimal(12,2)") |
| Decimal precision | Precision(12,2) (EF Core) | HasPrecision(12,2) |
| Unique index | Index(nameof(Item.Name), IsUnique = true) (EF Core class attribute) | HasIndex(i => i.Name).IsUnique() |
| Alternate key / UNIQUE constraint | No equivalent key annotation | HasAlternateKey(i => i.Code) |
| DEFAULT | C# initializer is NOT a DB default | HasDefaultValue(true) |
| SQL-generated default | — | HasDefaultValueSql("SYSUTCDATETIME()") |
| CHECK | Range only validates when an application explicitly invokes validation | ToTable(t => t.HasCheckConstraint("CK_Items_Quantity", "[Quantity] >= 0")) |
| Computed column | — | HasComputedColumnSql("[Quantity] * [CurrentValue]", stored: true) |
| FOREIGN KEY | ForeignKey attribute; conventions | HasOne(i => i.Category).WithMany(c => c.Items).HasForeignKey(i => i.CategoryId) |

Primary key and value generation are distinct. An alternate key is an EF identity target for foreign keys, so prefer a unique index for mutable values that merely need uniqueness. A unique SQL constraint differs from a unique index. CHECK accepts UNKNOWN for NULL, so pair it with NOT NULL if a value is required. A C# Range attribute is not a SQL CHECK constraint or automatic EF SaveChanges validation. Default applies when the database receives no explicit value, not to old values or all UPDATEs. EF-specific attributes require an EF Core reference in the entity project; we keep the models library plain and use Fluent API for them.

## Schema evolution

| SQL DDL | Migration operation |
|---|---|
| CREATE TABLE | CreateTable |
| ALTER TABLE ADD | AddColumn |
| ALTER COLUMN | AlterColumn |
| ADD CHECK / UNIQUE / FOREIGN KEY | AddCheckConstraint / AddUniqueConstraint / AddForeignKey |
| CREATE UNIQUE INDEX | CreateIndex(unique: true) |
| DROP CONSTRAINT | DropCheckConstraint / DropUniqueConstraint / DropForeignKey |
| DROP COLUMN | DropColumn |
| sp_rename (SQL Server) | RenameColumn (check scaffold) |

Move carefully: select existing records, plan the change, update the model, generate/review migration and SQL, apply, verify. Use targeted UPDATE for data correction or a backfill BEFORE tightening NULL to NOT NULL. Never rebuild a populated table just to satisfy new constraints. A rollback reverses schema operations, not automatically lost data.

## Commands (inside EF10_InventoryManager)

```text
dotnet ef migrations list --project ../EF10_InventoryDBLibrary --startup-project .
dotnet ef migrations add ConfigureItemSchema --project ../EF10_InventoryDBLibrary --startup-project .
dotnet ef migrations script InitialCreate ConfigureItemSchema --project ../EF10_InventoryDBLibrary --startup-project .
dotnet ef database update --project ../EF10_InventoryDBLibrary --startup-project .
dotnet ef migrations remove --project ../EF10_InventoryDBLibrary --startup-project .
```

Without a target, database update applies all pending migrations in migration-ID order; with a target it stops at that migration (or reverts later migrations if already applied). Use migrations list and __EFMigrationsHistory to check the current state. Use your actual previous migration name if not InitialCreate. Remove only the last unapplied migration; on a disposable database, update to the prior migration first if it was applied. Never remove applied shared migrations.

References: Brian Gorman, Practical Entity Framework Core 10, Chapter 3 Activity 3-2; Chapter 5 pp. 153–163, Activity 5-1 pp. 175–178; repository Listings ch05/Listing0516 and Listing0517. Microsoft Learn: https://learn.microsoft.com/ef/core/modeling/ and https://learn.microsoft.com/ef/core/managing-schemas/migrations/.

## Worked row examples (predict before applying)

| Rule | Existing or input values | Outcome |
|---|---|---|
| PK | Existing Id=1, another Id=1 | Rejected |
| IDENTITY | Omit Id for a valid new row | Generated Id |
| Composite PK | Existing (1,10); new (1,20); new (1,10) | Accepted then rejected |
| NOT NULL / NULL | Name=NULL; Description=NULL | Rejected; accepted |
| Length | Code MEDIA-1; 33 characters | Accepted; rejected |
| Precision | 100000000.00 | Overflow for (10,2), fits (12,2) |
| UNIQUE | Existing Top Gun; new Top Gun | Rejected even with a different Id |
| Alternate key | Existing MEDIA-1; another MEDIA-1 | Rejected |
| DEFAULT | Omit IsOnSale; explicitly send 1 | 0; 1 |
| CHECK | Quantity=0; Quantity=-1 | Accepted; rejected |
| Nullable CHECK | PurchasePrice=NULL; PurchasePrice=-1 | Accepted; rejected |
| FK | Categories contains 1 and 2; CategoryId=1, NULL, 99 | Accepted, accepted, rejected |
| Computed column | Quantity=3, CurrentValue=10.00 | StockValue=30.00 (reference only) |

Composite key, alternate key, edition and computed-column examples are reference illustrations; do not add them to the actual schema in this lab. The actual Items table starts with eight columns, then nine in V2/V3 and ten in V4.

In Step 07 apply the optional one-to-many relationship. Create the unique Category.Name index. Save parent records first to obtain generated IDs, then save new Items with those IDs. Never assume fixed identity values.
