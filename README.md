# Snuggles book

Our household app. It's a single web page (index.html). Everything we add is saved in our own Supabase project.

## Files
- **index.html**: the whole app, in French and English
- **sw.js**: lets the app open without a connection
- **config.js**: the Supabase address and public key
- **supabase-setup.sql**: sets up the database (run once)
- **photos/**: recipe photos
- **manifest.json**, icons: so it installs on the phone's Home Screen

## Setup (one time)
1. In Supabase, open your project, then **SQL Editor → New query**. Paste `supabase-setup.sql`, put your two emails at the bottom, and press **Run**.
2. Go to **Authentication → Users → Add user → Create new user**. Add each of you with an email and password, and tick **Auto Confirm User**.
3. Go to **Authentication → Sign In / Providers** and turn off **Allow new users to sign up**.
4. Go to **Project Settings → API**. Copy the **Project URL** and the **anon / publishable** key into `config.js`.
5. Open the app, sign in, go to **Home → Settings, backup and sign-in**, and load the backup file.

## Adding someone later
Add their email to the `members` table, then create their user under Authentication → Users.

## Backups
In the app: **Home → Settings, backup and sign-in**, then back up. Do it every so often.

## For Jackie (Muse)
See [HANDBOOK.md](HANDBOOK.md): how to read and change the data, and how to change the code.
