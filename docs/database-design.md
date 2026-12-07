# CartFlow e-commerce database design

## Database and assumptions

- Database engine: PostgreSQL via Npgsql and Entity Framework Core.
- Local connection: `localhost:5432`, database `cart_flow`; configure credentials using the `ConnectionStrings__DefaultConnection` environment variable or user secrets.
- Currency and tax defaults: INR and GST, configurable per store and product.
- Product and order prices use fixed-precision decimal columns, never floating-point values.
- Payment gateways, email/SMS delivery, and shipping carriers will be integrated behind providers; credentials belong in environment/user secrets, not source control.

## Core entities and relationships

All tables use a primary key; foreign keys are indexed. Timestamps are UTC. Soft deletion is used for user-facing catalog/customer records where order history must remain intact.

| Area | Tables | Main relationships / constraints |
|---|---|---|
| Identity | `Users`, `Roles`, `UserRoles`, `VerificationTokens`, `Addresses` | Unique normalized email and phone; a user may have multiple roles and addresses. Verification tokens store hashes and expiry, not raw codes. |
| Catalog | `Categories`, `Brands`, `Products`, `ProductImages`, `ProductVariants`, `TaxRates` | Categories are parent/child; products belong to a category and optionally a brand; variants have unique SKUs and prices. Product and category active status controls storefront visibility. |
| Inventory | `InventoryItems`, `InventoryMovements` | One stock balance per variant; movements are immutable stock-in/out/adjustment records with quantity, reason, actor, and timestamp. Stock cannot become negative. |
| Promotions | `Coupons`, `CouponProducts`, `CouponCategories`, `Banners` | Coupons define percentage/fixed discounts, minimum spend, validity, usage limits, and first-order eligibility. Product/category links scope eligible items. |
| Shopping | `Carts`, `CartItems`, `Wishlists`, `WishlistItems` | One active cart and wishlist per customer; item rows reference a product variant. Prices are revalidated at checkout. |
| Orders | `Orders`, `OrderItems`, `OrderStatusHistory` | Unique order number; line items snapshot SKU, title, quantity, unit price, tax, and discount at purchase time. Partial cancellation is represented per order item. |
| Payment | `Payments`, `PaymentTransactions`, `Refunds` | An order may have payment attempts and partial/full refunds; gateway transaction identifiers are unique when present. |
| Delivery | `Shipments`, `ShipmentEvents`, `ShippingRates` | Shipments snapshot destination and shipping charge; tracking number and delivery-partner details are retained with status events. |
| Returns | `ReturnRequests`, `ReturnItems`, `ReturnEvidence` | Customer return/replacement requests link to order items; moderation and refund status are auditable. Evidence stores file references, not image blobs. |
| Reviews | `Reviews`, `ReviewImages` | One review per customer/order-item; verified-purchase status is derived from a delivered order. Moderation status is explicit. |
| Communications | `Notifications`, `NotificationTemplates` | Notification attempts record channel, delivery state, and timestamps; templates contain no provider secrets. |
| Operations | `StoreSettings`, `AuditEvents` | Company, invoice, tax, currency, shipping, and payment configuration is stored as typed settings; sensitive provider secrets remain outside the database. |

Dashboard and report totals should be calculated from orders, payments, refunds, and inventory movements, rather than stored as independently mutable counters. Read-optimized views can be added after the transactional schema is in place.

## Build modules

1. **Database foundation and admin sign-in** - PostgreSQL configuration, migration baseline, seeded administrator, JWT sign-in. (Current module.)
2. **Customer accounts** - registration, verification, password reset, profile, roles, activation, and saved addresses.
3. **Catalog and categories** - category tree, brands, products, images, variants, GST, featured/trending states.
4. **Inventory** - stock balances, movement history, adjustments, low-stock alerts, and stock reservation checks.
5. **Cart and wishlist** - persistent customer carts and wishlists, availability, and quantity validation.
6. **Offers and promotions** - coupons, applicability rules, first-order offers, and banners.
7. **Checkout and pricing** - address selection, GST/shipping totals, coupon validation, and order confirmation.
8. **Orders** - order numbers, immutable price snapshots, processing, cancellation, and invoices.
9. **Payments** - COD and provider integration, transaction outcomes, reconciliation, and refunds.
10. **Shipping and delivery** - shipment assignment, tracking, delivery confirmation, and failed-delivery handling.
11. **Returns and refunds** - customer requests, evidence, approval, replacement, and refund workflow.
12. **Reviews and notifications** - moderated reviews and event-driven email/SMS/in-app notifications.
13. **Admin, settings, and reports** - dashboard, analytics, exports, business settings, and audit views.

## Seed data

The current EF migration seeds the administrator below. Catalog and coupon examples are planned to be seeded with their corresponding modules so they match the final schema:

| Type | Example |
|---|---|
| Admin | `admin@cartflow.com` / `Admin@123` |
| Categories | `Electronics`, `Home & Kitchen`, `Fashion` |
| Products | `Wireless Mouse` (SKU `ELEC-MOUSE-001`), `Steel Bottle` (SKU `HOME-BOTTLE-001`) |
| Coupon | `WELCOME10` (10% off, minimum cart value INR 500) |

Change the development admin password before exposing a deployment to users.
