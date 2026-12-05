# Dukkanak MVP scope

## Target
Small groceries and neighborhood supermarkets in Egypt.

## Platforms
- Android
- Desktop/browser web

## First release modules
1. Authentication and company/store setup
2. Product catalog, categories, units and barcode
3. Sales invoices and returns
4. Supplier purchases and receiving
5. Stock ledger and stock counts
6. Expenses and cash sessions
7. Basic customer/supplier balances
8. Sales, purchases, stock and profit reports
9. Employee roles and audit log
10. Backup and cross-device synchronization

## Accounting invariants
- Stock is derived from immutable posted stock movements.
- Posted documents are reversed, not silently deleted.
- Every write is scoped to company and store.
- Every document line snapshots the unit price and cost used at posting time.
- Idempotency keys prevent duplicate posting during network retries.
- Profit reports distinguish gross profit from operating expenses.
- Tax/e-invoice compliance is out of MVP until requirements are validated.

## Release gates
- Correct stock after sale, purchase, return and adjustment.
- Correct moving weighted-average cost.
- Offline queue survives app restart.
- Reconnect does not duplicate invoices or stock movements.
- Unauthorized users cannot read or write another company's data.
- Android and Web produce identical business totals.
