# Security Guide — Roommate Finder

## Supabase Credentials

**Keys are NOT stored in source code.** Pass them at run/build time via `--dart-define`:

```bash
# Development
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key

# Production build
flutter build apk \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

**In VS Code**, add a `.vscode/launch.json`:
```json
{
  "configurations": [
    {
      "name": "Flutter (dev)",
      "type": "dart",
      "request": "launch",
      "args": [
        "--dart-define=SUPABASE_URL=https://your-project.supabase.co",
        "--dart-define=SUPABASE_ANON_KEY=your-anon-key"
      ]
    }
  ]
}
```

`.vscode/` is in `.gitignore` by default — your keys stay local.

---

## Admin Access

Admin role is granted **only** to these exact whitelisted emails (see `auth_service.dart`):
- `admin@roommatefinder.com`
- `admin@roommate.com`

No substring or prefix matching is used. To add a new admin email, update the whitelist in:
- `lib/services/auth_service.dart` → `getUserRole()`
- `lib/services/user_approval_service.dart` → `_kAdminEmails`

---

## What NOT to do

| ❌ Don't | ✅ Do instead |
|---|---|
| Hardcode keys in `main.dart` | Use `--dart-define` |
| Commit `.env` to Git | `.env` is already in `.gitignore` |
| Use `email.contains('admin')` for role check | Use exact email whitelist |
| Store sensitive data in SharedPreferences unencrypted | Use flutter_secure_storage for secrets |

---

## Supabase Row Level Security (RLS)

For production, enable RLS on all tables in the Supabase dashboard:

```sql
-- Only authenticated users can read approved listings
CREATE POLICY "Public read approved listings"
ON listings FOR SELECT
USING (is_approved = true);

-- Only the owner can insert their own listing
CREATE POLICY "Authenticated users insert own listing"
ON listings FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Only admins can update approval status
CREATE POLICY "Admin can update listings"
ON listings FOR UPDATE
USING (
  EXISTS (
    SELECT 1 FROM profiles
    WHERE profiles.id = auth.uid()
    AND profiles.user_type = 'admin'
  )
);
```

Apply similar policies to `profiles` and `reviews` tables.
