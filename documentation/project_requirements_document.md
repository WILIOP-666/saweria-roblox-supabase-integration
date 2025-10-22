# Project Requirements Document: Saweria-Roblox-Supabase Integration

## 1. Project Overview

This project delivers a lightweight middleware service that connects Saweria donation events to a Roblox game via a Supabase backend. When a donation is made on Saweria, a webhook fires to a Vercel-hosted Next.js API endpoint. That endpoint validates the payload, writes the donation into a Supabase PostgreSQL database, and triggers an automatic update of an in-game leaderboard. Separately, a Roblox server script periodically polls Supabase’s RESTful API to fetch new donations and leaderboard standings, then updates the in-game UI.

We’re building this integration to give Roblox game developers an easy, production-ready template for surfacing real-world donations inside their games. Key objectives are: 1) Reliability—every valid Saweria donation must be recorded exactly once; 2) Security—payloads must be signature-checked and database writes must be restricted; 3) Simplicity—the service should run on Vercel with minimal setup; 4) Scalability—the system must handle bursts of donations without failures. Success means the donation flow works end-to-end and the leaderboard in Roblox always reflects the latest data within a few seconds.

## 2. In-Scope vs. Out-of-Scope

### In-Scope (MVP)
- Next.js API route (`/api/webhooks/route.ts`) on Vercel for receiving Saweria POST webhooks.  
- Signature validation using `SAWERIA_WEBHOOK_SECRET` (HMAC or similar).  
- Supabase database schema for `donations` and `leaderboard` tables, including a PostgreSQL trigger function (`update_leaderboard`) to recalculate top contributors.  
- Migration files under `supabase/migrations/` to set up tables and triggers in version control.  
- Supabase admin client (`utils/supabase/admin.ts`) to insert validated donations.  
- Roblox Lua server script using `HttpService` to poll Supabase’s auto-generated REST endpoints with `SUPABASE_ANON_KEY` for GET/POST requests.  
- Environment variable management via `.env` (e.g., `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`, `SAWERIA_WEBHOOK_SECRET`, `SUPABASE_ANON_KEY`).  
- Basic logging of errors and successful events (Vercel logs or `error_logs` table).  

### Out-of-Scope (Phase 2+)
- Real-time push updates / WebSocket or Supabase Realtime subscriptions.  
- Frontend admin dashboard or public website UI.  
- AI or chatbot integration.  
- Advanced analytics, refunds, or chargeback handling.  
- Multi-environment deployment pipelines (beyond Vercel).  

## 3. User Flow

When a donor visits a Saweria donation page (external to this service), they complete a payment. Saweria then issues an HTTP POST to our Vercel Serverless Function at `/api/webhooks/route`. The Next.js handler reads the `SAWERIA_WEBHOOK_SECRET` from environment variables, validates the HMAC signature, and parses the payload to extract fields like `donor_id`, `amount`, `timestamp`, and `message`. Upon successful validation, the handler uses the Supabase admin client to insert a new row into the `donations` table. The database trigger auto-updates the `leaderboard` table to reflect updated totals.

Separately, the Roblox game’s backend script (written in Lua) periodically fires HTTP GET requests to `https://<SUPABASE_PROJECT>.supabase.co/rest/v1/donations?select=*` and `…/leaderboard?order=total_amount.desc` using `HttpService`. It includes `apikey: SUPABASE_ANON_KEY` in headers for read-only access. The script pulls the latest donations and top contributors, then updates in-game leaderboards or UI elements. If the game needs to mark donations as “acknowledged,” it can send PATCH requests to the same endpoints. This polling runs on a configurable interval (e.g., every 10 seconds).

## 4. Core Features

- **Webhook Receiver**: Next.js API route that accepts Saweria POST webhooks.  
- **Signature Validation**: HMAC/SHA256 check against `SAWERIA_WEBHOOK_SECRET`.  
- **Payload Parser**: Extract donor ID, name, amount, currency, timestamp, message.  
- **Database Insert**: Supabase admin client writes new donation rows.  
- **Leaderboard Trigger**: PostgreSQL function `update_leaderboard` recalculates cumulative totals on insert/update.  
- **Migrations**: SQL files under `supabase/migrations/` for creating `donations`, `leaderboard`, and trigger.  
- **Environment Management**: `.env` loading for Supabase URL, service key, anon key, webhook secret.  
- **Roblox Polling Script**: Lua code using `HttpService` to fetch and patch donation and leaderboard data.  
- **Error Logging**: Basic logging mechanism for webhook failures and database errors.  

## 5. Tech Stack & Tools

- **Frontend Framework**: *Not used in MVP* (Next.js front-end can be stripped out).  
- **Backend Framework**: Next.js 14 (App Router) on Vercel Serverless Functions for webhook endpoint.  
- **Database & BaaS**: Supabase (PostgreSQL), migrations, auto-generated REST API.  
- **Authentication**: Supabase service role key for writes; anon key for read-only.  
- **Languages**: TypeScript for Node.js code; Lua for Roblox scripts.  
- **Dev Tools**: ESLint, Prettier, TypeScript, `dotenv` for `.env` support.  
- **Hosting**: Vercel for serverless functions.  
- **IDE Plugins** (optional): Windsurf or Cursor for AI-assisted coding.  

## 6. Non-Functional Requirements

- **Performance**: Webhook handler latency ≤ 300 ms under normal load. Roblox polling interval configurable (default 10 s).  
- **Scalability**: Able to handle up to 100 webhooks/sec burst with retries.  
- **Security**:  
  • HMAC signature validation on every webhook.  
  • Environment variables for secrets—never commit keys.  
  • Supabase Row-Level Security rules in place for future enhancements.  
- **Reliability**:  
  • Idempotency: Duplicate webhooks must not create duplicate records.  
  • Retry logic or dead-letter mechanism for failed writes.  
- **Usability**: Clear logging in Vercel dashboard; helpful error messages.  
- **Compliance**: Adhere to Saweria’s webhook best practices; GDPR-aware if personal data is stored.  

## 7. Constraints & Assumptions

- Saweria provides an HMAC signature header and a documented payload format.  
- Supabase project is pre-configured and accessible with provided keys.  
- Roblox `HttpService` can reach Supabase REST endpoints (network whitelisting not required).  
- Donor IDs and messages are UTF-8 strings ≤ 255 characters.  
- The service key has full insert privileges; anon key is read-only.  
- Vercel free tier limits (1000 invocations/day) are sufficient for MVP.  

## 8. Known Issues & Potential Pitfalls

- **Webhook Retries**: Saweria may send retries on 5xx responses—ensure idempotency by checking for existing donation IDs before insert.  
- **API Rate Limits**: Supabase imposes rate limits on anon key requests—batch or throttle polling.  
- **Network Latency**: Roblox polling may lag—consider exponential backoff or dynamic intervals.  
- **Trigger Complexity**: Complex SQL in `update_leaderboard` may slow down inserts—keep it minimal or move to a cron job if needed.  
- **Schema Migrations**: Running out-of-sync migrations can block deployments—automate `supabase db push` on start.  
- **Error Visibility**: Vercel’s default logs may be hard to track—consider adding a dedicated `error_logs` table in Supabase for persistence.  


---
*End of PRD.*