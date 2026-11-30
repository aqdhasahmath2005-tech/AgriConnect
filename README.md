# AgriConnect — ASP.NET Core MVC + SQL Server Express

A local-development SOC prototype rebuilt from the assignment workflow. Six projects: one MVC web client, four separate HTTP APIs, and a shared contracts library. The MVC client does not connect to SQL directly. Each API owns its own EF Core Code First database. This revision refactors the previous AgriConnect source to match the supplied KMC Events project layout, while retaining the four role APIs required by the AgriConnect assignment.

## Requirements
- Windows, Visual Studio 2022 (17.8 or newer), ASP.NET and web development workload, .NET 8 SDK.
- Running SQL Server Express instance `.\SQLEXPRESS` (Windows authentication) and SQL Server Management Studio (optional for browsing data).
- Current Windows user needs permission to create databases and read/write their tables.
- NuGet access on first build. Ports 5100–5104 must be available.

## Start (easy method)
1. Extract the complete ZIP into a normal writable folder (not inside the ZIP viewer).
2. Double-click `Start-AgriConnect.cmd`. It builds all projects, starts all five web apps, checks health and opens the MVC site.
3. Leave the console and service windows open. Press Enter in the launcher when finished.
4. Open http://localhost:5100 if the browser does not open automatically. The public landing page is displayed first; select Sign in or Create account.

## Start in Visual Studio 2022
1. Open `AgriConnect.sln`. Restore NuGet packages (right-click solution), then Build > Build Solution.
2. Right-click the solution > Properties > Startup Project / Configure Startup Projects.
3. Choose Multiple startup projects and set all four `.Api` projects and `AgriConnect.Mvc` to Start. Set `AgriConnect.Shared` to None. Select each Project launch profile, not IIS Express.
4. Press F5 or Ctrl+F5. API startup may take a few seconds for database creation. Open http://localhost:5100 after APIs start.
5. In SSMS, right-click Databases > Refresh. The four databases and their tables should appear. Initial Code First migrations are included and applied automatically by DbSeeder. You can also use Update-Database before running the apps.

## Database configuration
Each API has `appsettings.json` with `ConnectionStrings:DefaultConnection`, e.g.
```json
{"ConnectionStrings":{"DefaultConnection":"Server=.\\SQLEXPRESS;Database=AgriConnect_FarmerDb_Migrations;Trusted_Connection=True;TrustServerCertificate=True;MultipleActiveResultSets=True"}}
```
The double backslash in JSON represents a single backslash in the actual SQL instance name. On another PC use `.\\SQLEXPRESS` (JSON) or replace the computer name in all four configurations.

| Project | URL | Database | Main tables |
|---|---|---|---|
| MVC | http://localhost:5100 | None | HTTP client only |
| Farmer.Api | http://localhost:5101 | AgriConnect_FarmerDb_Migrations | Requests, Crops |
| Supplier.Api | http://localhost:5102 | AgriConnect_SupplierDb_Migrations | Inventory, Quotes, Reservations |
| Officer.Api | http://localhost:5103 | AgriConnect_OfficerDb_Migrations | Decisions, Recommendations |
| Admin.Api | http://localhost:5104 | AgriConnect_AdminDb_Migrations | Accounts |

`DbSeeder.SeedAsync()` calls `Database.MigrateAsync()`. New database names ending in `_Migrations` intentionally avoid collisions with older EnsureCreated databases. The old databases and their data are not changed or imported. Do not delete old databases containing work. `TrustServerCertificate=True` is for this local demo.

## Demo accounts
All four seeded accounts use password `Demo@1234`.
- farmer@agriconnect.local
- supplier@agriconnect.local
- officer@agriconnect.local
- admin@agriconnect.local

New Farmer/Supplier registration is supported. Missing demo accounts are seeded individually. The admin can activate/deactivate other accounts. These credentials and the internal key are for a local demonstration only; never deploy publicly.

## Full workflow demonstration
1. Farmer signs in, submits Fertilizer, 10 units, a delivery location and a future date. Optionally publish a crop.
2. Sign out. Supplier signs in, adds inventory with item name Fertilizer, stock 50 and price 250. On pending request submit quotation with stock 50, price 250 and a future delivery date.
3. Officer signs in, reviews request and quotation, enters compliance notes and approves. Officer can also reject a different request and publish advice.
4. Farmer signs in, selects the approved quotation and confirms. Supplier service reserves 10 units; order total is LKR 2,500. Stock is now 40.
5. Supplier signs in, marks the order Dispatched and then Delivered. Farmer can see updated delivery status.
6. Admin signs in, reviews platform totals, service errors, compliance decisions and user accounts. Try deactivating a test account and signing in as that account.

## Code architecture
MVC: Controllers/AccountController.cs handles login and registration; HomeController serves an anonymous landing page at `/` and loads the authenticated dashboard at `/Home/Dashboard` and Farmer, Supplier, Officer and Admin controllers handle authenticated role-specific form posts through ServiceClient. Models/Dashboard.cs aggregates service responses; Views/Account and Views/Home contain formatted Razor views. All mutating forms require antiforgery tokens. The MVC cookie is checked against the Admin API on authenticated requests.
Each API uses attribute-routed Controllers, Data/AppDbContext.cs, Data/AppDbContextFactory.cs, Data/DbSeeder.cs, and Migrations/ with InitialCreate, designer and model snapshot. Program.cs registers controllers, Swagger, EF Core and the service client. Shared Models, DTOs and Services live in AgriConnect.Shared to avoid duplication. MVC Services/ApiClientRegistration.cs registers the HTTP client. API calls carry a local internal key and actor/role headers; the MVC server, not the browser, supplies these headers. Role checks and ownership checks run inside API endpoints. Passwords use ASP.NET Core PasswordHasher. APIs bind to localhost through launch profiles.

