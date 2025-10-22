# Security Guidelines for Saweria-Roblox-Supabase Integration

## 1. Introduction
This document outlines security best practices for the Saweria-Roblox-Supabase integration microservice. It ensures webhook processing, database operations, and Roblox polling remain secure, resilient, and maintain the confidentiality, integrity, and availability of your users’ data.

## 2. Core Security Principles
- **Security by Design:** Integrate security at every stage—from design through deployment.
- **Least Privilege:** Grant only the necessary permissions to each component (Vercel function, Supabase role, Roblox script).
- **Defense in Depth:** Layer security controls (signature validation, RLS, network restrictions).
- **Fail Securely:** On error, reject operations safe-by-default and avoid leaking detailed internals.
- **Secure Defaults:** Default to deny; explicitly allow only known safe actions.

## 3. Threat Model & Risk Areas
1. **Forgery of Saweria Webhooks:** An attacker fakes donation requests.
2. **Unauthorized Database Access:** Roblox or other clients attempt to write or read beyond intended scope.
3. **Leakage of Secrets:** Service keys, webhook secrets, or anon keys exposed in code or logs.
4. **Injection & Tampering:** Malformed payloads leading to SQL injection or logic manipulation.
5. **Denial of Service:** Excessive webhook calls or polling overload the system.

## 4. Authentication & Access Control
- **Webhook Endpoint Protection**
  - Validate the `SAWERIA_WEBHOOK_SECRET` signature on every POST.
  - Reject requests with missing, expired, or invalid signatures (HTTP 401).
  - Limit endpoint verbs to POST only.
- **Supabase Role Configuration**
  - Use the _service_ role (via `SUPABASE_SERVICE_KEY`) only from your Vercel function.
  - For Roblox polling, use a dedicated read-only RLS role bound to the anon key. Grant only SELECT on `donations` and `leaderboard`.
  - Apply Row-Level Security policies:
    - Deny all by default.
    - Explicitly allow reads for Roblox origin on approved tables.
- **Least-Access Roblox Keys**
  - Do not embed supabase anon key in publicly distributed Lua scripts; load from secure server configuration or environment variables when possible.

## 5. Input Handling & Payload Validation
- **Strict Payload Schema Validation**
  - Define a JSON schema for Saweria payload fields (e.g., `id`, `amount`, `donor`, `timestamp`).
  - Use a library like `zod` or `Joi` in your Next.js API route to enforce types and limits.
- **Sanitize Database Inputs**
  - Use Supabase client’s parameterized queries (via the JavaScript SDK) to guard against SQL injection.
- **Reject Unexpected Fields**
  - Drop or error on any extra JSON properties to minimize attack surface.

## 6. Data Protection & Privacy
- **Encryption in Transit**
  - Enforce HTTPS/TLS (1.2+) for all incoming webhooks and outbound API calls.
- **Encryption at Rest**
  - Ensure Supabase database disk encryption is enabled (default for managed PostgreSQL).
- **Secret Management**
  - Store `SAWERIA_WEBHOOK_SECRET`, `SUPABASE_SERVICE_KEY`, and other credentials in Vercel environment variables; never commit to source control.
  - Rotate secrets periodically and on suspicion of compromise.
- **Logging & Audit**
  - Log webhook receipt metadata (timestamp, IP, event ID) and result (success/failure) to Vercel logs.
  - Avoid logging sensitive PII (payment details, full webhook payload). Use data masking if needed.

## 7. API & Service Security
- **Rate Limiting & Throttling**
  - Apply rate limits in front of the webhook endpoint to mitigate flooding (e.g., max 60 requests/minute per source IP).
  - Apply quotas on Roblox polling requests to Supabase REST API (e.g., 1 request/second).
- **CORS Policy**
  - For any front-end dashboard endpoints, restrict CORS to your admin domain only.
  - Webhook endpoint should disable CORS entirely (server-to-server only).
- **HTTP Headers & Hardening**
  - In Vercel function responses, set security headers:
    - `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload`
    - `X-Content-Type-Options: nosniff`
    - `X-Frame-Options: DENY`
    - `Referrer-Policy: no-referrer`

## 8. Infrastructure & Configuration
- **Vercel Configuration**
  - Disable Debug Mode in production.
  - Restrict environment variable visibility to production scope only.
  - Use immutable deployments to prevent unauthorized changes.
- **Supabase Security Settings**
  - Enable RLS on all tables and define minimal policies.
  - Disable public authentication for your service role; only API key usage from Vercel.
- **Monitoring & Alerts**
  - Integrate Vercel’s alerting or an external service (e.g., Sentry) for errors in the webhook function.
  - Monitor Supabase logs for policy violations or unauthorized access attempts.

## 9. Roblox-Side Best Practices
- **HttpService Usage**
  - Validate any response from Supabase to ensure expected structure before acting on it.
  - Implement exponential backoff on failed requests to avoid DoS loops.
- **Key Management**
  - Store the supabase anon key in a secure module or use environment variables when loading the Lua script.
  - Consider rotating the anon key and updating Roblox scripts accordingly.

## 10. Incident Response & Recovery
- **Webhooks Replay & Idempotency**
  - Store processed Saweria event IDs in the `donations` table.
  - On duplicate events, detect and ignore to prevent double-counting.
- **Data Backups**
  - Configure automated daily backups of the Supabase database.
- **Secrets Rotation**
  - Invalidate and regenerate keys on any suspicious activity, then redeploy.

## 11. Continuous Improvement
- **Security Reviews**
  - Periodically audit RLS policies, CORS, and Vercel settings.
- **Dependency Management**
  - Keep Next.js, Supabase client libs, and other dependencies up to date. Use lockfiles and automated SCA scans.
- **Automated Testing**
  - Add integration tests to simulate Saweria webhook events and Roblox polling.
  - Verify that only valid payloads succeed and that security controls block tampered requests.

---
By following these guidelines, your Saweria-Roblox-Supabase integration will adhere to robust security principles, ensuring a trustworthy, maintainable, and secure service by design.