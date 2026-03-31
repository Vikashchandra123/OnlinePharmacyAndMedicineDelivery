# Swagger Manual Test Sheet

Date: 2026-03-27
Gateway Swagger URL: `http://localhost:8080/swagger-ui.html`

## Before You Start

1. Open `http://localhost:8080/swagger-ui.html`
2. Press `Ctrl + F5` once to hard refresh
3. Expand `auth-controller`
4. Run admin login first
5. Copy the returned JWT token
6. Click `Authorize`
7. Paste: `Bearer <your-jwt-token>`
8. Click `Authorize` and then `Close`

Admin test credentials:

```text
email: admin@pharmacy.com
password: vikash123
```

Customer test credentials:

```text
email: customer1@pharmacy.com
password: vikash123
```

Order customer credentials:

```text
email: customer2@pharmacy.com
password: vikash123
```

## Auth Endpoints

### POST `/api/auth/signup`

Use this body:

```json
{
  "name": "Swagger Customer",
  "email": "swagger.customer.20260327@pharmacy.com",
  "mobile": "8102418999",
  "password": "vikash123",
  "address": "Ara Bihar"
}
```

Expected:

- Status `200`
- Response contains `token`
- Response contains `userId`
- Response `role` should be `CUSTOMER`

### POST `/api/auth/login`

Admin body:

```json
{
  "email": "admin@pharmacy.com",
  "password": "vikash123"
}
```

Expected:

- Status `200`
- Response contains `token`
- Response `role` should be `ADMIN`

Customer body:

```json
{
  "email": "customer1@pharmacy.com",
  "password": "vikash123"
}
```

Expected:

- Status `200`
- Response contains `token`
- Response `role` should be `CUSTOMER`

### GET `/api/auth/me`

Expected:

- Status `200`
- Response contains `id`, `name`, `email`, `mobile`, `role`, `active`

### GET `/api/admin/users`

Requires admin token.

Expected:

- Status `200`
- Response is an array
- Each item contains `id`, `name`, `email`, `role`, `active`

### GET `/api/admin/users/{id}`

Suggested id: `11`

Expected:

- Status `200`
- Response contains matching `id`

### PUT `/api/admin/users/{id}`

Suggested id: `12`

```json
{
  "role": "CUSTOMER",
  "active": true
}
```

Expected:

- Status `200`
- Response shows updated `role`
- Response shows updated `active`

## Catalog Endpoints

### GET `/api/catalog/categories`

Expected:

- Status `200`
- Response is an array
- Each item contains `id`, `name`, `description`

### GET `/api/catalog/categories/{id}`

Suggested id: `1`

Expected:

- Status `200`
- Response contains `id`, `name`, `description`

### GET `/api/catalog/medicines`

Expected:

- Status `200`
- Response is an array
- Each item contains `id`, `name`, `price`, `stock`, `requiresPrescription`, `active`

Optional query tests:

- `name=Paracetamol`
- `categoryId=1`
- `requiresPrescription=false`

### GET `/api/catalog/medicines/{id}`

Suggested id: `1`

Expected:

- Status `200`
- Response contains `id`, `name`, `category`, `price`, `stock`

### POST `/api/catalog/medicines`

Requires admin token.

```json
{
  "name": "Swagger Test Medicine",
  "description": "Created from gateway swagger",
  "categoryId": 1,
  "manufacturer": "Gateway Labs",
  "price": 88.5,
  "stock": 25,
  "requiresPrescription": false,
  "imageUrl": "https://example.com/swagger-medicine.jpg",
  "dosageInfo": "One tablet after meals",
  "sideEffects": "None"
}
```

Expected:

- Status `200`
- Response contains generated `id`
- Response `name` should be `Swagger Test Medicine`

### PUT `/api/catalog/medicines/{id}`

Use the id returned by create.

```json
{
  "name": "Swagger Test Medicine Updated",
  "description": "Updated from gateway swagger",
  "categoryId": 1,
  "manufacturer": "Gateway Labs",
  "price": 92.0,
  "stock": 30,
  "requiresPrescription": false,
  "imageUrl": "https://example.com/swagger-medicine-updated.jpg",
  "dosageInfo": "Two tablets after meals",
  "sideEffects": "Mild sleepiness"
}
```

Expected:

- Status `200`
- Response contains same `id`
- Response `name` should be updated

### DELETE `/api/catalog/medicines/{id}`

Use the id returned by create.

Expected:

- Status `200`
- Response is a success message string

### POST `/api/catalog/prescriptions/upload`

Requires customer token.

File to upload:

[sample-prescription.pdf](/C:/Users/ASUS/Desktop/Online%20Pharmacy%20and%20Medicine%20Deliveryy/temp/sample-prescription.pdf)

Expected:

