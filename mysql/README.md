# MySQL migration

This folder provides a full MySQL 8.0+ schema with **automatic table creation**, **sample data**, and **login users**.

## Login/credentials table
- `auth_users` stores login credentials for **superadmin + all users**.
- `admin_approvals` stores which superadmin approved which admin.
- `login_audit_logs` stores login history.

## Superadmin control of admins
- Admin users can stay in `pending` until approved.
- Procedure `approve_admin_user(superadmin_id, admin_user_id, notes)` records approval and activates admin.
- Trigger `trg_auth_users_admin_approval_check` blocks activating admins who have not been approved.

## Run full setup (auto-creates DB + tables + seed data)

```bash
mysql -u root -p < mysql/full_mysql_schema.sql
```

## Seeded sample login accounts
- `superadmin@mose.local` (role: superadmin)
- `admin@mose.local` (role: admin, starts as pending)
- `treasurer@mose.local` (role: treasurer)
- `secretary@mose.local` (role: secretary)
- `staff@mose.local` (role: staff)
- `member@mose.local` (role: member)

> Password hashes are placeholders; replace with real bcrypt/argon2 hashes before production.

## Environment

```env
DB_HOST="127.0.0.1"
DB_USER="root"
DB_PASSWORD="Movile@123"
DB_NAME="mose"
DB_PORT="3306"
```
