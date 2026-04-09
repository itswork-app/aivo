import postgres from 'postgres';

// Initialize the Postgres connection using environment variables or defaults
// For local development, this defaults to the indexer's DB
const sql = postgres(
  process.env.DATABASE_URL || 'postgres://aivouser:aivopass@localhost:5432/aivodb'
);

export default sql;