- Status `200`
- Response contains `id`
- Response contains `fileName`
- Response `status` should be `PENDING`

### GET `/api/catalog/prescriptions/{id}`

Use the id returned by upload.

Expected:

- Status `200`
- Response contains matching `id`
- Response contains `fileUrl`, `fileType`, `status`

### GET `/api/catalog/prescriptions/my`

Requires customer token.

Expected:

- Status `200`
- Response is an array
- Each item contains `id`, `fileName`, `status`, `uploadedAt`

## Order Endpoints

Use `customer2@pharmacy.com` token for this section.

### GET `/api/orders/cart`

Expected:

- Status `200`
- Response contains `items`, `totalAmount`, `totalItems`

### POST `/api/orders/cart/items`

Non-Rx item body:

```json
{
  "medicineId": 1,
  "medicineName": "Paracetamol",
  "price": 50.0,
  "quantity": 2,
  "requiresPrescription": false
}
```

Expected:

- Status `200`
- Response cart contains the new item
- `totalItems` increases

### PUT `/api/orders/cart/items/{itemId}`

Use an existing cart item id and set query param `quantity=3`.

Expected:

- Status `200`
- Response cart item quantity becomes `3`

### DELETE `/api/orders/cart/items/{itemId}`

Expected:

- Status `200`
- Response cart no longer contains that item

### POST `/api/orders/addresses`

```json
{
  "fullName": "Customer Two",
  "mobile": "8102418075",
  "addressLine1": "Main Road",
  "addressLine2": "Near Pharmacy",
  "city": "Ara",
  "state": "Bihar",
  "pincode": "802301",
  "default": true
}
```

Expected:

- Status `200`
- Response contains generated `id`
- Response `default` should be `true`

### GET `/api/orders/addresses`

Expected:

- Status `200`
- Response is an array of saved addresses

### POST `/api/orders/checkout/start`

Prescription order body:

```json
{
  "addressId": 2011,
  "prescriptionId": 102,
  "deliverySlot": "10AM-12PM"
}
```

Expected:

- Status `200`
- Response contains order `id`
- Response contains `items`
- Response status should be either `PRESCRIPTION_PENDING` or next valid workflow status

### GET `/api/orders`

Expected:

- Status `200`
- Response is an array of orders

### GET `/api/orders/{id}`

Use the order id returned by checkout.

Expected:

- Status `200`
- Response contains matching `id`

### PUT `/api/orders/{id}/status`

Requires admin token.

```json
{
  "status": "PRESCRIPTION_APPROVED"
}
```

Expected:

- Status `200`
- Response `status` should be `PRESCRIPTION_APPROVED`

### POST `/api/orders/{id}/payment`

Use customer token.

```json
{
  "paymentMethod": "CARD",
  "transactionReference": "TXN-SWAGGER-20260327"
}
```

Expected:

- Status `200`
- Response contains `orderId`
- Response `status` should indicate payment success
- Response `orderStatus` should move to `PAID`

### PUT `/api/orders/{id}/status`

Requires admin token.

```json
{
  "status": "PACKED"
}
```

Expected:

- Status `200`
- Response `status` should be `PACKED`

### POST `/api/orders/{id}/cancel`

Use a different order that is still cancellable.

Expected:

- Status `200`
- Response `status` should become `CUSTOMER_CANCELLED`

### DELETE `/api/orders/cart`

Expected:

- Status `200`
- Response is a success message string

## Admin Endpoints

Use admin token.

### GET `/api/admin/dashboard`

Expected:

- Status `200`
- Response contains `totalOrders`
- Response contains `pendingPrescriptions`
- Response contains `lowStockMedicines`
- Response contains `recentOrders`

### GET `/api/admin/reports/sales`

Expected:

- Status `200`
- Response is a JSON object
- Should contain sales-related keys and numeric totals

### GET `/api/admin/reports/inventory`

Expected:

- Status `200`
- Response is a JSON object
- Should contain inventory-related keys and counts

### GET `/api/admin/orders`

Expected:

- Status `200`
- Response is an array
- Each item contains `id`, `userEmail`, `status`, `totalAmount`, `createdAt`

### PUT `/api/admin/orders/{id}/status`

Suggested body:

```json
{
  "status": "OUT_FOR_DELIVERY"
}
```

Expected:

- Status `200`
- Response `status` should be `OUT_FOR_DELIVERY`

## Notes

- If `Authorize` seems ignored, hard refresh Swagger with `Ctrl + F5` and authorize again.
- Use `Bearer <token>` format exactly.
- For admin endpoints, customer tokens will return `403 Forbidden`.
- For customer-only endpoints, use customer tokens, not the admin token.
- If an endpoint takes a generated id, first run its create endpoint and reuse that returned id.
