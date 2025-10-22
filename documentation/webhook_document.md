# Saweria Webhook Documentation

## Overview
This document describes the Saweria webhook endpoint implementation for receiving and processing donation notifications.

## Endpoint

### URL
```
POST /api/saweria/webhook
```

### Headers Required
- `saweria-signature` or `x-saweria-signature`: HMAC SHA256 signature of the payload
- `Content-Type: application/json`

### Environment Variables Required
- `SUPABASE_URL`: Your Supabase project URL
- `SUPABASE_SERVICE_KEY`: Your Supabase service role key (for server operations)
- `SAWERIA_WEBHOOK_SECRET`: Secret key for validating webhook signatures

## Webhook Payload Format

### Expected Structure
```json
{
  "event": "donation.received",
  "data": {
    "id": "unique-donation-id-from-saweria",
    "donor_name": "John Doe",
    "amount": 50000,
    "message": "Good luck with your project!",
    "timestamp": "2024-01-15T10:30:00Z",
    "payment_method": "gopay",
    "email": "john@example.com",
    "phone": "+628123456789"
  },
  "signature": "hmac-sha256-signature"
}
```

### Data Fields
- `id`: Unique donation identifier from Saweria (used for idempotency)
- `donor_name`: Name of the donor
- `amount`: Donation amount in Indonesian Rupiah (IDR)
- `message`: Optional message from the donor
- `timestamp`: When the donation was made (ISO 8601 format)
- `payment_method`: Optional payment method used
- `email`: Optional donor email
- `phone`: Optional donor phone number

## Security Features

### Signature Validation
The webhook validates incoming requests using HMAC SHA256 signatures:

1. **Generate expected signature**: HMAC-SHA256(webhook_secret, raw_payload)
2. **Compare with received signature**: Timing-safe comparison
3. **Reject if signatures don't match**: Returns 401 Unauthorized

### Idempotency Check
Prevents duplicate donations using the Saweria donation ID:

1. Check if donation ID already exists in database
2. If exists, ignore and return success
3. If not exists, proceed with insertion

## Processing Flow

1. **Validate Request**: Check signature and required headers
2. **Parse Payload**: Parse JSON and validate structure
3. **Check Event Type**: Only process `donation.received` events
4. **Validate Data**: Ensure required fields are present
5. **Idempotency Check**: Prevent duplicate donations
6. **Insert to Database**: Store donation with `processed = false`
7. **Return Response**: Success with donation details

## Error Handling

### HTTP Status Codes
- `200`: Success
- `400`: Bad Request (invalid payload, missing fields)
- `401`: Unauthorized (invalid/missing signature)
- `500`: Internal Server Error (database issues)

### Error Response Format
```json
{
  "error": "Error description"
}
```

### Success Response Format
```json
{
  "received": true,
  "donation_id": "unique-donation-id",
  "donor_name": "John Doe",
  "amount": 50000
}
```

## Database Integration

### Inserted Data
Webhook inserts data into the `donations` table with:

```sql
INSERT INTO donations (
  id,
  donor_name,
  amount,
  message,
  timestamp,
  processed
) VALUES (
  'saweria-donation-id',
  'John Doe',
  50000,
  'Good luck!',
  '2024-01-15T10:30:00Z',
  false
);
```

### Automatic Leaderboard Update
The PostgreSQL trigger automatically updates the `leaderboard` table when donations are inserted.

## Testing

### Local Testing
Use tools like ngrok or localtunnel to expose your local server:

```bash
# Install ngrok
npm install -g ngrok

# Start your Next.js app
npm run dev

# Expose port 3000
ngrok http 3000

# Use the ngrok URL in Saweria webhook settings
```

### Test Payload
```bash
curl -X POST http://localhost:3000/api/saweria/webhook \
  -H "Content-Type: application/json" \
  -H "saweria-signature: test-signature" \
  -d '{
    "event": "donation.received",
    "data": {
      "id": "test-donation-123",
      "donor_name": "Test User",
      "amount": 25000,
      "message": "Test donation",
      "timestamp": "2024-01-15T10:30:00Z"
    }
  }'
```

### Health Check
```bash
curl http://localhost:3000/api/saweria/webhook
```

Response:
```json
{
  "status": "ok",
  "service": "saweria-webhook",
  "timestamp": "2024-01-15T10:30:00Z"
}
```

## Monitoring and Logs

### Log Messages
- `✅ Donation inserted: Name - Rp Amount`
- `ℹ️ Duplicate donation ignored: ID`
- `❌ Error messages` for various failure scenarios

### Recommended Monitoring
1. Monitor HTTP 5xx errors (indicates database issues)
2. Monitor HTTP 401 errors (indicates signature validation issues)
3. Track webhook processing time
4. Set up alerts for webhook failures

## Production Considerations

### Environment Setup
```bash
# .env.local
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_KEY=your-service-role-key
SAWERIA_WEBHOOK_SECRET=your-webhook-secret
```

### Saw Configuration
1. Configure Saweria webhook URL to point to your deployed endpoint
2. Set up webhook secret in Saweria dashboard
3. Add the same secret to your environment variables

### Security Best Practices
1. Always validate signatures
2. Use HTTPS in production
3. Keep webhook secret secure
4. Monitor for unusual activity
5. Implement rate limiting if needed

## Troubleshooting

### Common Issues

#### Invalid Signature
- Check webhook secret matches between Saweria and your environment
- Ensure you're using the correct signature header
- Verify the signature validation algorithm

#### Database Insert Failures
- Check Supabase credentials are correct
- Verify database schema exists
- Check RLS policies allow service role operations

#### Duplicate Donations
- Ensure Saweria provides unique donation IDs
- Check idempotency logic is working correctly
- Verify database constraints on the id field

### Debug Mode
For debugging, you can temporarily log the raw payload and signature:

```typescript
console.log('Raw payload:', body);
console.log('Received signature:', signature);
console.log('Expected signature:', expectedSignature);
```

Remember to remove debug logs in production!