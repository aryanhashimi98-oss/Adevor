-- Availability table for professionals
-- Add this to your existing schema.sql or run separately

-- Availability table
CREATE TABLE IF NOT EXISTS availability (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  professional_id UUID NOT NULL REFERENCES professionals(id) ON DELETE CASCADE,
  start_time TIMESTAMPTZ NOT NULL,
  end_time TIMESTAMPTZ NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  -- Ensure end_time is after start_time
  CONSTRAINT check_time_order CHECK (end_time > start_time)
);

-- Indexes for availability
CREATE INDEX IF NOT EXISTS idx_availability_professional_id ON availability(professional_id);
CREATE INDEX IF NOT EXISTS idx_availability_start_time ON availability(start_time);
CREATE INDEX IF NOT EXISTS idx_availability_end_time ON availability(end_time);
-- Composite index for efficient overlap queries
CREATE INDEX IF NOT EXISTS idx_availability_time_range ON availability USING GIST (tstzrange(start_time, end_time));

-- Enable Row Level Security
ALTER TABLE availability ENABLE ROW LEVEL SECURITY;

-- RLS Policies for availability
CREATE POLICY "Anyone can view availability"
  ON availability FOR SELECT
  USING (true);

CREATE POLICY "Professionals can manage own availability"
  ON availability FOR ALL
  USING (professional_id IN (
    SELECT id FROM professionals WHERE user_id = auth.uid()
  ));

-- Function to check for overlapping availability slots
CREATE OR REPLACE FUNCTION check_availability_overlap()
RETURNS TRIGGER AS $$
BEGIN
  -- Check if the new availability overlaps with existing ones for the same professional
  IF EXISTS (
    SELECT 1 FROM availability
    WHERE professional_id = NEW.professional_id
      AND id != COALESCE(NEW.id, '00000000-0000-0000-0000-000000000000'::uuid)
      AND (
        (start_time <= NEW.start_time AND end_time > NEW.start_time) OR
        (start_time < NEW.end_time AND end_time >= NEW.end_time) OR
        (start_time >= NEW.start_time AND end_time <= NEW.end_time)
      )
  ) THEN
    RAISE EXCEPTION 'Availability slot overlaps with existing slot';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to prevent overlapping availability
DROP TRIGGER IF EXISTS trigger_check_availability_overlap ON availability;
CREATE TRIGGER trigger_check_availability_overlap
  BEFORE INSERT OR UPDATE ON availability
  FOR EACH ROW EXECUTE FUNCTION check_availability_overlap();

-- Function to get available time slots excluding booked times
CREATE OR REPLACE FUNCTION get_available_slots(
  p_professional_id UUID,
  p_start_date TIMESTAMPTZ,
  p_end_date TIMESTAMPTZ
)
RETURNS TABLE (
  slot_id UUID,
  start_time TIMESTAMPTZ,
  end_time TIMESTAMPTZ
) AS $$
BEGIN
  RETURN QUERY
  WITH booked_ranges AS (
    SELECT 
      tstzrange(selected_time, selected_time + (duration || ' minutes')::interval) AS booked_range
    FROM bookings
    WHERE professional_id = p_professional_id
      AND status IN ('pending', 'confirmed')
      AND selected_time >= p_start_date
      AND selected_time < p_end_date
  ),
  available_slots AS (
    SELECT 
      a.id,
      a.start_time,
      a.end_time,
      tstzrange(a.start_time, a.end_time) AS avail_range
    FROM availability a
    WHERE a.professional_id = p_professional_id
      AND a.start_time >= p_start_date
      AND a.end_time <= p_end_date
  )
  SELECT 
    av.id,
    av.start_time,
    av.end_time
  FROM available_slots av
  WHERE NOT EXISTS (
    SELECT 1 FROM booked_ranges br
    WHERE av.avail_range && br.booked_range
  )
  ORDER BY av.start_time;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Enable Realtime for availability (optional, for instant updates)
-- ALTER PUBLICATION supabase_realtime ADD TABLE availability;


