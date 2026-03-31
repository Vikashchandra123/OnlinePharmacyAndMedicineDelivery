# Pharmacy Endpoint Verification Report

Date: 2026-03-27 03:29 IST

## Summary

- Gateway base URL: `http://localhost:8080`
- Total endpoints checked live: 39
- Passed: 39
- Failed: 0
- Verification mode: live gateway calls against running Docker stack and MySQL-backed services

## Test Data Used

- Admin login: `admin@pharmacy.com` / `vikash123`
- Customer login: `customer1@pharmacy.com` / `vikash123`
- Order customer login: `customer2@pharmacy.com` / `vikash123`
- New signup created: `gateway20260327032924@pharmacy.com`
- Created medicine id: `1011`
- Uploaded prescription id: `9007`
- Created address id: `2011`
- Rx order id: `5012`
- Non-Rx order id: `5013`

## Auth Service

| Method | Path | Auth | Expected output | Latest live result |
| --- | --- | --- | --- | --- |
| POST | /api/auth/signup | No | `AuthResponse` with `token`, `tokenType`, `userId`, `name`, `email`, `address`, `role` | PASS 200, created `gateway20260327032924@pharmacy.com` and returned auth payload |
| POST | /api/auth/login | No | `AuthResponse` with JWT bearer token and logged-in user fields | PASS 200 for admin login |
| POST | /api/auth/login | No | `AuthResponse` with JWT bearer token and logged-in user fields | PASS 200 for customer1 login |
| POST | /api/auth/login | No | `AuthResponse` with JWT bearer token and logged-in user fields | PASS 200 for customer2 login |
| GET | /api/auth/me | Bearer token | `UserProfileDTO` with `id`, `name`, `email`, `mobile`, `role`, `createdAt`, `updatedAt`, `active` | PASS 200, customer profile loaded |
| GET | /api/admin/users | Admin bearer token | array of `UserProfileDTO` | PASS 200, admin user list loaded |
| GET | /api/admin/users/11 | Admin bearer token | single `UserProfileDTO` for requested user id | PASS 200, user `11` fetched |
| PUT | /api/admin/users/12 | Admin bearer token | updated `UserProfileDTO` reflecting role and active flag | PASS 200, user `12` updated |

## Catalog Service

| Method | Path | Auth | Expected output | Latest live result |
| --- | --- | --- | --- | --- |
| GET | /api/catalog/categories | No | array of `CategoryDTO` with `id`, `name`, `description`, `imageUrl` | PASS 200, categories returned |
| GET | /api/catalog/categories/1 | No | single `CategoryDTO` | PASS 200, category `1` returned |
| GET | /api/catalog/medicines | No | array of `MedicineDTO` with category, pricing, stock, prescription flag, active flag | PASS 200, medicines returned |
| GET | /api/catalog/medicines/1 | No | single `MedicineDTO` | PASS 200, medicine `1` returned |
| POST | /api/catalog/medicines | Admin bearer token | created `MedicineDTO` with generated `id` | PASS 200, created medicine `1011` |
| PUT | /api/catalog/medicines/1011 | Admin bearer token | updated `MedicineDTO` for medicine `1011` | PASS 200, medicine `1011` updated |
| DELETE | /api/catalog/medicines/1011 | Admin bearer token | success message string for soft delete | PASS 200, medicine `1011` soft-deleted |
| POST | /api/catalog/prescriptions/upload | Customer bearer token | `PrescriptionResponseDTO` with `id`, `userId`, `fileName`, `fileUrl`, `fileType`, `status`, `uploadedAt` | PASS 200, uploaded prescription `9007` |
| GET | /api/catalog/prescriptions/9007 | Customer bearer token | single `PrescriptionResponseDTO` | PASS 200, prescription `9007` fetched |
| GET | /api/catalog/prescriptions/my | Customer bearer token | array of `PrescriptionResponseDTO` | PASS 200, customer prescription list returned |

