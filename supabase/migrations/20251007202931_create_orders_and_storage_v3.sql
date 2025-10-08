/*
  # Create Orders System with Storage

  1. New Tables
    - `orders`
      - `id` (uuid, primary key)
      - `customer_name` (text, required)
      - `customer_email` (text, required)
      - `customer_phone` (text, optional)
      - `website_type` (text, required) - type of website ordered
      - `pages_count` (integer, default 1) - number of pages
      - `package_tier` (text, required) - Basic/Standard/Premium
      - `sketch_url` (text, optional) - URL to uploaded sketch
      - `additional_notes` (text, optional)
      - `status` (text, default 'pending') - pending/in_progress/completed
      - `created_at` (timestamptz, default now())
      - `updated_at` (timestamptz, default now())

  2. Storage
    - Create `sketches` bucket for storing canvas drawings
    - Enable public access for uploaded sketches

  3. Security
    - Disable RLS on orders table for public form submissions
    - Set up storage policies for public uploads and reads
*/

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  customer_phone text,
  website_type text NOT NULL,
  pages_count integer DEFAULT 1,
  package_tier text NOT NULL,
  sketch_url text,
  additional_notes text,
  status text DEFAULT 'pending',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Disable RLS for public access (form submissions)
ALTER TABLE orders DISABLE ROW LEVEL SECURITY;

-- Create storage bucket for sketches
INSERT INTO storage.buckets (id, name, public)
VALUES ('sketches', 'sketches', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- Storage policies for public upload and read
CREATE POLICY "Public can upload sketches"
  ON storage.objects
  FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'sketches');

CREATE POLICY "Public can read sketches"
  ON storage.objects
  FOR SELECT
  TO public
  USING (bucket_id = 'sketches');

CREATE POLICY "Public can update own sketches"
  ON storage.objects
  FOR UPDATE
  TO public
  USING (bucket_id = 'sketches')
  WITH CHECK (bucket_id = 'sketches');

CREATE POLICY "Public can delete sketches"
  ON storage.objects
  FOR DELETE
  TO public
  USING (bucket_id = 'sketches');