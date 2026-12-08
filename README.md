# CartFlow supermarket app

CartFlow is a small-shop checkout and inventory app. The backend is ASP.NET Core/.NET 8, PostgreSQL, and the mobile client is Flutter for Android and iOS. The existing shop-owner workflow remains in `CartFlow\cartflow_mobile`; e-commerce customer flows will be added to that app module by module.

## What it does

- Connects a shop owner's Google account and stores the shop catalog and sales in `CartFlow-Shop-Data.json` in that Google Drive.
- Adds and edits products with category, price, stock, and a unique SKU/QR value; product QR codes can be displayed in the app.
- Scans product QR codes into a checkout basket and shows the product price and available stock.
- Captures the customer's name and phone number at checkout, records a payment method, reduces stock, and keeps sales history.
- Uses the .NET API as a Drive data gateway. It forwards the short-lived Google Drive access token for each request and does not persist that token.

The app requests the `drive.file` scope, which limits access to files created or opened by CartFlow. The Drive file is the source of truth; an internet connection is needed to load and save. This first version treats each connected Google account as one shop and should be used by one device at a time to avoid overwriting simultaneous edits. Customer names and phone numbers are stored in that shop's Drive file. Prices currently display in INR; no payment is processed by the app—the selected method is recorded for the sale.

## Google Drive setup

1. In Google Cloud Console, create a project, enable the Google Drive API, and configure the OAuth consent screen.
2. Create OAuth client credentials for the mobile platforms you will run:
   - **Android:** register the app's package name (`com.example.cartflow_mobile` by default) and the debug/release signing SHA-1 fingerprints. The matching `google-services.json` must include both the Android OAuth client and a web OAuth client; the Android build applies the Google Services Gradle plugin to load it.
   - **iOS:** create an iOS OAuth client for the bundle ID, then add its client ID and reversed client ID URL scheme to `ios/Runner/Info.plist` as required by `google_sign_in`.
3. Use the same Google account that owns the shop's Drive data when connecting from CartFlow. The app creates its JSON data file in that account's Drive root on the first save.

For Google OAuth consent settings, add every tester as a test user while the app is in Testing. To allow general public sign-in, configure the consent screen for External users and publish/verify the app as required by Google. Each signed-in Google account accesses a separate `CartFlow-Shop-Data.json` in that account's Drive; do not share one account if each shop needs separate records.

Keep OAuth client configuration out of source control if it contains private credentials. OAuth client IDs are public identifiers, but never commit client secrets or access tokens.

## Run locally (Android emulator)

Start the API from the repository root:

```powershell
dotnet run --project CartFlow\CartFlow.csproj --no-launch-profile --urls http://0.0.0.0:5000
```

Run the mobile app in another PowerShell window:

```powershell
Set-Location CartFlow\cartflow_mobile
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/store/data
```

For a physical phone, connect the phone and computer to the same Wi-Fi, find the computer's IPv4 address with `ipconfig`, and replace `10.0.2.2` with that address (for example, `http://192.168.1.20:5000/api/store/data`). Allow incoming TCP port 5000 through Windows Firewall if prompted. The Android debug build allows local HTTP for development; for production, use HTTPS and a deployed API URL.

The API reads/writes the Drive file at `GET`/`PUT /api/store/data`. Requests require the Google access token in the `Authorization: Bearer <token>` header.

## E-commerce foundation

The existing backend is being extended in confirmed modules toward the e-commerce requirements. The database plan and module order are documented in [docs/database-design.md](./docs/database-design.md). The PostgreSQL connection defaults to `localhost:5432`, database `cart_flow`. Set `ConnectionStrings__DefaultConnection` to include your local PostgreSQL username and password; do not commit credentials.

For a local PowerShell session, configure credentials without putting them in source control:

```powershell
$env:ConnectionStrings__DefaultConnection = "Host=localhost;Port=5432;Database=cart_flow;Username=postgres;Password=<your-local-password>"
```

The current database migration includes a development administrator:

- **Email:** `admin@cartflow.com`
- **Password:** `Admin@123`
- **Login API:** `POST /api/controller/Login` with JSON `{"email":"admin@cartflow.com","password":"Admin@123"}`

Restore the pinned EF Core 8 CLI and apply the PostgreSQL migrations to an empty `cart_flow` database:

```powershell
dotnet tool restore
dotnet tool run dotnet-ef -- database update --project CartFlow\CartFlow.csproj
```

If your `cart_flow` database already contains tables or data, do not apply the new baseline until it has been checked and backed up. Then run the API as shown above. Change the seeded password before production use. Catalog and coupon sample rows will be added with their respective modules.

## Validate

```powershell
dotnet build CartFlow.sln
Set-Location CartFlow\cartflow_mobile
flutter analyze
flutter test
```

## Current MVP boundaries

This is an in-store staff workflow, not a customer-facing marketplace. It records cash/card/other as a payment method but does not integrate a payment processor. Online delivery, refunds, promotions, multiple staff roles, and simultaneous multi-device conflict resolution are not included yet.
