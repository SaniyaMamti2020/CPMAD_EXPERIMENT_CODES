# Bulk Inventory QR feature

## What changed
- Adds a `Boxes` tab with a live list of generated QR labels.
- Adds a QR generation action to each category card.
- Generates missing box records up to that category's `numberOfBoxes`.
- Uses Firestore auto-generated document IDs as unique identities.
- Scanning a `BOXID:<firestore-document-id>` QR loads and opens that exact box's details.
- Uses 450 writes per Firestore batch to stay below Firestore's 500-write limit.

## Required pubspec.yaml dependencies
Add these under `dependencies` (keep your existing dependencies):

```yaml
qr_flutter: ^4.1.0
mobile_scanner: ^6.0.2
```

Then run:

```bash
flutter pub get
```

If your Flutter/Dart SDK or existing package versions require it, use the compatible current `mobile_scanner` release.

## Platform camera permissions

### Android
In `android/app/src/main/AndroidManifest.xml`, add this directly inside `<manifest>` and outside `<application>`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
```

### iOS
In `ios/Runner/Info.plist`, add inside the top-level `<dict>`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is required to scan box QR codes.</string>
```

## How to use
1. Open **Categories**.
2. Tap the QR icon on a category. For a category with 500 boxes, this creates 500 box records and unique QR labels.
3. Open the **Boxes** tab to view the QR codes.
4. Tap **Scan box**, point the camera at a label, and the app opens the matching box details.
5. Tapping the QR icon again only creates missing records; it does not intentionally duplicate already-created box records.

## Firestore
A new top-level collection named `Boxes` is used. Each document stores:
- `boxCode`
- `categoryId`
- `categoryName`
- `status`
- `createdAt`

Make sure your Firestore security rules allow authenticated users with the appropriate role to read and create `Boxes` documents. The supplied `lib` archive did not include your Firestore rules, `pubspec.yaml`, or Android/iOS platform folders, so those files were not changed here.

## Printing
The current implementation displays individual QR labels in the Boxes tab. Bulk PDF/print export is not included yet.


## QR scan to order workflow

Scanning a box opens the existing Order Create dialog automatically. The box ID, box code, and category are passed internally; category/box selection is locked to that single scanned box. Customer and payment fields remain editable. Saving creates a new order linked to the box. The same physical box can be scanned again to create further orders. Orders store `boxId` and `boxCode`. Ensure Firestore rules permit the signed-in user to read/update `Boxes` and create `Orders`.


## Reusable box scanning and earnings (updated)
- Scanning an existing box no longer rejects it because it has prior orders.
- Each scan opens a fresh Order Create dialog with the scanned box and category locked and the quantity fixed to 1.
- Each successful order is stored as a separate `Orders` document with `boxId` and `boxCode`.
- The box remains reusable. Its `scanCount` (successful scan-to-order completions), `lastScannedAt`, and `lastOrderId` are updated transactionally with the new order.
- Box Details shows linked order history and totals for order value, collected payments, and pending payments.
- `totalAmount` is order value; `partialAmount` is collected so far; `pendingAmount` is outstanding. This avoids treating unpaid amounts as earnings received.

Existing box documents do not need migration; missing `scanCount` is displayed as 0 until the next successful order.


## Reports: reusable box scan tracking

Each intentional successful QR scan now increments `Boxes/{boxId}.scanCount`
and writes an audit record to `BoxScans`. This happens immediately after the
QR is decoded and the box is verified, before the Orders tab is opened. It is
therefore counted even if the user later cancels order creation.

The Reports screen reads the live `Boxes` collection and displays:
- **Total box scans / opens**: sum of `scanCount` across all box documents.
- **Unique boxes opened**: number of distinct box documents with `scanCount > 0`.

Order creation no longer increments `scanCount`, preventing a single scan
from being counted twice.

Update Firestore security rules to allow authenticated users (or your
appropriate role-based policy) to create/read `BoxScans` records and update
the scan fields on `Boxes` documents. Do not grant unrestricted public access.
