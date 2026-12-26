import { applyMigrations, closeDb } from "../server/db/index";

await applyMigrations();
await closeDb();
console.log("Migrations applied.");
