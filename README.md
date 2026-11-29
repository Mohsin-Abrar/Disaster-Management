# Disaster Response Center (Node.js + Express + PostgreSQL)
<img width="1328" height="680" alt="image" src="https://github.com/user-attachments/assets/145b6207-c27e-4c62-8816-93377c5aef24" />
<img width="1346" height="663" alt="image" src="https://github.com/user-attachments/assets/0e109c2f-e765-4b33-8abc-0b2b46537d80" />
<img width="1350" height="669" alt="image" src="https://github.com/user-attachments/assets/7685fe87-db1c-4f82-97f4-8f21b78038e4" />
<img width="1335" height="637" alt="image" src="https://github.com/user-attachments/assets/50708987-2512-4f02-8ebf-964b16b09268" />
<img width="1336" height="634" alt="image" src="https://github.com/user-attachments/assets/b91eaabd-1545-4450-a190-bf0934db006a" />




## Setup with pgAdmin
1. Install Node.js (v18 or newer) from nodejs.org.
2. In pgAdmin: right-click Databases > Create > Database, name it `disaster_management`.
3. Right-click that database > Query Tool. Open `schema.sql` (folder icon), press Run (F5). This creates the tables and sample data.
4. In this folder, copy `.env.example` to `.env` and set `DB_PASSWORD` to your PostgreSQL password and `ADMIN_PASSWORD` to a password for staff login.
5. In a terminal inside this folder:
   ```
   npm install
   npm start
   ```
   You should see "Connected to PostgreSQL".
6. Open http://localhost:3000

## How it works
- Public visitors can view incidents and shelters and report an incident.
- Staff log in (button at top right) to add, edit and delete everything, and to see volunteers, supplies and the activity log. Volunteer phone numbers are only returned to logged-in staff.
- `public/index.html` is the front end. `server.js` is the REST API (`/api/incidents`, `/api/shelters`, `/api/volunteers`, `/api/resources`). `schema.sql` defines the tables, constraints and sample data.
- All SQL uses parameters ($1, $2...) so user input cannot inject SQL.

## Before real use
Put the site behind HTTPS, use a strong ADMIN_PASSWORD, and replace the single shared password with per-user accounts.
