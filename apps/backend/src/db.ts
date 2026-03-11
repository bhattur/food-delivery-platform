import { Pool } from "pg";
import bcrypt from "bcryptjs";

import { config } from "./config.js";

export const pool = new Pool({
  connectionString: config.databaseUrl
});

const schemaSql = `
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  role VARCHAR(32) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(20) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  status VARCHAR(32) NOT NULL DEFAULT 'active',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS delivery_partners (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  vehicle_type VARCHAR(40) NOT NULL,
  is_online BOOLEAN NOT NULL DEFAULT false,
  current_lat NUMERIC(9, 6),
  current_lng NUMERIC(9, 6),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS restaurants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_user_id UUID REFERENCES users(id),
  name VARCHAR(160) NOT NULL,
  cuisine VARCHAR(80) NOT NULL,
  description TEXT,
  delivery_time VARCHAR(40) NOT NULL,
  delivery_fee INT NOT NULL DEFAULT 0,
  rating NUMERIC(3, 2) NOT NULL DEFAULT 0,
  image_url TEXT,
  is_open BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS menu_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
  name VARCHAR(160) NOT NULL,
  description TEXT,
  category VARCHAR(80) NOT NULL,
  price INT NOT NULL,
  is_veg BOOLEAN NOT NULL DEFAULT false,
  is_available BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS addresses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  label VARCHAR(60) NOT NULL,
  line1 VARCHAR(255) NOT NULL,
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100) NOT NULL,
  postal_code VARCHAR(20) NOT NULL,
  country VARCHAR(2) NOT NULL,
  lat NUMERIC(9, 6),
  lng NUMERIC(9, 6)
);

CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_number VARCHAR(30) UNIQUE NOT NULL,
  customer_id UUID NOT NULL REFERENCES users(id),
  restaurant_id UUID NOT NULL REFERENCES restaurants(id),
  delivery_partner_id UUID REFERENCES users(id),
  address_id UUID REFERENCES addresses(id),
  status VARCHAR(40) NOT NULL,
  payment_status VARCHAR(40) NOT NULL,
  subtotal INT NOT NULL,
  delivery_fee INT NOT NULL,
  total INT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id UUID REFERENCES menu_items(id),
  item_name VARCHAR(160) NOT NULL,
  quantity INT NOT NULL,
  unit_price INT NOT NULL,
  line_total INT NOT NULL
);

CREATE TABLE IF NOT EXISTS payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
  provider VARCHAR(40) NOT NULL,
  provider_ref VARCHAR(255) NOT NULL,
  status VARCHAR(40) NOT NULL,
  amount INT NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type VARCHAR(60) NOT NULL,
  title VARCHAR(160) NOT NULL,
  body TEXT NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE orders ADD COLUMN IF NOT EXISTS delivery_partner_id UUID REFERENCES users(id);
ALTER TABLE payments ADD COLUMN IF NOT EXISTS client_payload JSONB;
`;

export async function initializeDatabase() {
  const client = await pool.connect();

  try {
    await client.query(schemaSql);

    const userCount = await client.query("SELECT COUNT(*)::int AS count FROM users");
    if (userCount.rows[0].count > 0) {
      return;
    }

    await client.query("BEGIN");

    const demoPasswordHash = await bcrypt.hash("Password@123", 10);

    const owner = await client.query(
      `INSERT INTO users (role, full_name, email, phone, password_hash)
       VALUES ('restaurant', 'Restaurant Owner', 'owner@foodflow.test', '+910000000001', $1)
       RETURNING id`
      ,
      [demoPasswordHash]
    );

    const customer = await client.query(
      `INSERT INTO users (role, full_name, email, phone, password_hash)
       VALUES ('customer', 'Demo Customer', 'customer@foodflow.test', '+910000000002', $1)
       RETURNING id`
      ,
      [demoPasswordHash]
    );

    await client.query(
      `INSERT INTO users (role, full_name, email, phone, password_hash)
       VALUES ('admin', 'Platform Admin', 'admin@foodflow.test', '+910000000003', $1)`,
      [demoPasswordHash]
    );

    const partner = await client.query(
      `INSERT INTO users (role, full_name, email, phone, password_hash)
       VALUES ('delivery_partner', 'Delivery Partner', 'partner@foodflow.test', '+910000000004', $1)
       RETURNING id`,
      [demoPasswordHash]
    );

    const restaurantOne = await client.query(
      `INSERT INTO restaurants (owner_user_id, name, cuisine, description, delivery_time, delivery_fee, rating, image_url, is_open)
       VALUES ($1, 'Bombay Spice Kitchen', 'Indian', 'North Indian comfort food bowls and wraps.', '25-35 min', 39, 4.70, 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4', true)
       RETURNING id`,
      [owner.rows[0].id]
    );

    const restaurantTwo = await client.query(
      `INSERT INTO restaurants (owner_user_id, name, cuisine, description, delivery_time, delivery_fee, rating, image_url, is_open)
       VALUES ($1, 'Napoli Slice Lab', 'Pizza', 'Wood-fired pizza and Italian sides.', '20-30 min', 29, 4.60, 'https://images.unsplash.com/photo-1513104890138-7c749659a591', true)
       RETURNING id`,
      [owner.rows[0].id]
    );

    await client.query(
      `INSERT INTO menu_items (restaurant_id, name, description, category, price, is_veg, is_available)
       VALUES
       ($1, 'Butter Chicken Bowl', 'Creamy tomato gravy with basmati rice.', 'Mains', 349, false, true),
       ($1, 'Paneer Tikka Wrap', 'Paneer, mint chutney and onions.', 'Wraps', 229, true, true),
       ($2, 'Truffle Mushroom Pizza', 'Mushroom cream with mozzarella.', 'Pizza', 499, true, true),
       ($2, 'Garlic Knots', 'Fresh baked knots with garlic butter.', 'Sides', 179, true, true)`,
      [restaurantOne.rows[0].id, restaurantTwo.rows[0].id]
    );

    await client.query(
      `INSERT INTO addresses (user_id, label, line1, city, state, postal_code, country, lat, lng)
       VALUES ($1, 'Home', '123 Residency Road', 'Bengaluru', 'Karnataka', '560001', 'IN', 12.9716, 77.5946)`,
      [customer.rows[0].id]
    );

    await client.query(
      `INSERT INTO delivery_partners (user_id, vehicle_type, is_online, current_lat, current_lng)
       VALUES ($1, 'bike', true, 12.9719, 77.5952)`,
      [partner.rows[0].id]
    );

    await client.query("COMMIT");
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}
