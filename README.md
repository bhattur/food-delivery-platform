# Food Delivery Platform

Production-oriented monorepo for a food delivery startup platform with:

- `apps/backend`: Node.js + Express API
- `apps/admin`: React admin and restaurant operations dashboard
- `apps/mobile_customer`: Flutter customer app source scaffold
- `apps/mobile_delivery`: Flutter delivery partner app source scaffold
- `docs`: architecture, schema, deployment, and App Store notes

Important platform constraint:

- iOS source can be prepared here, but App Store publishing still requires macOS, Xcode, an Apple Developer account, certificates, and provisioning profiles.

## Local run

```bash
npm install
npm run dev:backend
npm run dev:admin
```

Backend default URL: `http://localhost:4000`

Admin default URL: `http://localhost:5173`

## Demo credentials

- Admin: `admin@foodflow.test` / `Password@123`
- Customer: `customer@foodflow.test` / `Password@123`
- Restaurant: `owner@foodflow.test` / `Password@123`

## Containerized local stack

```bash
./infra/start.sh
```

This starts:

- PostgreSQL on `localhost:5433`
- Redis on `localhost:6379`
- Backend on `localhost:4000`
- Admin on `localhost:4173`