## Limitations and verification
Source refactored and statically inspected in an environment without .NET SDK or SQL Server. No compilation, runtime UI, database creation or end-to-end test has been verified. Run the included smoke test after starting the solution. This is a local coursework prototype, not production-ready: replace shared key/header trust with standard service authentication, use HTTPS, add secrets management and additional migration verification, logging and resilient distributed workflow/outbox. Regional requests appear in a matching-district supplier inbox; external email/SMS and push notifications are not included. Public buyers can browse and search crops and use the farmer-provided contact; no buyer account or internal messaging system. A reservation and farmer confirmation span two databases: retry the same quote if the final update fails; no automatic compensation. Officer audit persistence also spans databases; retry the same review if the audit write fails. Dashboard analytics include district counts, delivery and review counts and confirmed-order CSV export; no historical event analytics. No actual student report or assessment grade is claimed.

## Troubleshooting
- SQL error 26/40: check SQL Server (SQLEXPRESS) service is Running and SSMS connects using Windows Authentication. Verify the instance name in all API appsettings files.
- Login failed / service unavailable: start all four APIs and check their console output; test `/health` on ports 5101–5104.
- CREATE DATABASE permission denied: use an authorized Windows login or have a SQL administrator create the databases and grant appropriate schema/data permissions.
- SDK not found: install .NET 8 SDK and Visual Studio ASP.NET workload.
- Ports occupied: stop previous app instances or change the launch profiles and all Services URL configurations together.

## Package Manager Console (manual database update)
Tools > NuGet Package Manager > Package Manager Console. Initial migration files are already included; do not run Add-Migration InitialCreate again.

```powershell
Update-Database -Project AgriConnect.Farmer.Api -StartupProject AgriConnect.Farmer.Api -Context AppDbContext
Update-Database -Project AgriConnect.Supplier.Api -StartupProject AgriConnect.Supplier.Api -Context AppDbContext
Update-Database -Project AgriConnect.Officer.Api -StartupProject AgriConnect.Officer.Api -Context AppDbContext
Update-Database -Project AgriConnect.Admin.Api -StartupProject AgriConnect.Admin.Api -Context AppDbContext
```

For a future model change, use Add-Migration DescriptiveName with the same project/startup/context options, then Update-Database. No migration for MVC.

Swagger: http://localhost:5101/swagger (Farmer), 5102 (Supplier), 5103 (Officer), 5104 (Admin). In Authorize enter the local internal key from appsettings and the demo actor email and role; this is NOT production authentication. Visual Studio multi-startup profile is included for 17.11+; on earlier versions use the manual setup above.

Initial migrations and snapshots were hand-authored from the existing model; validate them with EF tooling and SQL Server on Windows. No .NET SDK was available for compilation.

## Build correction
Restored the truncated supplier reservation controller. Configured all four SQL Server connections for .\SQLEXPRESS, keeping existing migration IDs and database names. Run Build-Check.cmd first; it writes Build-Log.txt. If the build fails, inspect the first actual compiler or NuGet error before running migrations. The Farmer build failure shown in the screenshot could not be reproduced here; no .NET SDK or SQL Server is available in the packaging environment.

## Final UI and formatting revision
- `/` and `/Home/Index` show the public landing dashboard with platform overview, role cards, workflow and account links. No sign-in or API data is required for anonymous visitors.
- `/Home/Dashboard` remains protected. Login and authenticated form submissions return to this route; sign out returns to the public home.
- Farmer and Supplier registration links preselect the appropriate role; Officer and Admin remain sign-in only.
- Reorganized the previously compressed C# controllers, models, services, Razor and CSS. Existing database names, migration IDs, EF models, API ports and SQL server connection settings are retained. Existing records are not reset.
- All illustrations and CSS are local. No external font or image service is required.
- The public UI is an informational dashboard; it intentionally does not expose live counts or private data before authentication.
- Static checks are not a substitute for compilation and local SQL Server testing. Run Build-Check.cmd, then Start-AgriConnect.cmd. Test home without cookies, account registration, login, logout and role authorization.

## Regional-routing upgrade (28 November 2026)
- Existing records receive Ampara as a migration default; review and correct account districts before demonstration. Newly registered suppliers and farmers select a district. A request has a separately selected delivery district. Admin can update account district and reassign a pending request to an active officer in that district. New requests choose the first active regional officer by account ID; if none exists, the request remains unassigned. An eligible officer can claim it during review. Existing pending assignments may require admin reassignment if an officer becomes inactive or moves.
- Supplier inbox filters by account district and shows a count of unquoted pending requests on refresh. Confirmed orders remain accessible to their selected supplier even if the supplier changes district. No background notification transport.
- Public marketplace at /Home/Marketplace; crop contact details are explicitly public. The guest response omits owner email. Admin CSV at /Admin/ExportOrders is role protected.
- Keep the four databases; new migrations add only Region to Accounts and Region/AssignedOfficer to Requests. Back up existing databases before migration. No new fifth stakeholder API is needed for team leader; coordinate integration, QA, documentation and demo. Confirm five-member group eligibility with lecturer because brief says 3–4.
- Build, migration, and smoke tests remain unexecuted here; the expanded smoke test assumes seeded Ampara accounts are active and unchanged. Do not represent it as passed before running.
- Additional changes: health checks now test database connectivity; initial dashboard reads execute concurrently; service calls have a 15-second request timeout; farmers can remove their own crop listings from the dashboard. These changes are source-level only until local tests pass.
