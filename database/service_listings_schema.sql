-- Service Listings table - Professionals post their services here
-- Add this to your existing schema.sql or run separately

-- Service listings table
CREATE TABLE IF NOT EXISTS service_listings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC(10, 2) NOT NULL, -- Fixed price or hourly rate
  price_type TEXT NOT NULL DEFAULT 'hourly' CHECK (price_type IN ('hourly', 'fixed')),
  duration INTEGER, -- Duration in minutes (for fixed price services)
  location TEXT,
  photos TEXT[],
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'sold_out')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for service listings
CREATE INDEX IF NOT EXISTS idx_service_listings_professional_id ON service_listings(professional_id);
CREATE INDEX IF NOT EXISTS idx_service_listings_category ON service_listings(category);
CREATE INDEX IF NOT EXISTS idx_service_listings_status ON service_listings(status);
CREATE INDEX IF NOT EXISTS idx_service_listings_created_at ON service_listings(created_at);

-- Enable Row Level Security
ALTER TABLE service_listings ENABLE ROW LEVEL SECURITY;

-- RLS Policies for service listings
CREATE POLICY "Anyone can view active listings"
  ON service_listings FOR SELECT
  USING (status = 'active' OR professional_id IN (
    SELECT id FROM professionals WHERE user_id = auth.uid()
  ));

CREATE POLICY "Professionals can create listings"
  ON service_listings FOR INSERT
  WITH CHECK (professional_id IN (
    SELECT id FROM professionals WHERE user_id = auth.uid()
  ));

CREATE POLICY "Professionals can update own listings"
  ON service_listings FOR UPDATE
  USING (professional_id IN (
    SELECT id FROM professionals WHERE user_id = auth.uid()
  ));

CREATE POLICY "Professionals can delete own listings"
  ON service_listings FOR DELETE
  USING (professional_id IN (
    SELECT id FROM professionals WHERE user_id = auth.uid()
  ));

-- Update bookings table to reference service_listings instead of advice_requests
-- Note: You may want to keep request_id for backward compatibility or migrate
ALTER TABLE bookings 
  ADD COLUMN IF NOT EXISTS listing_id UUID REFERENCES service_listings(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_bookings_listing_id ON bookings(listing_id);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_service_listing_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update updated_at
DROP TRIGGER IF EXISTS trigger_update_service_listing_updated_at ON service_listings;
CREATE TRIGGER trigger_update_service_listing_updated_at
  BEFORE UPDATE ON service_listings
  FOR EACH ROW
  EXECUTE FUNCTION update_service_listing_updated_at();


