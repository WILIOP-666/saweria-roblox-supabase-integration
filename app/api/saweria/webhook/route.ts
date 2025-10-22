import { createDonationsAdminClient } from '@/utils/supabase/donations';
import { NextRequest, NextResponse } from 'next/server';
import crypto from 'crypto';

// Initialize Supabase admin client for server-side operations
const supabase = createDonationsAdminClient();

// Saweria webhook interface
interface SaweriaDonation {
  id: string;
  donor_name: string;
  amount: number;
  message: string;
  timestamp: string;
  payment_method?: string;
  email?: string;
  phone?: string;
}

interface SaweriaWebhookPayload {
  event: string;
  data: SaweriaDonation;
  signature: string;
}

/**
 * Validates the webhook signature from Saweria
 * @param payload - Raw request body
 * @param signature - Signature from Saweria-Signature header
 * @returns boolean - Whether the signature is valid
 */
function validateWebhookSignature(payload: string, signature: string): boolean {
  const webhookSecret = process.env.SAWERIA_WEBHOOK_SECRET;

  if (!webhookSecret) {
    console.error('❌ SAWERIA_WEBHOOK_SECRET environment variable not set');
    return false;
  }

  // Create HMAC SHA256 signature
  const expectedSignature = crypto
    .createHmac('sha256', webhookSecret)
    .update(payload)
    .digest('hex');

  // Compare signatures (timing-safe comparison)
  return crypto.timingSafeEqual(
    Buffer.from(signature, 'hex'),
    Buffer.from(expectedSignature, 'hex')
  );
}

/**
 * Handles idempotency check to prevent duplicate donations
 * @param donationId - The donation ID from Saweria
 * @returns boolean - Whether this donation already exists
 */
async function checkDuplicateDonation(donationId: string): Promise<boolean> {
  try {
    const { data, error } = await supabase
      .from('donations')
      .select('id')
      .eq('id', donationId)
      .single();

    if (error && error.code !== 'PGRST116') { // PGRST116 = no rows returned
      console.error('❌ Error checking duplicate donation:', error);
      return false; // If we can't check, proceed with insertion
    }

    return !!data; // Return true if donation exists
  } catch (error) {
    console.error('❌ Error in checkDuplicateDonation:', error);
    return false;
  }
}

/**
 * Inserts donation data into Supabase
 * @param donation - The donation data from Saweria
 * @returns Promise<boolean> - Success status
 */
async function insertDonation(donation: SaweriaDonation): Promise<boolean> {
  try {
    const { data, error } = await supabase
      .from('donations')
      .insert({
        id: donation.id,
        donor_name: donation.donor_name.trim(),
        amount: Math.round(donation.amount), // Ensure integer
        message: donation.message?.trim() || null,
        timestamp: new Date(donation.timestamp).toISOString(),
        processed: false
      })
      .select()
      .single();

    if (error) {
      console.error('❌ Error inserting donation:', error);
      return false;
    }

    console.log(`✅ Donation inserted: ${donation.donor_name} - Rp ${donation.amount.toLocaleString('id-ID')}`);
    return true;
  } catch (error) {
    console.error('❌ Error in insertDonation:', error);
    return false;
  }
}

/**
 * Main webhook handler for Saweria donations
 */
export async function POST(req: NextRequest) {
  try {
    // Get the raw request body for signature validation
    const body = await req.text();
    const signature = req.headers.get('saweria-signature') ||
                     req.headers.get('x-saweria-signature') || '';

    // Validate signature
    if (!signature) {
      console.error('❌ No signature provided in webhook request');
      return NextResponse.json(
        { error: 'Signature required' },
        { status: 401 }
      );
    }

    if (!validateWebhookSignature(body, signature)) {
      console.error('❌ Invalid webhook signature');
      return NextResponse.json(
        { error: 'Invalid signature' },
        { status: 401 }
      );
    }

    // Parse the webhook payload
    let payload: SaweriaWebhookPayload;
    try {
      payload = JSON.parse(body);
    } catch (error) {
      console.error('❌ Invalid JSON payload:', error);
      return NextResponse.json(
        { error: 'Invalid JSON payload' },
        { status: 400 }
      );
    }

    // Validate required fields
    if (!payload.event || !payload.data) {
      console.error('❌ Invalid payload structure');
      return NextResponse.json(
        { error: 'Invalid payload structure' },
        { status: 400 }
      );
    }

    // Only handle donation events
    if (payload.event !== 'donation.received') {
      console.log(`ℹ️ Ignoring non-donation event: ${payload.event}`);
      return NextResponse.json({ received: true });
    }

    const donation = payload.data;

    // Validate donation data
    if (!donation.id || !donation.donor_name || !donation.amount) {
      console.error('❌ Missing required donation fields');
      return NextResponse.json(
        { error: 'Missing required donation fields' },
        { status: 400 }
      );
    }

    // Check for duplicate donations (idempotency)
    const isDuplicate = await checkDuplicateDonation(donation.id);
    if (isDuplicate) {
      console.log(`ℹ️ Duplicate donation ignored: ${donation.id}`);
      return NextResponse.json({ received: true, duplicate: true });
    }

    // Insert donation into database
    const success = await insertDonation(donation);

    if (!success) {
      return NextResponse.json(
        { error: 'Failed to insert donation' },
        { status: 500 }
      );
    }

    // Log successful webhook processing
    console.log(`✅ Saweria webhook processed successfully: ${donation.id}`);

    return NextResponse.json({
      received: true,
      donation_id: donation.id,
      donor_name: donation.donor_name,
      amount: donation.amount
    });

  } catch (error) {
    console.error('❌ Unexpected error in Saweria webhook:', error);
    return NextResponse.json(
      { error: 'Internal server error' },
      { status: 500 }
    );
  }
}

/**
 * Health check endpoint for monitoring
 */
export async function GET() {
  return NextResponse.json({
    status: 'ok',
    service: 'saweria-webhook',
    timestamp: new Date().toISOString()
  });
}