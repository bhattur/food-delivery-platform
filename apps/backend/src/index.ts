import cors from "cors";
import express from "express";
import http from "node:http";
import { v4 as uuidv4 } from "uuid";
import { z } from "zod";

import {
  type AuthenticatedRequest,
  getUserById,
  hashPassword,
  requireAuth,
  requireRole,
  signToken,
  verifyPassword
} from "./auth.js";
import { config } from "./config.js";
import { initializeDatabase, pool } from "./db.js";
import {
  captureProviderPayment,
  createProviderPayment,
  refundProviderPayment
} from "./payments.js";
import {
  getLatestLocation,
  initializeRealtime,
  publishOrderEvent,
  setLatestLocation
} from "./realtime.js";

const demoTrackingTimers = new Map<string, NodeJS.Timeout>();
const demoTrackingRoute = [
  { lat: 12.9722, lng: 77.5929 },
  { lat: 12.9720, lng: 77.5934 },
  { lat: 12.9718, lng: 77.5938 },
  { lat: 12.9717, lng: 77.5941 },
  { lat: 12.9716, lng: 77.5944 },
  { lat: 12.9716, lng: 77.5946 }
];

async function startDemoTracking(orderId: string) {
  const existing = demoTrackingTimers.get(orderId);
  if (existing) {
    clearInterval(existing);
  }

  let step = 0;

  await pool.query("UPDATE orders SET status = 'on_the_way' WHERE id = $1", [orderId]);
  await setLatestLocation(orderId, demoTrackingRoute[0].lat, demoTrackingRoute[0].lng);
  await publishOrderEvent(orderId, {
    type: "status_update",
    status: "on_the_way",
    tracking: demoTrackingRoute[0]
  });

  const timer = setInterval(async () => {
    step += 1;

    if (step >= demoTrackingRoute.length) {
      clearInterval(timer);
      demoTrackingTimers.delete(orderId);
      await pool.query("UPDATE orders SET status = 'delivered' WHERE id = $1", [orderId]);
      await publishOrderEvent(orderId, {
        type: "status_update",
        status: "delivered"
      });
      return;
    }

    const point = demoTrackingRoute[step];
    await setLatestLocation(orderId, point.lat, point.lng);
    await publishOrderEvent(orderId, {
      type: "location_update",
      status: "on_the_way",
      lat: point.lat,
      lng: point.lng
    });
  }, 4000);

  demoTrackingTimers.set(orderId, timer);
}

const app = express();
const server = http.createServer(app);

app.use(cors());
app.use(express.json());

app.get("/health", async (_req, res) => {
  const db = await pool.query("SELECT NOW() AS now");
  res.json({
    status: "ok",
    service: "food-delivery-backend",
    database: "connected",
    timestamp: db.rows[0].now
  });
});

const signupSchema = z.object({
  fullName: z.string().min(2),
  email: z.string().email(),
  phone: z.string().min(8),
  password: z.string().min(8),
  role: z.enum(["customer", "restaurant", "delivery_partner"]).default("customer")
});

app.post("/api/v1/auth/signup", async (req, res) => {
  const parsed = signupSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ message: "Invalid signup payload", errors: parsed.error.flatten() });
    return;
  }

  const passwordHash = await hashPassword(parsed.data.password);

  try {
    const result = await pool.query(
      `INSERT INTO users (role, full_name, email, phone, password_hash)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, role, full_name`,
      [
        parsed.data.role,
        parsed.data.fullName,
        parsed.data.email,
        parsed.data.phone,
        passwordHash
      ]
    );

    const user = {
      id: result.rows[0].id,
      role: result.rows[0].role,
      fullName: result.rows[0].full_name
    };

    res.status(201).json({ accessToken: signToken(user), user });
  } catch (error) {
    res.status(409).json({ message: "User already exists", detail: String(error) });
  }
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8)
});

app.post("/api/v1/auth/login", async (req, res) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ message: "Invalid login payload", errors: parsed.error.flatten() });
    return;
  }

  const result = await pool.query(
    "SELECT id, role, full_name, password_hash FROM users WHERE email = $1",
    [parsed.data.email]
  );

  const user = result.rows[0];
  if (!user || !(await verifyPassword(parsed.data.password, user.password_hash))) {
    res.status(401).json({ message: "Invalid credentials" });
    return;
  }

  const payload = {
    id: user.id,
    role: user.role,
    fullName: user.full_name
  };

  res.json({
    accessToken: signToken(payload),
    user: payload
  });
});

