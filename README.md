# DLCI MEAL System

The monitoring, evaluation, accountability and learning system for the Drylands Learning and Capacity Building Initiative (DLCI). Staff use it to register projects, track activities and achievements against targets, record risks and lessons, plan evaluations, and export project reports to Excel and PDF.

## How it fits together

| Part | What it does |
| --- | --- |
| `public/landing.html` | Public front page, served at `/` |
| `public/login.html` | Sign in, password reset and "Contact administrator" |
| `public/index.html` | The app: all screens, styles and scripts in one file, with no build step |
| `api.js` | Node and Express API. Also serves `public/` and runs the scheduled jobs |
| Supabase | Database, user accounts and file storage |
| KoboToolbox | Source of field data (not connected yet) |
| `meal_schema.sql` | Original database schema. **Out of date**, see below |
| `meal_utils.py` | Optional Python tools for imports and reports. The live system does not use it |

The browser signs in with Supabase and sends that session with each request. The API checks it before answering anything under `/api`, except the Kobo webhook, which has its own secret.

## Run it on your computer

You need Node.js 20 or later.

1. Run `npm install`.
2. Create a file named `.env` in this folder:

   ```
   PORT=3000
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_SERVICE_KEY=your-service-role-key
   KOBO_API_TOKEN=your-kobotoolbox-token
   KOBO_BASE_URL=https://kf.kobotoolbox.org
   API_SECRET=a-long-random-value
   ```

3. Run `npm start` and open `http://localhost:3000`.

**The app always talks to the live API**, even when you run it locally, because the address is set as `API_BASE` in `public/index.html`. Change that line to `http://localhost:3000` to test API changes, and change it back before you commit. Your local API still uses whichever database is in `.env`.

Never commit `.env`. The service key gives full access to the database.

## Deploy

The live system runs on Railway with `npm start`. Set the same variables there, under **Variables**. `ALLOWED_ORIGINS` is optional: a comma-separated list of the web addresses allowed to call the API.

In Supabase, under **Authentication**:

- Add the live address ending in `/login.html` and `/index.html` to the allowed redirect URLs. Password reset and Google sign-in need them.
- Turn off new sign-ups, so that access really is by invitation.
- Set up custom SMTP, or staff will not receive password reset emails.

## Common changes

- **Administrator email:** `ADMIN_EMAIL` and the address in the contact dialog, both in `public/login.html`.
- **Colours and fonts:** the `:root` block at the top of each page, taken from the DLCI Brand Guide.
- **Request limits:** near the top of `api.js`. Currently 600 requests per person and 3,000 per internet address every 15 minutes.
- **Showing anything a user typed:** always pass it through `esc()`, and links through `safeUrl()`, in `public/index.html`. This stops typed text from running as code.

## Scheduled jobs

These run inside `api.js`, in the server's time zone:

- Every day at 02:00: sync Kobo data for active projects that have a form linked.
- Mondays at 08:00: count overdue milestones and write the number to the server log.
- Every three days at 06:00: a small query that keeps a free Supabase project from pausing.

## Kobo webhook

Kobo should send submissions to `/api/kobo/webhook` with a custom HTTP header named `x-kobo-secret`, set to the value of `API_SECRET`. The secret is not accepted in the web address.

## Known gaps

- Every signed-in user can edit and delete. There are no roles yet.
- Deleting a project only marks it as closed, so it stays in the lists.
- A value of 0 can be saved as empty.
- Kobo submissions for the same indicator and month replace each other, and do not update the indicator's overall total. Fix this before connecting Kobo.
- The app has no screen for linking a project to its Kobo form, which the daily sync needs.
- `meal_schema.sql` is missing tables the API uses, including attachments, media links, logframe rows, evaluations and dissemination plans. Do not use it to rebuild the database.
