HIRWA SPAREPARTS SHOP — WEBSITE + ADMIN PACKAGE
================================================

INCLUDED FILES
--------------
index.html                    Customer storefront
admin.html                    Owner-only Supabase admin dashboard
js/default-shop-data.json     Full starter catalog (8 categories, 480 products)
supabase-schema.sql           Supabase database, RLS and image-storage setup SQL
js/supabase-config.js         Public Supabase config (fill in project URL + publishable key)
supabase-seed.sql             Imports the 8 categories and 480 starter products
README.txt                    Setup and launch notes
PUBLISHING-CHECKLIST.txt      Required security and cloud go-live checklist

ADMIN FEATURES IN THE OWNER-SECURED CLOUD PACKAGE
-----------------------------------
- Add, edit, delete and move products between categories.
- Edit product name, code, price, availability and image.
- Add, edit and delete categories (a category with products cannot be deleted).
- Add, edit and delete homepage promotions.
- Select main or right-side promotion position.
- Multiple active right-side promotions rotate automatically one after another.
- Import/export a JSON backup.

PUBLISHING REQUIREMENT — COMPLETE THE OWNER SETUP BELOW BEFORE GOING LIVE
--------------------------------------------------------------------------
The owner sign-in and database policies are built into this package, but your own Supabase project, owner Auth account and public config values must be provisioned before admin access can work. Do not put a private service-role key in this website. Export Backup regularly.

This ZIP now includes Supabase Auth owner sign-in, an admin allow-list check, cloud CRUD for categories/products/promotions, image uploads to Supabase Storage, public storefront reads, Row Level Security policies, and a seed SQL file for the 8 categories / 480 products. It does NOT contain your live Supabase project, project URL, publishable key, owner account or password. You must create these in your own Supabase project and complete the setup below before use. The dashboard remains locked until the configured owner successfully signs in and their Auth user ID is on public.admin_users.

A step-by-step checklist is also provided in PUBLISHING-CHECKLIST.txt.

OWNER-ONLY SECURITY — HOW IT WORKS
----------------------------------
- Admin sign-in uses Supabase Auth email/password. There is no public sign-up form.
- After sign-in, admin.html checks whether that exact Auth user ID exists in public.admin_users.
- If the account is not allow-listed, the session is immediately signed out and the dashboard stays hidden.
- All admin changes are sent to Supabase Database / Storage. Row Level Security policies independently block writes from every non-owner account, even if someone bypasses the page UI.
- The storefront reads categories/products/active promotions from the cloud. Customers do not need an account.
- The browser uses only the Supabase publishable/anon key. Never include a service_role / secret key in any HTML or JavaScript file.

REQUIRED SUPABASE SETUP BEFORE USING THE SITE
---------------------------------------------
1. Create your own Supabase project.
2. In the Supabase SQL Editor, run supabase-schema.sql.
3. In Supabase Authentication > Users, create the owner's account using an email and a strong unique password. Turn off public sign-ups in Authentication settings; do not publish a customer sign-up link for admin access.
4. Copy the owner user's UUID from Authentication > Users.
5. In SQL Editor, run this statement with the real UUID substituted:
   insert into public.admin_users(user_id) values ('YOUR-OWNER-AUTH-USER-UUID');
   This allow-lists only that owner. Do not add other users unless you intentionally want to grant them owner-level editing rights.
6. Run supabase-seed.sql to import the 8 categories and 480 starter products. Do this once on a new/empty project. Re-running it updates matching product/category IDs to the supplied starter values.
7. Open Project Settings > API (or API Keys) and copy the Project URL and publishable/anon key. Put those two public values in js/supabase-config.js. Never use the service_role/secret key.
8. Publish the folder on HTTPS. Open admin.html and sign in with the owner credentials. A non-allow-listed account must be denied.
9. Test the storefront in a separate private/incognito browser. Add/edit a test product as owner, refresh the customer storefront and confirm it appears. Delete the test product afterward.
10. Test that an ordinary signed-in test account cannot insert/update/delete categories, products, promotions or images. Remove that test account after testing.

IMPORTANT OWNER ACCESS RULES
----------------------------
- Keep the owner password private and enable multi-factor authentication in Supabase if available for your project.
- Do not share the owner login. Everyone listed in admin_users has full editing rights.
- If the owner loses access, recover it through Supabase Authentication; do not add an insecure password field to the website.
- Do not delete or weaken Row Level Security policies.
- The database stores the catalog and images, not a localStorage-only copy. Export Backup is still available as an extra precaution.
- Images selected from the Admin dashboard are uploaded into the public hirwa-media bucket; the image URLs are public for display, but only allow-listed admins can upload, replace or delete them.

CUSTOMER LOCATION IN WHATSAPP ORDERS
------------------------------------
The checkout includes an optional "Use my current location" button. The browser
asks the customer for permission before the site reads GPS coordinates. If the
customer approves, a Google Maps link to those coordinates is included in the
WhatsApp order. Customers can clear the location before ordering, or enter a
delivery address / nearby landmark manually instead. The site does not request
location automatically and does not require a maps/geocoding API key.

Browser geolocation normally requires a secure website (HTTPS) or localhost.
It should work on VS Code Live Server at localhost and on the published HTTPS
site. If permission is denied, location is unavailable, or the device has no GPS
fix, customers can still submit the order using the manual address field.
Location is sent to the shop only when the customer continues to WhatsApp and
sends the prepared order message. Do not describe GPS coordinates as a verified
street address; the map link shows the coordinates returned by the device.

LOCAL PREVIEW
-------------
1. Extract the ZIP.
2. Open the extracted folder in VS Code.
3. Start Live Server from this folder.
4. Open index.html for the storefront.
5. After Supabase setup, open admin.html and sign in as the allow-listed owner.
6. Keep all website files in the same project folder.
7. Use Admin > Export Backup before major catalog changes.

SUPABASE SETUP
--------------
Follow the REQUIRED SUPABASE SETUP BEFORE USING THE SITE section above. The files are:
- supabase-schema.sql: creates the database tables, owner allow-list, RLS rules and storage bucket policies.
- supabase-seed.sql: inserts the starter categories and products.
- js/supabase-config.js: the only browser config file to edit; use Project URL + publishable/anon key only.

PROFESSIONAL LAUNCH CHECKLIST
-----------------------------
[ ] Restore and verify the original images/ folder; it was not included in the
    uploaded source file, so some existing image paths may not resolve. The cloud seed
    stores existing relative image paths; upload/replace missing media in Admin after setup.
[ ] Verify all 480 starter product names, categories, prices, codes and stock.
[ ] Run Supabase schema, owner allow-list and seed SQL; configure js/supabase-config.js.
[ ] Complete owner/non-owner security tests and storefront cloud-sync tests.
[ ] Set up secure admin authentication and test admin/non-admin permissions.
[ ] Test product search, category navigation, cart quantities and WhatsApp orders.
[ ] Add clear delivery/collection, returns/refunds, privacy and terms information.
[ ] Confirm shop phone/WhatsApp number and response process.
[ ] Set up domain, HTTPS hosting, analytics and uptime monitoring.
[ ] Establish regular database and media backups.
[ ] If taking payments online, integrate an approved payment provider. The listed
    MTN Mobile Money number currently describes manual payment; it is not an
    automatic payment gateway.

DATA / CREDENTIALS NOTE
----------------------
The package contains the 8-category / 480-product starter JSON data and a SQL seed
file. It cannot contain your Supabase project credentials or the owner's password
because no project URL or key was supplied, and secret keys must never be embedded
in a public ZIP. The original images folder and live database records were not supplied.
