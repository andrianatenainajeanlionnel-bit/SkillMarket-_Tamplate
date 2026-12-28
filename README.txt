SKILLMARKET - QUICK SETUP GUIDE (FLUTTER + SUPABASE)

1. SUPABASE BACKEND SETUP (FREE):
- Create a free account at https://supabase.com and start a New Project.
- Open "SQL Editor" -> "New query", paste the entire content of "database.sql", and click "Run".
- Go to "Authentication" -> "Sign In / Providers" -> "Email", disable "Confirm email", and click "Save".
- Go to "Project Settings" -> "API" and copy your "Project URL" and "anon public" key.

2. CONNECT THE APP:
- Open "lib/main.dart" and replace 'YOUR_SUPABASE_URL' and 'YOUR_SUPABASE_ANON_KEY' (lines 6 & 7) with your own Supabase keys.

3. BUILD APK & PLAY STORE AAB:
- Upload the files to a public GitHub repository.
- Open the "Actions" tab on GitHub to automatically compile your signed APK and Play Store AAB files in 5 minutes (no PC required), OR run "flutter pub get" and "flutter build apk" locally.

4. CONFIGURE YOUR PAYMENT ACCOUNTS:
- Open the app, create an account, and tap the Key icon in the top-right bar.
- Enter the default Admin PIN: 123456
- Set your own Admin PIN, payment accounts (Mobile Money, IBAN, Airtm, Stripe/PayPal link), local currency symbol, and exchange rate.
