import type { BoardRole } from "../../shared/types";
import { config } from "./config";

export interface UserBoardMembership {
  boardId: string;
  role: BoardRole;
  title: string;
}

export async function fetchUserBoardsFromBrdysch(userId: string): Promise<UserBoardMembership[] | null> {
  if (config.boardsServiceUrl === "") return null;
  try {
    const res = await fetch(`${config.boardsServiceUrl}/internal/users/${encodeURIComponent(userId)}/boards`, {
      method: "GET",
      headers: config.internalServiceToken ? { "x-internal-token": config.internalServiceToken } : {},
      signal: AbortSignal.timeout(2500),
    });
    if (!res.ok) return null;
    const body = (await res.json()) as { boards?: UserBoardMembership[] };
    return Array.isArray(body.boards) ? body.boards : null;
  } catch {
    return null;
  }
}
