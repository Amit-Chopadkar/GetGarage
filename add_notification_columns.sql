-- Add notification preferences to user_profiles table
-- Run this in Supabase SQL Editor

ALTER TABLE user_profiles 
ADD COLUMN IF NOT EXISTS notification_job_updates BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS notification_low_stock BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS notification_payment_reminders BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS notification_whatsapp BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS whatsapp_number TEXT,
ADD COLUMN IF NOT EXISTS whatsapp_api_key TEXT;

-- Update existing rows to have default values
UPDATE user_profiles 
SET 
  notification_job_updates = COALESCE(notification_job_updates, true),
  notification_low_stock = COALESCE(notification_low_stock, true),
  notification_payment_reminders = COALESCE(notification_payment_reminders, true),
  notification_whatsapp = COALESCE(notification_whatsapp, false)
WHERE notification_job_updates IS NULL;
