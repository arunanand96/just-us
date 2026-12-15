import { Pool } from '@neondatabase/serverless';

const globalForDb = globalThis as unknown as { neonPool?: Pool };

if (!process.env.DATABASE_URL) {
  throw new Error('DATABASE_URL is not configured.');
}

export const db = globalForDb.neonPool ?? new Pool({
  connectionString: process.env.DATABASE_URL,
  max: 5,
});

if (process.env.NODE_ENV !== 'production') globalForDb.neonPool = db;
