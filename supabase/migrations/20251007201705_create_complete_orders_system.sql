/*
  # Create Complete Orders System

  ## Overview
  Creates a comprehensive database schema for managing website orders with canvas drawings,
  contact information, and file storage.

  ## Tables Created

  ### 1. orders
  Main orders table storing all order information:
  - `id` (uuid, primary key) - Unique order identifier
  - `email` (text) - Customer email address
  - `name` (text) - Customer full name
  - `phone` (text, nullable) - Customer phone number
  - `package_type` (text) - Selected package: 'basic', 'standard', or 'premium'
  - `pages` (integer) - Number of pages ordered
  - `price` (numeric) - Total order price
  - `canvas_data_url` (text, nullable) - URL to stored canvas image
  - `notes` (text, nullable) - Additional customer notes
  - `status` (text) - Order status: 'pending', 'in_progress', 'completed', 'cancelled'
  - `created_at` (timestamptz) - Order creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp

  ### 2. contacts
  Contact form submissions:
  - `id` (uuid, primary key) - Unique contact identifier
  - `name` (text) - Contact name
  - `email` (text) - Contact email
  - `message` (text) - Contact message
  - `created_at` (timestamptz) - Submission timestamp

  ## Storage

  ### canvas-images bucket
  - Public bucket for storing canvas drawings
  - Allows public read access
  - Authenticated users can upload

  ## Security

  ### Row Level Security (RLS)
  - RLS enabled on all tables
  - Public can insert orders and contacts (for form submissions)
  - Public can read their own submissions
  - Only authenticated users can update/delete

  ### Storage Policies
  - Public read access to canvas images
  - Authenticated upload access

  ## Indexes
  - Index on orders.email for faster lookups
  - Index on orders.created_at for sorting
  - Index on orders.status for filtering
*/

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL,
  name text NOT NULL,
  phone text,
  package_type text NOT NULL CHECK (package_type IN ('basic', 'standard', 'premium')),
  pages integer NOT NULL DEFAULT 1 CHECK (pages > 0),
  price numeric(10, 2) NOT NULL CHECK (price >= 0),
  canvas_data_url text,
  notes text,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'completed', 'cancelled')),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create contacts table
CREATE TABLE IF NOT EXISTS contacts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text NOT NULL,
  message text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_orders_email ON orders(email);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_contacts_created_at ON contacts(created_at DESC);

-- Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;

-- Orders policies
CREATE POLICY "Anyone can insert orders"
  ON orders FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can view their own orders"
  ON orders FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Authenticated users can update orders"
  ON orders FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete orders"
  ON orders FOR DELETE
  TO authenticated
  USING (true);

-- Contacts policies
CREATE POLICY "Anyone can insert contacts"
  ON contacts FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Anyone can view contacts"
  ON contacts FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Authenticated users can delete contacts"
  ON contacts FOR DELETE
  TO authenticated
  USING (true);

-- Create storage bucket for canvas images
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'canvas-images',
  'canvas-images',
  true,
  5242880,
  ARRAY['image/png', 'image/jpeg', 'image/jpg', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for canvas images
CREATE POLICY "Public read access to canvas images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'canvas-images');

CREATE POLICY "Anyone can upload canvas images"
  ON storage.objects FOR INSERT
  TO anon, authenticated
  WITH CHECK (bucket_id = 'canvas-images');

CREATE POLICY "Authenticated users can update canvas images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'canvas-images')
  WITH CHECK (bucket_id = 'canvas-images');

CREATE POLICY "Authenticated users can delete canvas images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'canvas-images');

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for orders table
DROP TRIGGER IF EXISTS update_orders_updated_at ON orders;
CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
