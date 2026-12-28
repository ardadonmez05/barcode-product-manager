# BIM 493 - Barcode Product Manager

A Flutter application developed for the **BIM 493 - Mobile Programming I (4th Assignment)** that allows users to quickly query, add, edit, and delete store products using their barcode numbers with local persistent storage.

## Features

- **Barcode Search:** Quickly query products by barcode number. Highlights the matching product in the table or prompts the user with *"Product not found. Would you like to add a new product?"* if no match exists.
- **Full CRUD Operations:** Create, Read, Update, and Delete products with persistent local storage using `sqflite`.
- **Responsive Grid Layout:** Displays all products in a horizontally and vertically scrollable `DataTable` with dedicated Edit and Delete action buttons per row.
- **Auto Price Calculation:** Automatically calculates the final `Price` (including tax) based on `UnitPrice` and `TaxRate`.
- **Form Validation & Error Handling:**
  - Duplicate barcode prevention (`PRIMARY KEY` constraint).
  - Required field checks (`BarcodeNo`, `ProductName`, `Category`, `UnitPrice`, `TaxRate`, `Price`).
  - Optional (nullable) `StockInfo` field.
  - Prevents negative values for price, tax rate, and stock.
  - Confirmation dialog before deleting a product.
  - User-friendly `SnackBar` notifications for success and error states.

## Database Schema (`ProductTable`)

| Column        | Type    | Constraints | Description |
|---------------|---------|-------------|-------------|
| `BarcodeNo`   | TEXT    | PRIMARY KEY | Unique barcode identifier |
| `ProductName` | TEXT    | NOT NULL    | Name of the product |
| `Category`    | TEXT    | NOT NULL    | Product category |
| `UnitPrice`   | REAL    | NOT NULL    | Base price before tax |
| `TaxRate`     | INTEGER | NOT NULL    | Tax percentage |
| `Price`       | REAL    | NOT NULL    | Final price including tax |
| `StockInfo`   | INTEGER | NULLABLE    | Available stock (optional) |

## Project Structure

```text
lib/
├── main.dart
├── models/
│   └── product.dart
├── database/
│   └── database_helper.dart
├── screens/
│   └── home_screen.dart
└── widgets/
    └── product_form_dialog.dart
```

## Authors:
Arda Dönmez, Harun Behlül Pınarlı