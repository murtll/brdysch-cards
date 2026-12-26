import type { FastifyInstance } from "fastify";
import { logoutIdSession, updateIdTheme } from "../auth/idClient";
import { bearerTokenFromRequest, requireUser, toPublicUser } from "../auth/session";
import { ThemeBody } from "./schemas";

export async function authRoutes(app: FastifyInstance): Promise<void> {
  app.get("/auth/me", async (request, reply) => ({ user: await requireUser(request, reply) }));

  app.post("/auth/logout", async (request, reply) => {
    const token = bearerTokenFromRequest(request);
    const setCookie = await logoutIdSession({
      bearerToken: token,
      cookieHeader: token ? undefined : request.headers.cookie,
    });
    if (!token && setCookie) reply.header("set-cookie", setCookie);
    return reply.code(204).send();
  });

  app.patch("/account/theme", { schema: { body: ThemeBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { theme } = request.body as { theme: "light" | "dark" };
    const updated = await updateIdTheme(user.id, theme);
    return { user: toPublicUser(updated) };
  });
}
