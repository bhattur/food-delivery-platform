import { useEffect, useState } from "react";

type DashboardResponse = {
  data: {
    activeUsers: number;
    activeRestaurants: number;
    onlinePartners: number;
    todaysOrders: number;
    grossRevenue: number;
    avgDeliveryTime: number;
  };
  recentOrders: Array<{
    id: string;
    customerName: string;
    restaurantName: string;
    status: string;
    total: number;
    etaMinutes: number;
  }>;
  featuredRestaurants: Array<{
    id: string;
    name: string;
    cuisine: string;
    rating: number;
    deliveryTime: string;
    isOpen: boolean;
  }>;
  partners: Array<{
    fullName: string;
    vehicleType: string;
    isOnline: boolean;
  }>;
};

type RawDashboardResponse = {
  data: DashboardResponse["data"];
  recentOrders: Array<{
    id: string;
    customer_name?: string;
    customerName?: string;
    restaurant_name?: string;
    restaurantName?: string;
    status: string;
    total: number;
    etaMinutes?: number;
  }>;
  featuredRestaurants: Array<{
    id: string;
    name: string;
    cuisine: string;
    rating: number | string;
    delivery_time?: string;
    deliveryTime?: string;
    is_open?: boolean;
    isOpen?: boolean;
  }>;
  partners: Array<{
    full_name?: string;
    fullName?: string;
    vehicle_type?: string;
    vehicleType?: string;
    is_online?: boolean;
    isOnline?: boolean;
  }>;
};

type LoginResponse = {
  accessToken: string;
  user: {
    id: string;
    role: string;
    fullName: string;
  };
};

const currency = new Intl.NumberFormat("en-IN", {
  style: "currency",
  currency: "INR",
  maximumFractionDigits: 0
});

export default function App() {
  const [dashboard, setDashboard] = useState<DashboardResponse | null>(null);
  const [userName, setUserName] = useState<string>("Loading...");
  const apiBase = `${window.location.protocol}//${window.location.hostname}:4000`;

  useEffect(() => {
    fetch(`${apiBase}/api/v1/auth/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email: "admin@foodflow.test",
        password: "Password@123"
      })
    })
      .then((response) => response.json() as Promise<LoginResponse>)
      .then((login) => {
        setUserName(login.user.fullName);
        return fetch(`${apiBase}/api/v1/admin/dashboard`, {
          headers: {
            Authorization: `Bearer ${login.accessToken}`
          }
        });
      })
      .then((response) => response.json() as Promise<RawDashboardResponse>)
      .then((raw) =>
        setDashboard({
          data: raw.data,
          recentOrders: raw.recentOrders.map((order) => ({
            id: order.id,
            customerName: order.customerName ?? order.customer_name ?? "Customer",
            restaurantName: order.restaurantName ?? order.restaurant_name ?? "Restaurant",
            status: order.status,
            total: Number(order.total),
            etaMinutes: order.etaMinutes ?? 0
          })),
          featuredRestaurants: raw.featuredRestaurants.map((restaurant) => ({
            id: restaurant.id,
            name: restaurant.name,
            cuisine: restaurant.cuisine,
            rating: Number(restaurant.rating),
            deliveryTime: restaurant.deliveryTime ?? restaurant.delivery_time ?? "",
            isOpen: restaurant.isOpen ?? restaurant.is_open ?? false
          })),
          partners: raw.partners.map((partner) => ({
            fullName: partner.fullName ?? partner.full_name ?? "Partner",
            vehicleType: partner.vehicleType ?? partner.vehicle_type ?? "vehicle",
            isOnline: partner.isOnline ?? partner.is_online ?? false
          }))
        })
      )
      .catch((error) => console.error("Failed to load dashboard", error));
  }, [apiBase]);

  return (
    <div className="shell">
      <aside className="sidebar">
        <div className="brand">
          <span className="brand-mark">FD</span>
          <div>
            <strong>FoodFlow</strong>
            <p>Ops Console</p>
          </div>
        </div>
        <nav>
          {["Dashboard", "Orders", "Restaurants", "Partners", "Payments", "Promotions"].map((item) => (
            <a key={item} href="#" className={item === "Dashboard" ? "active" : ""}>
              {item}
            </a>
          ))}
        </nav>
      </aside>
      <main className="content">
        <header className="hero">
          <div>
            <p className="eyebrow">Realtime city operations</p>
            <h1>Delivery performance at a glance</h1>
            <p className="muted">
              Customer, restaurant, and fleet operations dashboard with pricing, dispatch, and order visibility.
            </p>
            <p className="muted">Signed in as {userName}</p>
          </div>
          <button className="primary">Launch Promotion</button>
        </header>

        <section className="stats-grid">
          <StatCard label="Active Users" value={dashboard?.data.activeUsers ?? 0} />
          <StatCard label="Active Restaurants" value={dashboard?.data.activeRestaurants ?? 0} />
          <StatCard label="Online Partners" value={dashboard?.data.onlinePartners ?? 0} />
          <StatCard label="Today's Orders" value={dashboard?.data.todaysOrders ?? 0} />
          <StatCard label="Gross Revenue" value={currency.format(dashboard?.data.grossRevenue ?? 0)} />
          <StatCard label="Avg Delivery Time" value={`${dashboard?.data.avgDeliveryTime ?? 0} min`} />
        </section>

        <section className="panel-grid">
          <div className="panel">
            <div className="panel-head">
              <h2>Live Orders</h2>
              <span>{dashboard?.recentOrders.length ?? 0} active</span>
            </div>
            <div className="list">
              {dashboard?.recentOrders.map((order) => (
                <div key={order.id} className="list-row">
                  <div>
                    <strong>{order.customerName}</strong>
                    <p>{order.restaurantName}</p>
                  </div>
                  <div>
                    <span className={`badge ${order.status}`}>{order.status}</span>
                    <p>{currency.format(order.total)}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="panel">
            <div className="panel-head">
              <h2>Featured Restaurants</h2>
              <span>Marketplace snapshot</span>
            </div>
            <div className="list">
              {dashboard?.featuredRestaurants.map((restaurant) => (
                <div key={restaurant.id} className="list-row">
                  <div>
                    <strong>{restaurant.name}</strong>
                    <p>{restaurant.cuisine}</p>
                  </div>
                  <div>
                    <p>{restaurant.rating.toFixed(1)} rating</p>
                    <span className={restaurant.isOpen ? "open" : "closed"}>
                      {restaurant.isOpen ? "Open" : "Closed"}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="panel">
            <div className="panel-head">
              <h2>Delivery Fleet</h2>
              <span>{dashboard?.partners.length ?? 0} partners</span>
            </div>
            <div className="list">
              {dashboard?.partners.map((partner) => (
                <div key={partner.fullName} className="list-row">
                  <div>
                    <strong>{partner.fullName}</strong>
                    <p>{partner.vehicleType}</p>
                  </div>
                  <div>
                    <span className={partner.isOnline ? "open" : "closed"}>
                      {partner.isOnline ? "Online" : "Offline"}
                    </span>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>
      </main>
    </div>
  );
}

function StatCard({ label, value }: { label: string; value: string | number }) {
  return (
    <article className="stat-card">
      <p>{label}</p>
      <strong>{value}</strong>
    </article>
  );
}