app.get("/api/v1/auth/me", requireAuth, async (req: AuthenticatedRequest, res) => {
  const user = await getUserById(req.user!.id);
  res.json({ data: user });
});

app.get("/api/v1/restaurants", async (_req, res) => {
  const result = await pool.query(
    `SELECT id, name, cuisine, description, delivery_time, delivery_fee, rating, image_url, is_open
     FROM restaurants
     ORDER BY rating DESC, name ASC`
  );
  res.json({ data: result.rows });
});

app.get("/api/v1/restaurants/:id", async (req, res) => {
  const restaurant = await pool.query(
    `SELECT id, name, cuisine, description, delivery_time, delivery_fee, rating, image_url, is_open
     FROM restaurants WHERE id = $1`,
    [req.params.id]
  );

  if (restaurant.rowCount === 0) {
    res.status(404).json({ message: "Restaurant not found" });
    return;
  }

  const menu = await pool.query(
    `SELECT id, restaurant_id, name, description, category, price, is_veg, is_available
     FROM menu_items
     WHERE restaurant_id = $1
     ORDER BY category, name`,
    [req.params.id]
  );

  res.json({ data: { ...restaurant.rows[0], menu: menu.rows } });
});

app.get("/api/v1/menu", async (req, res) => {
  const restaurantId = req.query.restaurantId as string | undefined;
  const result = restaurantId
    ? await pool.query(
        `SELECT id, restaurant_id, name, description, category, price, is_veg, is_available
         FROM menu_items WHERE restaurant_id = $1 ORDER BY name`,
        [restaurantId]
      )
    : await pool.query(
        `SELECT id, restaurant_id, name, description, category, price, is_veg, is_available
         FROM menu_items ORDER BY name`
      );

  res.json({ data: result.rows });
});

const addressSchema = z.object({
  label: z.string().min(1),
  line1: z.string().min(5),
  city: z.string().min(2),
  state: z.string().min(2),
  postalCode: z.string().min(4),
  country: z.string().length(2),
  lat: z.number().optional(),
  lng: z.number().optional()
});

app.get("/api/v1/addresses", requireAuth, async (req: AuthenticatedRequest, res) => {
  const result = await pool.query(
    `SELECT id, label, line1, city, state, postal_code, country, lat, lng
     FROM addresses WHERE user_id = $1 ORDER BY label`,
    [req.user!.id]
  );
  res.json({ data: result.rows });
});

app.post("/api/v1/addresses", requireAuth, async (req: AuthenticatedRequest, res) => {
  const parsed = addressSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ message: "Invalid address payload", errors: parsed.error.flatten() });
    return;
  }

  const result = await pool.query(
    `INSERT INTO addresses (user_id, label, line1, city, state, postal_code, country, lat, lng)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
     RETURNING id, label, line1, city, state, postal_code, country, lat, lng`,
    [
      req.user!.id,
      parsed.data.label,
      parsed.data.line1,
      parsed.data.city,
      parsed.data.state,
      parsed.data.postalCode,
      parsed.data.country,
      parsed.data.lat ?? null,
      parsed.data.lng ?? null
    ]
  );

  res.status(201).json({ data: result.rows[0] });
});

const createOrderSchema = z.object({
  restaurantId: z.string().uuid(),
  addressId: z.string().uuid(),
  items: z.array(
    z.object({
      menuItemId: z.string().uuid(),
      quantity: z.number().int().positive()
    })
  ),
  paymentProvider: z.enum(["stripe", "razorpay", "apple_pay", "sandbox"]).default("sandbox")
});

