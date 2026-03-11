# Architecture Overview

## Recommended production shape

- Customer mobile app: Flutter
- Delivery partner mobile app: Flutter
- Restaurant dashboard: web
- Admin panel: web
- Backend: Node.js + Express in this scaffold, with clean module boundaries to migrate to NestJS or services later
- Database: PostgreSQL
- Cache/queues: Redis
- Storage: S3
- Payments: Stripe or Razorpay
- Push: Firebase Cloud Messaging
- Maps: Google Maps Platform

## Runtime topology

- API service behind ALB / reverse proxy
- PostgreSQL primary + read replica
- Redis for caching, rate limiting, ephemeral tracking state, queue fanout
- Background worker for notifications, payment webhooks, payouts, dispatch heuristics
- S3 for restaurant images and KYC docs

## Core modules

- Auth
- Users
- Restaurants
- Menu
- Cart
- Orders
- Payments
- Delivery Dispatch
- Notifications
- Reviews
- Admin

## iOS publishing constraint

This Linux VM can host source code, backend, admin UI, docs, CI configs, and API integrations. Final App Store publish still requires:

- macOS
- Xcode
- Apple Developer Program account
- signing certificates
- provisioning profiles
- Transporter or Xcode Organizer upload

