-- Saweria-Roblox Integration Database Schema
-- This file creates the necessary tables and triggers for the donation system

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS leaderboard CASCADE;
DROP TABLE IF EXISTS donations CASCADE;

-- Create donations table
CREATE TABLE donations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  donor_name TEXT NOT NULL,
  amount INTEGER NOT NULL,
  message TEXT,
  timestamp TIMESTAMPTZ DEFAULT NOW(),
  processed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for donations table
CREATE INDEX idx_donations_processed ON donations(processed);
CREATE INDEX idx_donations_timestamp ON donations(timestamp DESC);
CREATE INDEX idx_donations_donor_name ON donations(donor_name);

-- Create leaderboard table
CREATE TABLE leaderboard (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  donor_name TEXT UNIQUE NOT NULL,
  total_amount INTEGER DEFAULT 0,
  donation_count INTEGER DEFAULT 0,
  last_donation TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for leaderboard table
CREATE INDEX idx_leaderboard_amount ON leaderboard(total_amount DESC);
CREATE INDEX idx_leaderboard_donor_name ON leaderboard(donor_name);
CREATE INDEX idx_leaderboard_last_donation ON leaderboard(last_donation DESC);

-- Create trigger function for automatic leaderboard updates
CREATE OR REPLACE FUNCTION update_leaderboard()
RETURNS TRIGGER AS $$
BEGIN
  -- Insert new donor or update existing donor's stats
  INSERT INTO leaderboard (donor_name, total_amount, donation_count, last_donation)
  VALUES (NEW.donor_name, NEW.amount, 1, NEW.timestamp)
  ON CONFLICT (donor_name)
  DO UPDATE SET
    total_amount = leaderboard.total_amount + NEW.amount,
    donation_count = leaderboard.donation_count + 1,
    last_donation = NEW.timestamp;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to automatically update leaderboard when donation is inserted
CREATE TRIGGER after_donation_insert
AFTER INSERT ON donations
FOR EACH ROW
EXECUTE FUNCTION update_leaderboard();

-- Add comments for documentation
COMMENT ON TABLE donations IS 'Stores all donation records from Saweria webhook';
COMMENT ON TABLE leaderboard IS 'Aggregated donation statistics for leaderboard display';
COMMENT ON COLUMN donations.amount IS 'Donation amount in Indonesian Rupiah (IDR)';
COMMENT ON COLUMN leaderboard.total_amount IS 'Total donation amount per donor';
COMMENT ON COLUMN leaderboard.donation_count IS 'Number of donations made by donor';

-- Create a view for easy leaderboard queries
CREATE VIEW leaderboard_view AS
SELECT
  donor_name,
  total_amount,
  donation_count,
  last_donation,
  ROW_NUMBER() OVER (ORDER BY total_amount DESC) as rank
FROM leaderboard
ORDER BY total_amount DESC;

COMMENT ON VIEW leaderboard_view IS 'Pre-calculated leaderboard with ranks';

-- Insert sample data for testing (optional)
-- INSERT INTO donations (donor_name, amount, message) VALUES
-- ('Test User 1', 50000, 'Good luck with your project!'),
-- ('Test User 2', 100000, 'Amazing work!'),
-- ('Test User 1', 25000, 'Another donation');

-- Grant permissions (adjust based on your Supabase setup)
-- These commands may need to be run in Supabase SQL Editor with proper permissions
-- GRANT SELECT, INSERT ON donations TO authenticated, anon;
-- GRANT SELECT, UPDATE ON donations TO authenticated, anon;
-- GRANT SELECT ON leaderboard TO authenticated, anon;
-- GRANT SELECT ON leaderboard_view TO authenticated, anon;