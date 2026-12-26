import { buildApp } from "./app";
import { closeDb } from "./db/index";
import { config } from "./lib/config";

const app = await buildApp();

async function shutdown(): Promise<void> {
  await app.close();
  await closeDb();
  process.exit(0);
}

process.on("SIGINT", () => void shutdown());
process.on("SIGTERM", () => void shutdown());

await app.listen({ port: config.port, host: "0.0.0.0" });
