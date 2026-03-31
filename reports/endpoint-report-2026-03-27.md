# Pharmacy Endpoint Report

Date: 2026-03-27 03:29:31

## Summary

- Passed: 39
- Failed: 0

## Results

| Method | Path | Result | Status | Details |
| --- | --- | --- | --- | --- |
| POST | /api/auth/signup | PASS | 200 | Created user gateway20260327032924@pharmacy.com |
| POST | /api/auth/login | PASS | 200 | Admin login succeeded |
| POST | /api/auth/login | PASS | 200 | Customer login succeeded |
| POST | /api/auth/login | PASS | 200 | Order customer login succeeded |
| GET | /api/auth/me | PASS | 200 | Customer profile loaded |
| GET | /api/admin/users | PASS | 200 | Admin user list loaded |
| GET | /api/admin/users/11 | PASS | 200 | Fetched customer1 user |
| PUT | /api/admin/users/12 | PASS | 200 | Updated user 12 role/status |
| GET | /api/catalog/categories | PASS | 200 | Fetched categories |
| GET | /api/catalog/categories/1 | PASS | 200 | Fetched category 1 |
| GET | /api/catalog/medicines | PASS | 200 | Fetched medicines |
| GET | /api/catalog/medicines/1 | PASS | 200 | Fetched medicine 1 |
| POST | /api/catalog/medicines | PASS | 200 | Created medicine id 1011 |
| PUT | /api/catalog/medicines/1011 | PASS | 200 | Updated created medicine |
| DELETE | /api/catalog/medicines/1011 | PASS | 200 | Soft-deleted created medicine |
| POST | /api/catalog/prescriptions/upload | PASS | 200 | Uploaded prescription id 9007 |
| GET | /api/catalog/prescriptions/9007 | PASS | 200 | Fetched prescription by id |
| GET | /api/catalog/prescriptions/my | PASS | 200 | Fetched customer prescriptions |
| GET | /api/orders/cart | PASS | 200 | Fetched current cart |
| POST | /api/orders/cart/items | PASS | 200 | Added medicine 1 to cart |
| PUT | /api/orders/cart/items/4027 | PASS | 200 | Updated cart item quantity |
| DELETE | /api/orders/cart/items/4027 | PASS | 200 | Removed cart item |
| POST | /api/orders/cart/items | PASS | 200 | Added Rx medicine to cart |
| POST | /api/orders/addresses | PASS | 200 | Created address id 2011 |
| GET | /api/orders/addresses | PASS | 200 | Fetched addresses |
| POST | /api/orders/checkout/start | PASS | 200 | Created Rx order id 5012 |
| GET | /api/orders | PASS | 200 | Fetched order list |
| GET | /api/orders/5012 | PASS | 200 | Fetched order by id |
| PUT | /api/orders/5012/status | PASS | 200 | Approved prescription on order |
| POST | /api/orders/5012/payment | PASS | 200 | Processed payment |
| PUT | /api/orders/5012/status | PASS | 200 | Advanced paid order to packed |
| POST | /api/orders/checkout/start | PASS | 200 | Created non-Rx order id 5013 |
| POST | /api/orders/5013/cancel | PASS | 200 | Cancelled second order |
| DELETE | /api/orders/cart | PASS | 200 | Cleared cart |
| GET | /api/admin/dashboard | PASS | 200 | Dashboard fetched |
| GET | /api/admin/reports/sales | PASS | 200 | Sales report fetched |
| GET | /api/admin/reports/inventory | PASS | 200 | Inventory report fetched |
| GET | /api/admin/orders | PASS | 200 | Admin order list fetched |
| PUT | /api/admin/orders/5012/status | PASS | 200 | Admin order status updated |
