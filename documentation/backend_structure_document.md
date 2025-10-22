# Backend Structure Document for Saweria-Roblox-Supabase Integration

This document outlines the backend setup for connecting Saweria donations to a Roblox game using Supabase and Vercel. It’s written in everyday language so anyone can follow along, even without a deep technical background.

## 1. Backend Architecture

Overall, our backend is a lightweight, serverless microservice built on Next.js. Here’s how it’s organized:

- **Next.js App Router (v14)**: We use Next.js both as our framework and as the host for serverless functions. Each API route becomes a standalone function that can scale on demand.
- **Modular Design**: Code is split into folders—webhooks, database utilities, and migrations—so each part is easy to understand and maintain.
- **Serverless Functions**: Webhook handling runs on Vercel as serverless functions. They spin up only when a Saweria event arrives, keeping costs low.
- **Separation of Concerns**: Webhook logic, database access, and migration scripts all live in their own spaces. That makes it simple to update one part without breaking others.

This design supports:
- **Scalability**: Vercel auto-scales functions under load.
- **Maintainability**: Clear folder structure and TypeScript types mean fewer bugs and easier updates.
- **Performance**: Serverless functions respond quickly to events, and Supabase handles database reads/writes fast.

## 2. Database Management

We rely on Supabase, which gives us a hosted PostgreSQL database plus helpful tools out of the box.

- **Type**: SQL (PostgreSQL)
- **Data Access**:
  - **Server-side**: We use Supabase’s admin client (with a service key) inside our Vercel functions to securely write data.
  - **Client-side (Roblox)**: Roblox server scripts use the Supabase REST API with an Anon Key to read donations and leaderboard data.
- **Migrations**: All table definitions and database triggers live in the `supabase/migrations/` folder. This ensures every change is recorded, version-controlled, and reproducible on any environment.
- **Row-Level Security (RLS)**: While our MVP might allow public reads for Roblox, the foundation for RLS is already in place for future fine-grained access control.

## 3. Database Schema (Human-Readable & SQL)

### Human-Readable Description

1. **donations** table
   - `id` (unique identifier)
   - `donor_name` (text)
   - `amount` (decimal)
   - `currency` (text, e.g., IDR)
   - `created_at` (timestamp)

2. **leaderboard** table
   - `user_id` (text)
   - `total_amount` (decimal)
   - `last_donation_at` (timestamp)

3. **update_leaderboard** trigger function
   - Fires after each new donation
   - Updates or inserts the donor’s total in the leaderboard automatically

### SQL Schema (PostgreSQL)
```sql
-- 1. donations table
enable_extension('uuid-ossp');

CREATE TABLE donations (
  id uuid PRIMARY KEY DEFAULT uuid_generate_v4(),
  donor_name text NOT NULL,
  amount numeric(12,2) NOT NULL,
  currency text NOT NULL,
  created_at timestamp with time zone DEFAULT now()
);

-- 2. leaderboard table
CREATE TABLE leaderboard (
  user_id text PRIMARY KEY,
  total_amount numeric(14,2) NOT NULL,
  last_donation_at timestamp with time zone NOT NULL
);

-- 3. Trigger function to update leaderboard
drop function if exists update_leaderboard();

CREATE FUNCTION update_leaderboard() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO leaderboard (user_id, total_amount, last_donation_at)
  VALUES (NEW.donor_name, NEW.amount, NEW.created_at)
  ON CONFLICT (user_id) DO UPDATE
    SET total_amount = leaderboard.total_amount + NEW.amount,
        last_donation_at = NEW.created_at;
  RETURN NEW;
END;
$$;

-- Attach trigger to donations
CREATE TRIGGER trg_update_leaderboard
AFTER INSERT ON donations
FOR EACH ROW EXECUTE FUNCTION update_leaderboard();
```

## 4. API Design and Endpoints

We use a RESTful approach via Next.js API routes plus Supabase’s auto-generated endpoints.

