# 🔑 How to Get the Correct Supabase Keys

## ⚠️ IMPORTANT: You're Using the Wrong Key!

The **Publishable API Key** shown in your screenshot is NOT the same as the **anon key** needed for authentication.

---

## 📋 Steps to Get the Correct Keys

### 1. Go to Supabase Dashboard
https://supabase.com/dashboard

### 2. Select Your Project
Click on your project: **qmfqimhadeyiqmk0zvr**

### 3. Go to Project Settings
- Click the **Settings** icon (gear icon) in the left sidebar
- Click **API**

### 4. Find the Keys Section
You'll see two important keys:

#### **Project URL**
```
https://qmfqimhadeyiqmk0zvr.supabase.co
```
✅ This is correct in your config

#### **anon public** (or **anon key**)
This is a LONG JWT token that looks like:
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFtZnFpbWhhZGV5aXFtazB6dnIiLCJyb2xlIjoiYW5vbiIsImlhdCI6MTczNjI0NTIyMCwiZXhwIjoyMDUxODIxMjIwfQ.XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

**This is what you need!** Not the `sb_publishable_` key.

---

## 🎯 Where to Find It

In the Supabase Dashboard → Settings → API:

1. Look for **Project API keys** section
2. Find the key labeled **anon** or **anon public**
3. It will be a very long string (200+ characters)
4. It starts with `eyJ...`
5. Click the **Copy** button next to it

---

## 📝 Update Your Config

Once you have the correct **anon** key:

1. Open `lib/config/supabase_config.dart`
2. Replace the `supabaseAnonKey` value with the key you copied
3. Save the file
4. Restart the app (press `R` in terminal)

---

## 🔍 How to Verify

The correct anon key:
- ✅ Starts with `eyJ`
- ✅ Is very long (200+ characters)
- ✅ Has three parts separated by dots (`.`)
- ✅ Is labeled as **anon** or **anon public** in Supabase

The wrong key (what you have now):
- ❌ Starts with `sb_publishable_`
- ❌ Is shorter
- ❌ Won't work for authentication

---

## 📸 Screenshot Guide

Go to: **Supabase Dashboard → Settings → API**

Look for this section:
```
Project API keys
├── anon public     ← THIS ONE! (Copy this)
└── service_role    ← Don't use this (it's secret)
```

---

## ⚡ Quick Fix

1. **Go to**: https://supabase.com/dashboard/project/qmfqimhadeyiqmk0zvr/settings/api
2. **Find**: "anon public" key
3. **Copy**: The entire key (it's very long!)
4. **Paste**: Into `supabase_config.dart` as `supabaseAnonKey`
5. **Save** the file
6. **Restart**: Press `R` in Flutter terminal

---

**After you get the correct key, let me know and I'll help you update the config!**
