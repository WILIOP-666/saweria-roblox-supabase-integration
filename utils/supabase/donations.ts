import { createClient } from '@supabase/supabase-js';
import { Database } from '@/types/database.types';

// Create Supabase client for donations operations
export function createDonationsClient() {
  return createClient<Database>(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
}

// Create Supabase admin client for server operations
export function createDonationsAdminClient() {
  return createClient<Database>(
    process.env.SUPABASE_URL!,
    process.env.SUPABASE_SERVICE_KEY!
  );
}

// Get unprocessed donations for Roblox polling
export async function getUnprocessedDonations() {
  const supabase = createDonationsClient();

  try {
    const { data, error } = await supabase
      .from('donations')
      .select('*')
      .eq('processed', false)
      .order('timestamp', { ascending: false });

    if (error) {
      console.error('Error fetching unprocessed donations:', error);
      return { data: null, error };
    }

    return { data, error: null };
  } catch (error) {
    console.error('Unexpected error fetching donations:', error);
    return { data: null, error };
  }
}

// Get leaderboard data
export async function getLeaderboard(limit: number = 10) {
  const supabase = createDonationsClient();

  try {
    const { data, error } = await supabase
      .from('leaderboard')
      .select('*')
      .order('total_amount', { ascending: false })
      .limit(limit);

    if (error) {
      console.error('Error fetching leaderboard:', error);
      return { data: null, error };
    }

    return { data, error: null };
  } catch (error) {
    console.error('Unexpected error fetching leaderboard:', error);
    return { data: null, error };
  }
}

// Get leaderboard with ranks using the view
export async function getLeaderboardWithRanks(limit: number = 10) {
  const supabase = createDonationsClient();

  try {
    const { data, error } = await supabase
      .from('leaderboard_view')
      .select('*')
      .order('rank', { ascending: true })
      .limit(limit);

    if (error) {
      console.error('Error fetching leaderboard with ranks:', error);
      return { data: null, error };
    }

    return { data, error: null };
  } catch (error) {
    console.error('Unexpected error fetching leaderboard with ranks:', error);
    return { data: null, error };
  }
}

// Mark donations as processed (for Roblox)
export async function markDonationsAsProcessed(donationIds: string[]) {
  const supabase = createDonationsAdminClient();

  try {
    const { data, error } = await supabase
      .from('donations')
      .update({ processed: true })
      .in('id', donationIds)
      .select();

    if (error) {
      console.error('Error marking donations as processed:', error);
      return { data: null, error };
    }

    return { data, error: null };
  } catch (error) {
    console.error('Unexpected error marking donations as processed:', error);
    return { data: null, error };
  }
}

// Mark single donation as processed
export async function markDonationAsProcessed(donationId: string) {
  const supabase = createDonationsAdminClient();

  try {
    const { data, error } = await supabase
      .from('donations')
      .update({ processed: true })
      .eq('id', donationId)
      .select()
      .single();

    if (error) {
      console.error('Error marking donation as processed:', error);
      return { data: null, error };
    }

    return { data, error: null };
  } catch (error) {
    console.error('Unexpected error marking donation as processed:', error);
    return { data: null, error };
  }
}

// Format amount to Indonesian Rupiah
export function formatCurrency(amount: number): string {
  return new Intl.NumberFormat('id-ID', {
    style: 'currency',
    currency: 'IDR',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0
  }).format(amount);
}

// Get donation statistics
export async function getDonationStats() {
  const supabase = createDonationsClient();

  try {
    // Get total donations amount
    const { data: totalData, error: totalError } = await supabase
      .from('donations')
      .select('amount')
      .eq('processed', true);

    if (totalError) {
      console.error('Error fetching total donations:', totalError);
      return { data: null, error: totalError };
    }

    // Get unique donor count
    const { count: donorCount, error: donorError } = await supabase
      .from('leaderboard')
      .select('*', { count: 'exact', head: true });

    if (donorError) {
      console.error('Error fetching donor count:', donorError);
      return { data: null, error: donorError };
    }

    const totalAmount = totalData?.reduce((sum, donation) => sum + donation.amount, 0) || 0;
    const donationCount = totalData?.length || 0;

    const stats = {
      totalAmount,
      donationCount,
      donorCount: donorCount || 0,
      averageAmount: donationCount > 0 ? Math.round(totalAmount / donationCount) : 0
    };

    return { data: stats, error: null };
  } catch (error) {
    console.error('Unexpected error fetching donation stats:', error);
    return { data: null, error };
  }
}