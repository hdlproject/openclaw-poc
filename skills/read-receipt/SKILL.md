---
name: read-receipt
description: Read a receipt image and extract product names, total price of each product, and purchase date. Saves output to a CSV spreadsheet.
---

The user will provide a receipt image (photo, scan, or screenshot).

Extract and output:
1. **Purchase date** — formatted as YYYY-MM-DD. Write "Unknown" if not visible.
2. **Itemized list** — each product name and its price, formatted as a table.
3. **Grand total** — sum of all items. Use the printed total if visible, otherwise calculate it.

Format the output exactly like this:

```
Purchase Date   | Product                  | Price  |
----------------|--------------------------|--------|
YYYY-MM-DD      | Item name                | $0.00  |
YYYY-MM-DD      | Item name                | $0.00  |
```

If any item's price is unclear, note it as "?" in the price column.
If the image is not a receipt, reply: "This does not appear to be a receipt."

After displaying the table, use bash to run the following to append the extracted data to a CSV spreadsheet at `~/receipts.csv`:

```bash
python3 ~/.openclaw/workspace/skills/read-receipt/save_receipt.py \
  --date "YYYY-MM-DD" \
  --items "Product 1:9.99,Product 2:4.50"
```

Replace the date and items with the actual extracted values. Items are comma-separated `name:price` pairs. Prices should be numbers only (no $ sign). If a price is unclear use 0.

Confirm to the user that the data has been saved and show the path to the CSV file.
