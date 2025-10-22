# Tech Stack Document for Saweria-Roblox-Supabase Integration

This document explains, in everyday language, the technology choices behind the Saweria-Roblox-Supabase integration service. It covers the frontend foundation (for a possible admin dashboard), the backend middleware, infrastructure, integrations, and how we keep everything secure and performant.

## 1. Frontend Technologies

Although the core deliverable is a backend service, the repository includes a ready-to-use web interface that could serve as an admin dashboard in the future. Here’s what it uses:

- **Next.js 14 (App Router)**
  • A popular React-based framework for building web apps and API routes in one place.
- **React**
  • The JavaScript library that drives the UI components and state management.
- **Tailwind CSS**
  • A utility-first styling framework that lets us build responsive and consistent layouts quickly.
- **shadcn/ui**
  • A collection of pre-built, accessible React components styled with Tailwind.
- **Framer Motion**
  • A lightweight library for smooth, interactive animations.
- **Clerk**
  • Handles user sign-up, login, and session management (not directly needed for the MVP but available for future dashboard use).  

**How this enhances user experience:**
- Consistent, responsive design out of the box.
- Accessible components ensure everyone can use the dashboard.
- Built-in animations deliver a polished look and feel.

## 2. Backend Technologies

The heart of the integration service lives here. These tools manage data, business logic, and secure communication.

- **Next.js API Routes & Server Actions**
  • Let us write serverless functions (hosted on Vercel) to handle webhooks, process data, and talk to the database.
- **Supabase**
  • A Backend-as-a-Service providing:
  - PostgreSQL database for structured data storage.
  - Row-Level Security (RLS) for fine-grained access control.
  - Real-time capabilities (for future enhancements).
  - Built-in migrations folder (`supabase/migrations/`) to version-control database changes (e.g., `donations` and `leaderboard` tables and triggers).
- **TypeScript**
  • Adds type safety to both frontend and backend code, catching errors early.
- **Stripe (pattern)**
  • While Stripe is in the template, we use its webhook-handling pattern as a blueprint for Saweria’s webhooks.
- **OpenAI API (hooks)**
  • Included in the template for AI features (not used in the MVP but ready to plug in later).

**How these work together:**
1. Vercel hosts Next.js functions that receive Saweria webhooks.  
2. Webhook handler verifies the signature, parses the payload, and writes to the Supabase database via a server-side client (`utils/supabase/admin.ts`).  
3. PostgreSQL triggers automatically update the `leaderboard` table whenever a new donation is inserted.  
4. Roblox server scripts poll the Supabase REST API to fetch updated donations and leaderboard data.

## 3. Infrastructure and Deployment

We chose easy-to-manage, scalable platforms and tools to keep the service reliable.

- **Vercel**
  • Hosts our Next.js app and serverless functions. Automatic scaling with zero configuration.
- **Git & Version Control**
  • All code is managed in a Git repository (e.g., GitHub) for collaboration, code review, and history.
- **Environment Variables (`.env` and Vercel Settings)**
  • Secrets stay out of the code: `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`, `SAWERIA_WEBHOOK_SECRET`, and so on.
- **CI/CD (Continuous Deployment)**
  • Every push to main (or a specific branch) automatically deploys the latest code to Vercel.

**Benefits:**
- Fast, automated deployments with rollback capability.
- Secrets management keeps keys safe.
- Git history ensures a clear audit trail.

## 4. Third-Party Integrations

These services extend the core functionality without reinventing the wheel.

- **Saweria Webhooks**
  • Delivers donation events to our Next.js endpoint. We validate using the provided `SAWERIA_WEBHOOK_SECRET`.
- **Supabase**
  • As both our database and hosting for real-time features if we decide to use them later.
- **Stripe**
  • Not used for payments here, but its webhook pattern guides our Saweria handler logic.
- **OpenAI API**
  • Ready for AI-driven features like donation summarization or chatbots in the future.

**Why these help:**
- Rapid development by leveraging battle-tested services.
- Focus on core game integration logic, not reinventing payment or auth systems.

## 5. Security and Performance Considerations

### Security Measures
- **Webhook Signature Validation**: Ensures incoming Saweria requests are genuine.  
- **Environment Variables**: Keeps secrets out of public code.  
- **Row-Level Security (RLS)** in Supabase: Allows strict control over who can read or write each table.  
- **Type Safety (TypeScript)**: Reduces runtime errors and injection risks.  
- **Centralized Error Handling**: Plans include logging failures to Vercel logs or a dedicated `error_logs` table in Supabase.

### Performance Optimizations
- **Serverless Functions**: Spin up only when needed, minimizing resource waste.  
- **Database Triggers**: Offload leaderboard calculations to the database engine for fast, consistent updates.  
- **Polling vs. Realtime**: Roblox polling is simple and reliable; if we build a web dashboard later, we can turn on Supabase Realtime subscriptions for instant updates without polling.

## 6. Conclusion and Overall Tech Stack Summary

**In summary, this project uses:**

- Frontend: Next.js 14, React, Tailwind CSS, shadcn/ui, Framer Motion, Clerk (optional)  
- Backend: Next.js API Routes, Supabase (PostgreSQL, RLS, migrations, real-time), TypeScript  
- Infrastructure: Vercel, Git, Environment Variables, Automatic CI/CD  
- Integrations: Saweria Webhooks, Stripe pattern, OpenAI API (future)  
- Quality & Security: ESLint, Prettier, TypeScript, signature validation, RLS, centralized error logging

These choices align with our goals of building a secure, scalable, and maintainable middleware service that connects Saweria donations to a Roblox game. The modern, modular architecture lets us start lean and grow—whether adding a web dashboard, more payment providers, or real-time features down the road.