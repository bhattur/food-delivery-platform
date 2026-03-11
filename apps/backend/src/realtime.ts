import Redis from "ioredis";
import { Server as SocketIOServer } from "socket.io";

import { config } from "./config.js";

export let io: any = null;
export let redis: any = null;

export async function initializeRealtime(httpServer: Parameters<typeof SocketIOServer>[0]) {
  io = new SocketIOServer(httpServer, {
    cors: {
      origin: "*"
    }
  });

  io.on("connection", (socket: any) => {
    socket.on("join-order", (orderId: string) => {
      socket.join(`order:${orderId}`);
    });
  });

  try {
    redis = new Redis(config.redisUrl, {
      maxRetriesPerRequest: 2
    });
    await redis.ping();
  } catch (error) {
    console.warn("Redis unavailable, realtime persistence will be degraded:", String(error));
    redis = null;
  }
}

export async function publishOrderEvent(orderId: string, payload: Record<string, unknown>) {
  io?.to(`order:${orderId}`).emit("order:update", payload);
  if (redis) {
    await redis.publish(`order:${orderId}`, JSON.stringify(payload));
  }
}

export async function setLatestLocation(orderId: string, lat: number, lng: number) {
  if (!redis) {
    return;
  }

  await redis.hset(`tracking:${orderId}`, {
    lat: String(lat),
    lng: String(lng),
    updatedAt: new Date().toISOString()
  });
}

export async function getLatestLocation(orderId: string) {
  if (!redis) {
    return null;
  }

  const data = await redis.hgetall(`tracking:${orderId}`);
  if (!data.lat || !data.lng) {
    return null;
  }

  return {
    lat: Number(data.lat),
    lng: Number(data.lng),
    updatedAt: data.updatedAt
  };
}