## Order Service

| Method | Path | Auth | Expected output | Latest live result |
| --- | --- | --- | --- | --- |
| GET | /api/orders/cart | Customer bearer token | `CartDTO` with `id`, `userId`, `items`, `totalAmount`, `totalItems` | PASS 200, cart returned |
| POST | /api/orders/cart/items | Customer bearer token | updated `CartDTO` including new item | PASS 200, medicine `1` added to cart |
| PUT | /api/orders/cart/items/4027?quantity=3 | Customer bearer token | updated `CartDTO` with changed quantity and totals | PASS 200, cart item `4027` quantity updated |
| DELETE | /api/orders/cart/items/4027 | Customer bearer token | updated `CartDTO` after item removal | PASS 200, cart item `4027` removed |
| POST | /api/orders/cart/items | Customer bearer token | updated `CartDTO` including prescription-required item | PASS 200, Rx medicine added |
| POST | /api/orders/addresses | Customer bearer token | created `AddressDTO` with generated `id` | PASS 200, address `2011` created |
| GET | /api/orders/addresses | Customer bearer token | array of `AddressDTO` | PASS 200, addresses returned |
| POST | /api/orders/checkout/start | Customer bearer token | `OrderResponse` with order `id`, `items`, `deliveryAddress`, `prescriptionId`, `status`, `totalAmount`, `deliverySlot`, `createdAt` | PASS 200, Rx order `5012` created |
| GET | /api/orders | Customer bearer token | array of `OrderResponse` | PASS 200, order list returned |
| GET | /api/orders/5012 | Customer bearer token | single `OrderResponse` for order `5012` | PASS 200, order `5012` fetched |
| PUT | /api/orders/5012/status | Admin bearer token | updated `OrderResponse` with new order status | PASS 200, order `5012` moved to `PRESCRIPTION_APPROVED` |
| POST | /api/orders/5012/payment | Customer bearer token | `PaymentResponse` with `orderId`, `status`, `orderStatus`, `message` | PASS 200, payment processed |
| PUT | /api/orders/5012/status | Admin bearer token | updated `OrderResponse` with new order status | PASS 200, order `5012` moved to `PACKED` |
| POST | /api/orders/checkout/start | Customer bearer token | `OrderResponse` for non-prescription order | PASS 200, non-Rx order `5013` created |
| POST | /api/orders/5013/cancel | Customer bearer token | updated `OrderResponse` with cancelled status | PASS 200, order `5013` cancelled |
| DELETE | /api/orders/cart | Customer bearer token | success message string for cart clear | PASS 200, cart cleared |

## Admin Service

| Method | Path | Auth | Expected output | Latest live result |
| --- | --- | --- | --- | --- |
| GET | /api/admin/dashboard | Admin bearer token | `DashboardDTO` with `totalOrders`, `pendingPrescriptions`, `lowStockMedicines`, `totalMedicines`, `totalCategories`, `totalRevenue`, `recentOrders` | PASS 200, dashboard returned |
| GET | /api/admin/reports/sales | Admin bearer token | map/object sales report payload | PASS 200, sales report returned |
| GET | /api/admin/reports/inventory | Admin bearer token | map/object inventory report payload | PASS 200, inventory report returned |
| GET | /api/admin/orders | Admin bearer token | array of `OrderSummaryDTO` with `id`, `userEmail`, `status`, `totalAmount`, `createdAt` | PASS 200, admin order list returned |
| PUT | /api/admin/orders/5012/status | Admin bearer token | updated `OrderSummaryDTO` with changed status | PASS 200, order `5012` moved to `OUT_FOR_DELIVERY` |

## Final Status

- Admin bearer token flow is working through gateway Swagger and direct gateway calls.
- Catalog, order, auth, and admin endpoints are all reachable through the centralized gateway.
- The latest live run matched the expected response type for every endpoint that was checked.