app.post("/api/v1/orders", requireAuth, async (req: AuthenticatedRequest, res) => {
  const parsed = createOrderSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ message: "Invalid order payload", errors: parsed.error.flatten() });
    return;
  }

  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    const address = await client.query(
      "SELECT id FROM addresses WHERE id = $1 AND user_id = $2",
      [parsed.data.addressId, req.user!.id]
    );
    if (address.rowCount === 0) {
      await client.query("ROLLBACK");
      res.status(404).json({ message: "Address not found" });
      return;
    }

    const menuIds = parsed.data.items.map((item) => item.menuItemId);
    const menuResult = await client.query(
      `SELECT id, name, price, restaurant_id
       FROM menu_items WHERE id = ANY($1::uuid[])`,
      [menuIds]
    );

    if (menuResult.rowCount !== parsed.data.items.length) {
      await client.query("ROLLBACK");
      res.status(400).json({ message: "One or more menu items were not found" });
      return;
    }

    const mismatchedRestaurant = menuResult.rows.some(
      (item: { restaurant_id: string }) => item.restaurant_id !== parsed.data.restaurantId
    );
    if (mismatchedRestaurant) {
      await client.query("ROLLBACK");
      res.status(400).json({ message: "Menu items must belong to the selected restaurant" });
      return;
    }

    const subtotal = parsed.data.items.reduce((sum: number, item) => {
      const menuItem = menuResult.rows.find(
        (row: { id: string; price: number }) => row.id === item.menuItemId
      );
      return sum + Number(menuItem!.price) * item.quantity;
    }, 0);

    const deliveryFee = 39;
    const total = subtotal + deliveryFee;
    const providerPayment = await createProviderPayment(
      parsed.data.paymentProvider,
      total,
      "INR"
    );

    const assignment = await pool.query(
      `SELECT dp.user_id FROM delivery_partners dp
       WHERE dp.is_online = true
       ORDER BY dp.created_at ASC
       LIMIT 1`
    );

    const orderInsert = await client.query(
      `INSERT INTO orders (order_number, customer_id, restaurant_id, delivery_partner_id, address_id, status, payment_status, subtotal, delivery_fee, total)
       VALUES ($1, $2, $3, $4, $5, 'pending', 'pending', $6, $7, $8)
       RETURNING id, order_number, status, payment_status, subtotal, delivery_fee, total, created_at`,
      [
        `FD-${Date.now()}`,
        req.user!.id,
        parsed.data.restaurantId,
        assignment.rows[0]?.user_id ?? null,
        parsed.data.addressId,
        subtotal,
        deliveryFee,
        total
      ]
    );

    for (const item of parsed.data.items) {
      const menuItem = menuResult.rows.find(
        (row: { id: string; name: string; price: number }) => row.id === item.menuItemId
      )!;
      await client.query(
        `INSERT INTO order_items (order_id, menu_item_id, item_name, quantity, unit_price, line_total)
         VALUES ($1, $2, $3, $4, $5, $6)`,
        [
          orderInsert.rows[0].id,
          item.menuItemId,
          menuItem.name,
          item.quantity,
          menuItem.price,
          Number(menuItem.price) * item.quantity
        ]
      );
    }

    await client.query(
      `INSERT INTO payments (order_id, provider, provider_ref, status, amount, client_payload)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        orderInsert.rows[0].id,
        parsed.data.paymentProvider,
        providerPayment.providerRef,
        providerPayment.status,
        total,
        JSON.stringify(providerPayment.clientPayload)
      ]
    );

    await client.query("COMMIT");

    await publishOrderEvent(orderInsert.rows[0].id, {
      type: "order_created",
      status: orderInsert.rows[0].status,
      paymentStatus: orderInsert.rows[0].payment_status
    });

    res.status(201).json({
      data: {
        ...orderInsert.rows[0],
        payment: providerPayment.clientPayload
      }
    });
  } catch (error) {
    await client.query("ROLLBACK");
    res.status(500).json({ message: "Failed to create order", detail: String(error) });
  } finally {
    client.release();
  }
});

app.get("/api/v1/orders", requireAuth, async (req: AuthenticatedRequest, res) => {
  const result = await pool.query(
    `SELECT o.id, o.order_number, o.status, o.payment_status, o.subtotal, o.delivery_fee, o.total, o.created_at,
            r.name AS restaurant_name
     FROM orders o
     JOIN restaurants r ON r.id = o.restaurant_id
     WHERE o.customer_id = $1
     ORDER BY o.created_at DESC`,
    [req.user!.id]
  );
  res.json({ data: result.rows });
});

app.get("/api/v1/orders/:id", requireAuth, async (req: AuthenticatedRequest, res) => {
  const order = await pool.query(
    `SELECT o.id, o.order_number, o.status, o.payment_status, o.subtotal, o.delivery_fee, o.total, o.created_at,
            o.delivery_partner_id, r.name AS restaurant_name, a.lat AS destination_lat, a.lng AS destination_lng
     FROM orders o
     JOIN restaurants r ON r.id = o.restaurant_id
     LEFT JOIN addresses a ON a.id = o.address_id
     WHERE o.id = $1 AND o.customer_id = $2`,
    [req.params.id, req.user!.id]
  );

  if (order.rowCount === 0) {
    res.status(404).json({ message: "Order not found" });
    return;
  }

  const items = await pool.query(
    "SELECT item_name, quantity, unit_price, line_total FROM order_items WHERE order_id = $1",
    [req.params.id]
  );

  const payment = await pool.query(
    "SELECT provider, provider_ref, status, amount, currency, client_payload FROM payments WHERE order_id = $1",
    [req.params.id]
  );

  const tracking = await getLatestLocation(String(req.params.id));

  res.json({
    data: {
      ...order.rows[0],
      items: items.rows,
      payment: payment.rows[0] ?? null,
      tracking
    }
  });
});

app.post("/api/v1/payments/:orderId/capture", requireAuth, async (req: AuthenticatedRequest, res) => {
  const paymentResult = await pool.query(
    `SELECT p.provider, p.provider_ref
     FROM payments p
     JOIN orders o ON o.id = p.order_id
     WHERE p.order_id = $1 AND o.customer_id = $2`,
    [req.params.orderId, req.user!.id]
  );

  if (paymentResult.rowCount === 0) {
    res.status(404).json({ message: "Payment not found" });
    return;
  }

  const provider = paymentResult.rows[0].provider as string;
  const providerRef = paymentResult.rows[0].provider_ref as string;
  const capture = await captureProviderPayment(provider, providerRef);

  const payment = await pool.query(
    `UPDATE payments
     SET status = $2, updated_at = NOW()
     WHERE order_id = $1
     RETURNING order_id, provider, provider_ref, status, amount, currency`,
    [req.params.orderId, capture.status]
  );

  await pool.query(
    "UPDATE orders SET payment_status = 'paid', status = 'accepted' WHERE id = $1",
    [req.params.orderId]
  );

  await publishOrderEvent(String(req.params.orderId), {
    type: "payment_captured",
    status: "accepted",
    paymentStatus: "paid"
  });

  await startDemoTracking(String(req.params.orderId));

  res.json({ data: payment.rows[0] });
});

app.post("/api/v1/payments/:orderId/refund", requireAuth, async (req: AuthenticatedRequest, res) => {
  const paymentResult = await pool.query(
    `SELECT p.provider, p.provider_ref
     FROM payments p
     JOIN orders o ON o.id = p.order_id
     WHERE p.order_id = $1 AND o.customer_id = $2`,
    [req.params.orderId, req.user!.id]
  );

  if (paymentResult.rowCount === 0) {
    res.status(404).json({ message: "Payment not found" });
    return;
  }

  const provider = paymentResult.rows[0].provider as string;
  const providerRef = paymentResult.rows[0].provider_ref as string;
  const refund = await refundProviderPayment(provider, providerRef);

  const payment = await pool.query(
    `UPDATE payments
     SET status = $2, provider_ref = $3, updated_at = NOW()
     WHERE order_id = $1
     RETURNING order_id, provider, provider_ref, status, amount, currency`,
    [req.params.orderId, refund.status, refund.providerRef]
  );

  await pool.query(
    "UPDATE orders SET payment_status = 'refunded', status = 'cancelled' WHERE id = $1",
    [req.params.orderId]
  );

  await publishOrderEvent(String(req.params.orderId), {
    type: "payment_refunded",
    status: "cancelled",
    paymentStatus: "refunded"
  });

  res.json({ data: payment.rows[0] });
});

app.post(
  "/api/v1/delivery/location",
  requireAuth,
  requireRole(["delivery_partner"]),
  async (req: AuthenticatedRequest, res) => {
    const schema = z.object({
      orderId: z.string().uuid(),
      lat: z.number(),
      lng: z.number()
    });

    const parsed = schema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ message: "Invalid tracking payload", errors: parsed.error.flatten() });
      return;
    }

    await setLatestLocation(parsed.data.orderId, parsed.data.lat, parsed.data.lng);
    await publishOrderEvent(parsed.data.orderId, {
      type: "location_update",
      lat: parsed.data.lat,
      lng: parsed.data.lng
    });

    res.json({ ok: true });
  }
);

app.get("/api/v1/delivery/jobs", requireAuth, requireRole(["delivery_partner"]), async (req: AuthenticatedRequest, res) => {
  const result = await pool.query(
    `SELECT o.id, o.order_number, o.status, o.total, r.name AS restaurant_name
     FROM orders o
     JOIN restaurants r ON r.id = o.restaurant_id
     WHERE o.delivery_partner_id = $1
     ORDER BY o.created_at DESC`,
    [req.user!.id]
  );
  res.json({ data: result.rows });
});

app.get(
  "/api/v1/admin/dashboard",
  requireAuth,
  requireRole(["admin", "restaurant"]),
  async (_req, res) => {
    const [users, restaurants, orders, revenue, partners] = await Promise.all([
      pool.query("SELECT COUNT(*)::int AS count FROM users"),
      pool.query("SELECT COUNT(*)::int AS count FROM restaurants"),
      pool.query("SELECT COUNT(*)::int AS count FROM orders"),
      pool.query("SELECT COALESCE(SUM(total), 0)::int AS total FROM orders"),
      pool.query("SELECT COUNT(*)::int AS count FROM delivery_partners WHERE is_online = true")
    ]);

    const [recentOrders, restaurantRows, partnerRows] = await Promise.all([
      pool.query(
        `SELECT o.id, o.order_number, o.status, o.total, r.name AS restaurant_name, u.full_name AS customer_name
         FROM orders o
         JOIN restaurants r ON r.id = o.restaurant_id
         JOIN users u ON u.id = o.customer_id
         ORDER BY o.created_at DESC
         LIMIT 10`
      ),
      pool.query(
        `SELECT id, name, cuisine, rating, delivery_time, is_open
         FROM restaurants
         ORDER BY rating DESC`
      ),
      pool.query(
        `SELECT u.full_name, dp.vehicle_type, dp.is_online
         FROM delivery_partners dp
         JOIN users u ON u.id = dp.user_id
         ORDER BY u.full_name ASC`
      )
    ]);

    res.json({
      data: {
        activeUsers: users.rows[0].count,
        activeRestaurants: restaurants.rows[0].count,
        onlinePartners: partners.rows[0].count,
        todaysOrders: orders.rows[0].count,
        grossRevenue: revenue.rows[0].total,
        avgDeliveryTime: 28
      },
      recentOrders: recentOrders.rows,
      featuredRestaurants: restaurantRows.rows,
      partners: partnerRows.rows
    });
  }
);

app.get("/api/v1/admin/orders", requireAuth, requireRole(["admin"]), async (_req, res) => {
  const result = await pool.query(
    `SELECT o.id, o.order_number, o.status, o.payment_status, o.total, r.name AS restaurant_name, u.full_name AS customer_name
     FROM orders o
     JOIN restaurants r ON r.id = o.restaurant_id
     JOIN users u ON u.id = o.customer_id
     ORDER BY o.created_at DESC`
  );
  res.json({ data: result.rows });
});

app.get("/api/v1/admin/restaurants", requireAuth, requireRole(["admin"]), async (_req, res) => {
  const result = await pool.query(
    `SELECT id, name, cuisine, rating, delivery_time, is_open
     FROM restaurants
     ORDER BY name ASC`
  );
  res.json({ data: result.rows });
});

app.use((_req, res) => {
  res.status(404).json({ message: "Route not found" });
});

async function start() {
  for (let attempt = 1; attempt <= 15; attempt += 1) {
    try {
      await initializeDatabase();
      await initializeRealtime(server);
      server.listen(config.port, () => {
        console.log(`Food delivery backend listening on http://localhost:${config.port}`);
      });
      return;
    } catch (error) {
      console.error(`Startup attempt ${attempt} failed`, error);
      await new Promise((resolve) => setTimeout(resolve, 2000));
    }
  }

  process.exit(1);
}

start().catch((error) => {
  console.error("Fatal startup error", error);
  process.exit(1);
});
