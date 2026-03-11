import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import type { NextFunction, Request, Response } from "express";

import { config } from "./config.js";
import { pool } from "./db.js";

export type AuthenticatedRequest = Request & {
  user?: {
    id: string;
    role: string;
    fullName: string;
  };
};

export async function hashPassword(password: string) {
  return bcrypt.hash(password, 10);
}

export async function verifyPassword(password: string, hash: string) {
  return bcrypt.compare(password, hash);
}

export function signToken(user: { id: string; role: string; fullName: string }) {
  return jwt.sign(user, config.jwtSecret, {
    expiresIn: config.jwtExpiresIn as jwt.SignOptions["expiresIn"]
  });
}

export function requireAuth(req: AuthenticatedRequest, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith("Bearer ")) {
    res.status(401).json({ message: "Missing bearer token" });
    return;
  }

  try {
    const payload = jwt.verify(authHeader.slice(7), config.jwtSecret) as {
      id: string;
      role: string;
      fullName: string;
    };
    req.user = payload;
    next();
  } catch {
    res.status(401).json({ message: "Invalid token" });
  }
}

export function requireRole(roles: string[]) {
  return (req: AuthenticatedRequest, res: Response, next: NextFunction) => {
    if (!req.user || !roles.includes(req.user.role)) {
      res.status(403).json({ message: "Forbidden" });
      return;
    }
    next();
  };
}

export async function getUserById(id: string) {
  const result = await pool.query(
    "SELECT id, role, full_name, email, phone, status FROM users WHERE id = $1",
    [id]
  );
  return result.rows[0] ?? null;
}
