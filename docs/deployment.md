# Deployment Guide

## Backend

1. Provision PostgreSQL and Redis.
2. Set secrets for JWT, payment providers, database, S3, maps, and FCM.
3. Build the API container.
4. Run behind a reverse proxy or load balancer.
5. Enable health checks on `/health`.

## Admin / Restaurant dashboard

1. Build the Vite app.
2. Serve as static assets behind Nginx or S3 + CloudFront.
3. Point API base URL to production backend.

## Mobile apps

1. Build Flutter customer and delivery apps on macOS for iOS.
2. Configure Firebase, push certificates, and maps keys.
3. Use environment-specific config per `dev`, `staging`, `prod`.

## App Store

Required steps not executable on this Linux VM:

1. Install Xcode on macOS.
2. Open the Flutter iOS project.
3. Configure signing and capabilities.
4. Archive release build.
5. Upload to TestFlight.
6. Complete App Store listing and privacy metadata.

