# Wasl Logistics — Cloudflare Rate Limiting Setup

## Purpose
Protect your Supabase API from abuse by limiting requests per minute.

---

## Step 1: Add Cloudflare (Free)

1. Go to https://dash.cloudflare.com/sign-up
2. Add your domain (e.g., `wasl-logistics.com`)
3. Update nameservers at your domain registrar
4. Wait for DNS propagation (5-10 minutes)

---

## Step 2: Create Rate Limiting Rules

### Rule 1: Limit API Requests (General)
```
Field: URI Path
Operator: contains
Value: /rest/v1/

Then: Block for 1 minute
When: Requests > 100 per 1 minute
```

### Rule 2: Stricter Limit on Write Operations
```
Field: URI Path
Operator: contains
Value: /rest/v1/

AND

Field: Method
Operator: in
Value: POST, PUT, PATCH, DELETE

Then: Block for 5 minutes
When: Requests > 30 per 1 minute
```

### Rule 3: Protect Admin Login
```
Field: URI Path
Operator: contains
Value: /admin-login.html

Then: Challenge (CAPTCHA)
When: Requests > 10 per 5 minutes
```

---

## Step 3: Enable Bot Fight Mode (Free)

1. Go to **Security** → **Bots**
2. Enable **Bot Fight Mode**
3. This blocks automated attacks

---

## Step 4: Add WAF Rules (Optional)

### Block Suspicious Countries (if needed)
```
Rule: Block requests from countries you don't serve
Action: Block or Challenge
```

### Block Known Bad IPs
```
Rule: IP Address is in list
Action: Block
```

---

## Testing

After setup, test your rate limits:
```bash
# Run this in browser console on your site:
for(let i=0; i<150; i++) {
  fetch('/rest/v1/shipments?limit=1')
    .then(r => console.log(i, r.status))
    .catch(e => console.error(i, e));
}
```

After 100 requests, you should see `429 Too Many Requests`.

---

## Monitoring

1. Go to **Analytics** → **Security** in Cloudflare dashboard
2. Monitor blocked requests
3. Adjust limits if legitimate users are affected

---

## Cost
- **Free Plan:** Includes rate limiting (1 rule), Bot Fight Mode
- **Pro Plan ($20/mo):** 5 rate limiting rules, advanced bot protection
- **Business Plan ($200/mo):** Unlimited rules, priority support

**Free plan is sufficient for most use cases.**
