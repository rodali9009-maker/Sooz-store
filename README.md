# SOZ Store - Flutter source project

An Arabic, right-to-left, offline-first multi-category shopping app starter.

## Included
- Flutter app source (`lib/main.dart`)
- Local SQLite database (products and orders)
- Sample products across clothing, shoes, accessories, electronics, home, kitchen, beauty, sports, toys, stationery, automotive, supermarket and pet supplies
- Product browsing, category filters, cart, cash-on-delivery order form
- Basic local admin screen for adding products and viewing orders
- Android project configuration and Codemagic workflow

## Build APK
This is source code, not an APK. Build on a cloud Flutter builder such as Codemagic:
1. Upload this entire project folder to a GitHub repository.
2. Connect that repository to Codemagic.
3. Select Android / Flutter and build an APK (debug for testing, release for distribution).
4. Download the generated APK artifact.

## Important limitations
- Data is stored locally on this device only. It does not sync to other devices.
- Product image upload, editing/deleting products, admin login, inventory reservation, shipping integration, online payments, and cloud backup are not implemented.
- The admin screen is a basic prototype and is not password-protected. Do not use it for sensitive/customer data in a public release until authentication and security are added.
- Test the generated APK on a spare/test device before relying on it.
