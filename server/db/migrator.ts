import { readdir, readFile } from "node:fs/promises";
import { join } from "node:path";
import { fileURLToPath } from "node:url";
import { CompiledQuery, sql, type Kysely } from "kysely";
import type { Database } from "./schema";

const MIGRATIONS_DIR = fileURLToPath(new URL("./migrations", import.meta.url));
const MIGRATION_FILE_RE = /^(\d{4}_[a-z0-9_]+)\.sql$/;
const MIGRATION_LOCK_KEY = 4_820_731_903;

export interface SqlMigration {
  name: string;
  sql: string;
}

export class SqlFileMigrationProvider {
  constructor(private readonly folder: string = MIGRATIONS_DIR) {}

  async getMigrations(): Promise<SqlMigration[]> {
    const files = (await readdir(this.folder)).filter((name) => MIGRATION_FILE_RE.test(name)).sort();
    const migrations: SqlMigration[] = [];
    for (const file of files) {
      const name = MIGRATION_FILE_RE.exec(file)?.[1];
      if (!name) continue;
      migrations.push({ name, sql: await readFile(join(this.folder, file), "utf8") });
    }
    return migrations;
  }
}

async function ensureBookkeepingTables(executor: Kysely<Database>): Promise<void> {
  await executor.executeQuery(
    CompiledQuery.raw(
      `CREATE TABLE IF NOT EXISTS kysely_migration (
         name varchar(255) NOT NULL PRIMARY KEY,
         timestamp varchar(255) NOT NULL
       );
       CREATE TABLE IF NOT EXISTS kysely_migration_lock (
         id varchar(255) NOT NULL PRIMARY KEY,
         is_locked integer NOT NULL DEFAULT 0
       );`,
    ),
  );
}

async function appliedNames(executor: Kysely<Database>): Promise<Set<string>> {
  const rows = await sql<{ name: string }>`SELECT name FROM kysely_migration ORDER BY name`.execute(executor);
  return new Set(rows.rows.map((row) => row.name));
}

export interface MigrateOutcome {
  applied: string[];
  error?: unknown;
}

async function runPending(executor: Kysely<Database>): Promise<MigrateOutcome> {
  await ensureBookkeepingTables(executor);
  const applied = await appliedNames(executor);
  const migrations = await new SqlFileMigrationProvider().getMigrations();
  const done: string[] = [];
  for (const migration of migrations) {
    if (applied.has(migration.name)) continue;
    await executor.transaction().execute(async (trx) => {
      await trx.executeQuery(CompiledQuery.raw(migration.sql));
      await sql`
        INSERT INTO kysely_migration (name, timestamp)
        VALUES (${migration.name}, ${new Date().toISOString()})
      `.execute(trx);
    });
    done.push(migration.name);
  }
  return { applied: done };
}

export async function migrateToLatest(executor: Kysely<Database>): Promise<MigrateOutcome> {
  try {
    return await executor.connection().execute(async (conn) => {
      await sql`SELECT pg_advisory_lock(${sql.lit(MIGRATION_LOCK_KEY)})`.execute(conn);
      try {
        return await runPending(conn);
      } finally {
        await sql`SELECT pg_advisory_unlock(${sql.lit(MIGRATION_LOCK_KEY)})`.execute(conn).catch(() => undefined);
      }
    });
  } catch (error) {
    return { applied: [], error };
  }
}

export async function applyMigrations(executor?: Kysely<Database>): Promise<void> {
  const target = executor ?? (await import("./connection")).db;
  const outcome = await migrateToLatest(target);
  if (outcome.error) throw outcome.error;
}
