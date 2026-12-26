import type { FastifyReply, FastifyRequest } from "fastify";
import type { UserPublic } from "../../shared/types";
import { config } from "../lib/config";
import { ApiError } from "../lib/errors";
import { resolveIdSession, type IdUser } from "./idClient";

export function bearerTokenFromRequest(request: FastifyRequest): string | null {
  const auth = request.headers.authorization;
  if (typeof auth === "string") {
    const match = /^Bearer\s+(.+)$/i.exec(auth.trim());
    if (match?.[1]) return match[1].trim();
  }
  const tokenHeader = request.headers["x-session-token"];
  return typeof tokenHeader === "string" && tokenHeader.trim() !== "" ? tokenHeader.trim() : null;
}

export function toPublicUser(idUser: IdUser): UserPublic {
  return {
    id: idUser.id,
    email: idUser.email,
    name: idUser.name,
    avatarUrl: idUser.avatarUrl ? `${config.idPublicUrl}${idUser.avatarUrl}` : null,
    theme: idUser.theme,
    createdAt: idUser.createdAt,
  };
}

export async function requireUser(request: FastifyRequest, reply?: FastifyReply): Promise<UserPublic> {
  const bearerToken = bearerTokenFromRequest(request);
  const resolved = await resolveIdSession({
    bearerToken,
    cookieHeader: bearerToken ? undefined : request.headers.cookie,
  });
  if (!resolved) throw new ApiError("unauthenticated");
  if (!bearerToken && resolved.setCookie && reply) {
    reply.header("set-cookie", resolved.setCookie);
  }
  return toPublicUser(resolved.user);
}

export function requireInternalAccess(request: FastifyRequest): void {
  const expected = config.internalServiceToken;
  if (expected === "") return;
  const actual = request.headers["x-internal-token"];
  if (typeof actual !== "string" || actual !== expected) {
    throw new ApiError("forbidden", "Invalid internal service token");
  }
}
