# GetGarage - Supabase Integration Guide

## 🚀 Setup Instructions

### 1. Database Setup

1. Go to your Supabase project: https://qmfqimhadeyiqmk0zvr.supabase.co
2. Navigate to the **SQL Editor**
3. Copy the entire content from `supabase_schema.sql`
4. Paste it into the SQL Editor and click **Run**
5. This will create all necessary tables, policies, triggers, and indexes

### 2. Authentication Setup

The app now includes:
- ✅ User signup with email/password
- ✅ User login
- ✅ Automatic profile creation on signup
- ✅ Row Level Security (RLS) - users can only see their own data
- ✅ Auth state management with automatic routing

### 3. Database Tables Created

#### `user_profiles`
- Stores garage owner information
- Automatically created when user signs up
- Fields: email, full_name, phone_number, garage_name, garage_address, avatar_url

#### `customers`
- Customer information
- Tracks total jobs and total spent
- Fields: name, phone, email, address, total_jobs, total_spent

#### `vehicles`
- Vehicle information linked to customers
- Fields: vehicle_number, make, model, year, color, vin_number, mileage

#### `jobs`
- Job/service records
- Status tracking: booked, inProgress, completed, cancelled
- Fields: job_code, vehicle_number, vehicle_model, customer_name, customer_phone, description, status, estimated_amount, final_amount

#### `inventory_items`
- Parts and supplies inventory
- Low stock alerts
- Fields: name, description, category, part_number, quantity, min_quantity, unit_price, supplier

#### `estimates`
- Service estimates/quotations
- Fields: estimate_number, customer details, items (JSONB), subtotal, tax, total, status

#### `khatabook_entries`
- Financial ledger entries
- Track credits, debits, payments
- Fields: entry_type, amount, description, payment_method, reference_number

### 4. Features Implemented

✅ **Authentication**
- Login screen with email/password
- Signup screen with garage name
- Auto-redirect based on auth state
- Secure logout functionality

✅ **Data Isolation**
- Each user only sees their own data
- Row Level Security (RLS) enabled on all tables
- User ID automatically attached to all records

✅ **Services Created**
- `SupabaseService` - Core auth and client management
- `JobService` - Complete CRUD for jobs with statistics

### 5. Next Steps to Complete Integration

I've created the foundation. Here's what needs to be done next:

#### A. Create Additional Services (Similar to JobService)
```dart
// lib/services/customer_service.dart
// lib/services/vehicle_service.dart
// lib/services/inventory_service.dart
// lib/services/estimate_service.dart
// lib/services/khatabook_service.dart
```

#### B. Create Riverpod Providers
```dart
// lib/providers/job_provider.dart
// lib/providers/customer_provider.dart
// etc.
```

#### C. Update Screens to Use Real Data
- Dashboard: Show real metrics from database
- Jobs Screen: CRUD operations for jobs
- Customers Screen: CRUD operations for customers
- Vehicles Screen: CRUD operations for vehicles
- Inventory Screen: CRUD operations for inventory
- Estimates Screen: Create and manage estimates
- Khatabook Screen: Financial tracking

#### D. Add Logout Functionality
Update `main_layout.dart` to add a logout button in the drawer.

### 6. How to Run

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run
```

### 7. Testing the App

1. **First Time**: You'll see the login screen
2. **Create Account**: Click "Sign Up" and create an account with:
   - Garage name
   - Email
   - Password
3. **Login**: After signup, login with your credentials
4. **Dashboard**: You'll be redirected to the main app

### 8. Important Notes

⚠️ **Email Verification**: By default, Supabase requires email verification. To disable for testing:
1. Go to Supabase Dashboard → Authentication → Settings
2. Disable "Enable email confirmations"

⚠️ **RLS Policies**: All tables have Row Level Security enabled. Users can only access their own data.

⚠️ **Triggers**: A trigger automatically creates a user profile when someone signs up.

### 9. Current File Structure

```
lib/
├── config/
│   └── supabase_config.dart          # Supabase credentials
├── models/
│   ├── user_profile.dart             # User profile model
│   ├── job.dart                      # Job model with status enum
│   ├── customer.dart                 # Customer model
│   ├── vehicle.dart                  # Vehicle model
│   └── inventory_item.dart           # Inventory model
├── services/
│   ├── supabase_service.dart         # Core Supabase service
│   └── job_service.dart              # Job CRUD operations
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart         # Login UI
│   │   └── signup_screen.dart        # Signup UI
│   └── [existing screens]
└── main.dart                         # Updated with auth routing
```

### 10. Environment Variables (Optional)

For better security, you can move credentials to environment variables:

1. Create `.env` file:
```
SUPABASE_URL=https://qmfqimhadeyiqmk0zvr.supabase.co
SUPABASE_ANON_KEY=sb_publishable_h421Ymjmue6DRN_LBrs9ig_3Susxyy.J
```

2. Add `flutter_dotenv` package
3. Load in `main.dart`

### 11. What's Working Now

✅ User can sign up
✅ User can login
✅ User profile auto-created
✅ Auth state management
✅ Auto-redirect to login if not authenticated
✅ Database schema ready
✅ Job service with full CRUD
✅ All models created

### 12. What Needs Implementation

🔲 Connect dashboard metrics to real data
🔲 Implement job creation dialog
🔲 Implement customer management
🔲 Implement vehicle management
🔲 Implement inventory management
🔲 Implement estimates creation
🔲 Implement khatabook entries
🔲 Add logout button
🔲 Add user profile editing
🔲 Add image upload for avatars

---

## 📝 Quick Start Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# If you need to clean and rebuild
flutter clean
flutter pub get
flutter run
```

## 🔐 Default Test Account

After running the SQL schema, you can create a test account:
- Email: test@getgarage.com
- Password: test123456
- Garage Name: Test Garage

## 📞 Support

If you encounter any issues:
1. Check Supabase logs in the Dashboard
2. Verify RLS policies are enabled
3. Ensure the SQL schema ran successfully
4. Check that your Supabase credentials are correct in `supabase_config.dart`

---

**Created by**: Antigravity AI
**Date**: January 11, 2026
