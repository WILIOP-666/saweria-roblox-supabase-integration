# Database Schema Documentation

## Overview
This document describes the database schema for the Saweria-Roblox integration system using Supabase (PostgreSQL).

## Tables

### 1. `donations`
Stores all donation records received from Saweria webhook.

#### Columns
- `id` (UUID, Primary Key) - Unique identifier for each donation
- `donor_name` (TEXT, Not Null) - Name of the donor
- `amount` (INTEGER, Not Null) - Donation amount in Indonesian Rupiah (IDR)
- `message` (TEXT, Nullable) - Optional message from the donor
- `timestamp` (TIMESTAMPTZ, Default NOW()) - When the donation was made
- `processed` (BOOLEAN, Default FALSE) - Flag to track if donation was processed by Roblox
- `created_at` (TIMESTAMPTZ, Default NOW()) - When the record was created

#### Indexes
- `idx_donations_processed` - For quick lookup of unprocessed donations
- `idx_donations_timestamp` - For chronological queries
- `idx_donations_donor_name` - For donor-specific queries

### 2. `leaderboard`
Aggregated donation statistics for leaderboard display.

#### Columns
- `id` (UUID, Primary Key) - Unique identifier for each donor entry
- `donor_name` (TEXT, Unique, Not Null) - Name of the donor
- `total_amount` (INTEGER, Default 0) - Total amount donated by this donor
- `donation_count` (INTEGER, Default 0) - Number of donations made
- `last_donation` (TIMESTAMPTZ, Nullable) - Timestamp of most recent donation
- `created_at` (TIMESTAMPTZ, Default NOW()) - When the record was created

#### Indexes
- `idx_leaderboard_amount` - For ranking by total amount
- `idx_leaderboard_donor_name` - For donor lookups
- `idx_leaderboard_last_donation` - For recent activity queries

## Views

### `leaderboard_view`
Pre-calculated leaderboard with ranks for easy querying.

#### Columns
- `donor_name` - Name of the donor
- `total_amount` - Total donation amount
- `donation_count` - Number of donations
- `last_donation` - Most recent donation timestamp
- `rank` - Calculated rank based on total_amount

#### Usage
```sql
-- Get top 10 donors
SELECT * FROM leaderboard_view
ORDER BY rank
LIMIT 10;

-- Get specific donor rank
SELECT * FROM leaderboard_view
WHERE donor_name = 'John Doe';
```

## Database Functions and Triggers

### `update_leaderboard()` Function
Automatically updates the leaderboard when a new donation is inserted.

#### Logic
1. Inserts new donor entry or updates existing donor
2. Increments total_amount by new donation amount
3. Increments donation_count by 1
4. Updates last_donation timestamp

### `after_donation_insert` Trigger
Executes the `update_leaderboard()` function after each donation insertion.

## API Endpoints for Roblox

### Get Unprocessed Donations
```
GET /rest/v1/donations?processed=eq.false&order=timestamp.desc
```

### Get Leaderboard Top 10
```
GET /rest/v1/leaderboard?order=total_amount.desc&limit=10
```

### Mark Donation as Processed
```
PATCH /rest/v1/donations?id=eq.[donation_id]
Body: {"processed": true}
```

### Get Leaderboard with Ranks
```
GET /rest/v1/leaderboard_view?order=rank&limit=10
```

## Security Considerations

### Row Level Security (RLS)
Consider implementing RLS policies for production:

```sql
-- Allow anonymous read access to leaderboard
CREATE POLICY "Enable read access for leaderboard" ON leaderboard
    FOR SELECT USING (true);

-- Allow service role to insert donations
CREATE POLICY "Enable insert for donations" ON donations
    FOR INSERT WITH CHECK (auth.role() = 'service_role');

-- Allow service role to update donations
CREATE POLICY "Enable update for donations" ON donations
    FOR UPDATE USING (auth.role() = 'service_role');
```

## Performance Optimization

### Indexes
All queries are optimized with appropriate indexes:
- Donation processing: `idx_donations_processed`
- Leaderboard queries: `idx_leaderboard_amount`
- Timestamp-based queries: `idx_donations_timestamp`

### Cleanup Strategy
For long-running production, implement cleanup of old donations:

```sql
-- Delete donations older than 60 days
DELETE FROM donations
WHERE timestamp < NOW() - INTERVAL '60 days';
```

## Testing

### Sample Data Insert
```sql
INSERT INTO donations (donor_name, amount, message) VALUES
('Test User 1', 50000, 'Good luck with your project!'),
('Test User 2', 100000, 'Amazing work!'),
('Test User 1', 25000, 'Another donation');
```

### Verify Trigger
```sql
-- Check if leaderboard was updated automatically
SELECT * FROM leaderboard ORDER BY total_amount DESC;
```

## Migration

The schema can be deployed using the provided migration file:
`supabase/migrations/001_create_donations_schema.sql`

Run this in Supabase SQL Editor or via Supabase CLI.