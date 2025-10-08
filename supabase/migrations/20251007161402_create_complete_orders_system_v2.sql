/*
  # Complete Orders System Schema
  
  ## Overview
  Creates a comprehensive order management system with canvas pages and storage support.
  
  ## 1. New Tables
  
  ### `orders`
  Main orders table to track customer orders
  - `id` (uuid, primary key) - Unique order identifier
  - `order_number` (text, unique) - Human-readable order number (e.g., ORD-20251007-ABC1)
  - `customer_name` (text) - Customer's full name
  - `customer_email` (text) - Customer's email address
  - `package_type` (text) - Selected package (basic or standard)
  - `total_amount` (numeric) - Total order amount in dollars
  - `status` (text) - Order status (pending, in_progress, completed, cancelled)
  - `notes` (text) - Additional order notes and requirements
  - `created_at` (timestamptz) - Order creation timestamp
  - `updated_at` (timestamptz) - Last update timestamp
  
  ### `canvas_pages`
  Stores canvas drawings for each order
  - `id` (uuid, primary key) - Unique page identifier
  - `order_id` (uuid, foreign key) - References orders table
  - `page_number` (integer) - Page sequence number
  - `page_name` (text) - Name/title of the page
  - `image_data` (text) - Base64 encoded image data
  - `layers_data` (jsonb) - Canvas layer information
  - `created_at` (timestamptz) - Page creation timestamp
  
  ## 2. Storage
  
  ### `canvas-images` bucket
  - Public bucket for storing canvas images and uploaded files
  - Accessible without authentication for easy sharing
  
  ## 3. Security
  
  - Row Level Security (RLS) is DISABLED for both tables to allow public submissions
  - This is intentional as the order form needs to be accessible without authentication
  - Storage bucket has public access policies for reading uploaded images
  
  ## 4. Indexes
  
  - Index on `orders.order_number` for fast lookups
  - Index on `orders.customer_email` for customer queries
  - Index on `canvas_pages.order_id` for retrieving all pages of an order
*/

-- Create orders table
CREATE TABLE IF NOT EXISTS orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_number text UNIQUE NOT NULL,
  customer_name text NOT NULL,
  customer_email text NOT NULL,
  package_type text NOT NULL DEFAULT 'basic',
  total_amount numeric(10, 2) NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'pending',
  notes text DEFAULT '',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create canvas_pages table
CREATE TABLE IF NOT EXISTS canvas_pages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  order_id uuid NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  page_number integer NOT NULL DEFAULT 1,
  page_name text NOT NULL DEFAULT 'Untitled Page',
  image_data text,
  layers_data jsonb DEFAULT '[]'::jsonb,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_orders_order_number ON orders(order_number);
CREATE INDEX IF NOT EXISTS idx_orders_customer_email ON orders(customer_email);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_canvas_pages_order_id ON canvas_pages(order_id);

-- Create storage bucket for canvas images
INSERT INTO storage.buckets (id, name, public)
VALUES ('canvas-images', 'canvas-images', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- Drop existing storage policies if they exist
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Public can upload canvas images" ON storage.objects;
  DROP POLICY IF EXISTS "Public can read canvas images" ON storage.objects;
  DROP POLICY IF EXISTS "Public can update canvas images" ON storage.objects;
EXCEPTION
  WHEN undefined_object THEN NULL;
END $$;

-- Storage policies for public access
CREATE POLICY "Public can upload canvas images"
ON storage.objects FOR INSERT
TO public
WITH CHECK (bucket_id = 'canvas-images');

CREATE POLICY "Public can read canvas images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'canvas-images');

CREATE POLICY "Public can update canvas images"
ON storage.objects FOR UPDATE
TO public
USING (bucket_id = 'canvas-images');

-- Update trigger for orders.updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_orders_updated_at ON orders;
CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
