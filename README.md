# just us.

A private, two-person relationship space built with Next.js and deployed on Vercel. Data lives in Neon Postgres; private media is intended for Vercel Blob.

## Included
- Two-account invite-only setup and sign-in (bcrypt password hashing; signed, httpOnly sessions)
- Shared moments, songs, mood check-ins, hugs / thinking-of-you notifications, memories, bucket list, and future-home ideas
- Sharjah and India clocks
- Couple-scoped data access and server-side validation

## Vercel setup
1. Import `arunanand96/just-us` into the existing Vercel project.
2. Provision a Neon Postgres database from Vercel Marketplace and attach it to the project.
3. Confirm `DATABASE_URL` and `BLOB_READ_WRITE_TOKEN` are attached to the project. Add `SESSION_SECRET` as a random secret of at least 32 characters.
4. Apply `db/schema.sql` to the Neon database.
5. Deploy and open the app. The first account creates the shared space and receives an invite code for the second account.

The app fails closed when database or session configuration is missing. Do not enter private content until HTTPS and database backups are configured.

## Product boundaries
Thinking-of-you and hug alerts currently use in-app polling plus a short chime while the app is open. Background push notifications are not configured. Memory photos and home-board images currently accept URLs; voice notes are stored in a private Vercel Blob store.