- **POST /api/webhooks/saweria**
  - Purpose: Receive donation events from Saweria.
  - Flow:
    1. Validate signature using `SAWERIA_WEBHOOK_SECRET`.
    2. Parse the payload to extract donor name and amount.
    3. Insert a row into `donations` via the Supabase admin client.

- **Supabase REST Endpoints (for Roblox polling)**
  - **GET /rest/v1/donations**: Roblox fetches new donations.
  - **GET /rest/v1/leaderboard**: Roblox fetches the current leaderboard.
  - Both require the `apikey` header (Anon Key).

This setup keeps the Next.js function minimal—just handling webhooks—and leans on Supabase to serve read-only data directly to Roblox.

## 5. Hosting Solutions

- **Vercel**
  - Hosts Next.js serverless functions (webhook endpoint).
  - Provides automatic scaling, zero-config deployments, and built-in logging.
- **Supabase Cloud**
  - Managed PostgreSQL database with built-in authentication, REST API, and real-time features.

Benefits:
- **Reliability**: Both platforms are battle-tested and highly available.
- **Scalability**: Serverless functions and managed database scale with traffic.
- **Cost-Effectiveness**: Pay-as-you-go model and free tiers for prototyping.

## 6. Infrastructure Components

- **Load Balancing & Auto-Scaling**: Handled automatically by Vercel—no manual setup needed.
- **Content Delivery Network (CDN)**: Vercel serves static assets (if any) from an edge-cached network for global low latency.
- **Caching**: Supabase may cache frequent queries; for heavier use cases you can add a Redis layer later.
- **Environment Variables**:
  - `SUPABASE_URL` and `SUPABASE_SERVICE_KEY` for server-side operations
  - `SUPABASE_ANON_KEY` for client-side reads by Roblox
  - `SAWERIA_WEBHOOK_SECRET` for webhook signature verification

Together, these pieces ensure fast, reliable delivery of your backend services.

## 7. Security Measures

- **Webhook Signature Verification**: We check Saweria’s signature header against our secret to ensure only legitimate events are processed.
- **Environment Variables**: Secrets never live in code—Vercel and local `.env` files handle them securely.
- **Supabase Row-Level Security**: Ready to enforce fine-grained policies when needed (e.g., write only from our Vercel IP).
- **Least Privilege**: Serverless functions use a privileged service key for writes; Roblox uses an anon key that only allows reads.
- **Input Validation & Sanitization**: All incoming data is validated before database insertion to prevent injection attacks.

## 8. Monitoring and Maintenance

- **Vercel Logs**: Automatic logging of function invocations, request payloads, and errors.
- **Supabase Dashboard**: Metrics for database performance, query stats, and error logs.
- **Error Handling**: Centralized try/catch with meaningful logs. Optionally, errors can be pushed to a dedicated `error_logs` table in Supabase.
- **Database Backups**: Supabase offers automated backups. Migrations folder ensures schema versioning.
- **Testing Strategy**:
  - Unit tests for parsing and verification logic.
  - Integration tests that send mock Saweria payloads to a local endpoint and then check Supabase state.

## 9. Conclusion and Overall Backend Summary

This backend uses a modern, serverless Next.js setup on Vercel paired with Supabase’s managed PostgreSQL to handle Saweria donations and serve them to a Roblox game. Key strengths:

- **Modular and Scalable**: Each piece—webhook function, database utilities, migrations—is isolated and easy to grow.
- **Secure by Design**: Signature checks, environment-based secrets, and ready-to-use RLS policies protect data.
- **Cost-Effective**: Serverless functions and managed databases keep operational overhead low.
- **Developer-Friendly**: TypeScript, migrations, and clear folder structure mean new developers can ramp up quickly.

With this structure, you have a reliable, maintainable, and performant foundation for your Saweria-Roblox integration, ready to handle real donation events and keep your in-game leaderboard up to date.