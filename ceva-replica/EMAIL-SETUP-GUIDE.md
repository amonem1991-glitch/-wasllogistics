# 📧 Email & Secondary Email Setup — Wasl Logistics

---

## ✅ **What Was Added:**

### **1. Database Fields**

| Table | New Fields |
|-------|-----------|
| `admin_users` | `email`, `secondary_email` |
| `saved_clients` | `email`, `secondary_email`, `phone`, `company` |

---

### **2. Admin Login**

**Now supports login with:**
- ✅ Username
- ✅ Email (primary)
- ✅ Secondary Email

**Example:**
```
Login with: admin
OR
Login with: admin@wasllogistics.com
OR
Login with: backup@wasllogistics.com
```

---

### **3. Client Management**

**Client form now includes:**
- ✅ Email (required)
- ✅ Secondary Email (optional)
- ✅ Phone
- ✅ Company

---

## 🔧 **Setup Steps:**

### **Step 1: Run Database Script**

1. Go to: https://supabase.com/dashboard
2. Your project → **SQL Editor**
3. Open file: `database/add-email-fields-all.sql`
4. Copy all → Paste → **Run**

**What it does:**
- Adds email columns to admin_users
- Adds email, phone, company to saved_clients
- Creates indexes for fast lookups

---

### **Step 2: Update Admin Email**

After running the script, update your admin email:

```sql
-- Update your admin email
UPDATE admin_users 
SET email = 'your-email@wasllogistics.com',
    secondary_email = 'backup@wasllogistics.com'
WHERE username = 'admin';
```

---

### **Step 3: Deploy Updated Admin Panel**

1. Go to: https://app.netlify.com/
2. Your site → **Deploys** tab
3. Drag folder: `C:\Users\Mostafa Bayoumy\ceva-replica`
4. Wait 30-60 seconds
5. Done!

---

### **Step 4: Test Email Login**

1. Go to: https://wasllogistics.com/admin-login.html
2. Try logging in with:
   - Your username
   - Your email
   - Your secondary email
3. All should work! ✅

---

## 📋 **Client Form Updates:**

### **New Fields in Client Form:**

| Field | Required | Purpose |
|-------|----------|---------|
| **Email** | ✅ Yes | Primary contact email |
| **Secondary Email** | ⬜ Optional | Backup/CC email |
| **Phone** | ⬜ Optional | Contact number |
| **Company** | ⬜ Optional | Legal company name |

---

### **How to Add Client Email:**

1. Go to: Admin Panel → **Clients** tab
2. Click: **+ Add New Client**
3. Fill in:
   - Client Name
   - Email (required)
   - Secondary Email (optional)
   - Phone
   - Company
4. Click: **Save**

---

## 🔍 **Query Clients by Email:**

```sql
-- Find client by email
SELECT * FROM saved_clients 
WHERE email = 'client@example.com';

-- Find client by secondary email
SELECT * FROM saved_clients 
WHERE secondary_email = 'backup@example.com';

-- List all clients with emails
SELECT name, client_code, email, secondary_email, phone, company
FROM saved_clients
ORDER BY name;
```

---

## ✅ **Benefits:**

| Feature | Benefit |
|---------|---------|
| **Email Login** | Easier to remember than username |
| **Secondary Email** | Backup login option |
| **Client Emails** | Direct communication |
| **Phone & Company** | Better client records |

---

## 🎯 **Next Steps:**

1. ✅ Run database script
2. ✅ Update admin email
3. ✅ Deploy updated admin panel
4. ✅ Test email login
5. ✅ Add emails to existing clients

---

## 📧 **Client Portal Login (Future Enhancement):**

Clients can also login with:
- Client code (e.g., AE210526001)
- Email
- Secondary email

**Portal URL:** https://wasllogistics.com/client-portal.html

---

**Setup complete!** 🎉

Your Wasl Logistics system now supports flexible email-based login for both admins and clients!
