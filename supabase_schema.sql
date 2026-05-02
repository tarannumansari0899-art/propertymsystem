-- Properties table
CREATE TABLE properties (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  type TEXT NOT NULL, -- Apartment, House, Commercial, etc.
  units INTEGER DEFAULT 1,
  status TEXT DEFAULT 'Available', -- Available, Occupied, Maintenance
  image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tenants table
CREATE TABLE tenants (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  property_id UUID REFERENCES properties(id) ON DELETE SET NULL,
  full_name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  lease_start DATE,
  lease_end DATE,
  rent_amount DECIMAL(12, 2) NOT NULL,
  status TEXT DEFAULT 'Active', -- Active, Past
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Rent Payments table
CREATE TABLE rent_payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id UUID REFERENCES tenants(id) ON DELETE CASCADE,
  property_id UUID REFERENCES properties(id) ON DELETE CASCADE,
  amount DECIMAL(12, 2) NOT NULL,
  payment_date DATE DEFAULT CURRENT_DATE,
  payment_method TEXT, -- Cash, Bank Transfer, Card
  status TEXT DEFAULT 'Paid', -- Paid, Pending, Overdue
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security (RLS)
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
ALTER TABLE tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE rent_payments ENABLE ROW LEVEL SECURITY;

-- Policies for properties
CREATE POLICY "Users can manage their own properties"
ON properties FOR ALL
TO authenticated
USING (auth.uid() = owner_id);

-- Policies for tenants
CREATE POLICY "Users can manage their own tenants"
ON tenants FOR ALL
TO authenticated
USING (auth.uid() = owner_id);

-- Policies for rent_payments
CREATE POLICY "Users can manage their own payments"
ON rent_payments FOR ALL
TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM properties 
    WHERE properties.id = rent_payments.property_id 
    AND properties.owner_id = auth.uid()
  )
);
