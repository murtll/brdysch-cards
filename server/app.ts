import cookie from "@fastify/cookie";
import Fastify from "fastify";
import type { FastifyInstance, FastifyRequest } from "fastify";
import { TypeBoxValidatorCompiler, type TypeBoxTypeProvider } from "@fastify/type-provider-typebox";
import type { ApiErrorCode } from "../shared/types";
import { applyMigrations } from "./db/index";
import { config } from "./lib/config";
import { ApiError } from "./lib/errors";
import { authRoutes } from "./routes/auth";
import { deckRoutes } from "./routes/decks";
import { internalRoutes } from "./routes/internal";

const JSON_BODY_LIMIT = 8 * 1024 * 1024;

function csrfGuard(request: FastifyRequest): void {
  if (request.url.startsWith("/internal/")) return;
  if (request.method === "GET" || request.method === "HEAD" || request.method === "OPTIONS") return;

  const origin = request.headers.origin;
  if (origin !== undefined) {
    const host = request.headers.host;
    const allowed = host === undefined ? [] : [`http://${host}`, `https://${host}`];
    if (!allowed.includes(origin)) throw new ApiError("forbidden", "Cross-origin request rejected");
  }

  const contentLength = Number(request.headers["content-length"] ?? 0);
  const hasBody = contentLength > 0 || request.headers["transfer-encoding"] !== undefined;
  if (!hasBody) return;

  const contentType = (request.headers["content-type"] ?? "").toLowerCase();
  if (!contentType.startsWith("application/json")) {
    throw new ApiError("unsupported_media_type", "Expected a JSON body");
  }
}

export async function buildApp(): Promise<FastifyInstance> {
  await applyMigrations();

  const app = Fastify({
    logger: config.nodeEnv === "test" ? false : { level: "info" },
    bodyLimit: JSON_BODY_LIMIT,
  })
    .withTypeProvider<TypeBoxTypeProvider>()
    .setValidatorCompiler(TypeBoxValidatorCompiler);

  app.setErrorHandler((error, request, reply) => {
    if (error instanceof ApiError) {
      return reply.code(error.status).send({ error: { code: error.code, message: error.message } });
    }
    const candidate = error as { statusCode?: unknown; message?: string };
    const status = typeof candidate.statusCode === "number" ? candidate.statusCode : 500;
    const message = error instanceof Error ? error.message : "Request failed";
    if (status < 500) {
      const code: ApiErrorCode = status === 415 ? "unsupported_media_type" : "validation_error";
      return reply.code(status).send({ error: { code, message } });
    }
    request.log.error(error);
    return reply.code(500).send({ error: { code: "internal_error", message: "Something went wrong" } });
  });

  await app.register(cookie);
  app.addHook("onRequest", async (request) => csrfGuard(request));

  app.get("/api/health", async () => ({ ok: true }));

  await app.register(
    async (api) => {
      await api.register(authRoutes);
      await api.register(deckRoutes);
    },
    { prefix: "/api" },
  );

  await app.register(internalRoutes);

  return app;
}
