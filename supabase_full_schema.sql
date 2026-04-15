-- FULL TAXCALM SCHEMA for Supabase
-- Paste into Supabase SQL Editor (Dashboard > SQL)

-- 1. Extensions
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS uuid-ossp;

-- 2. USERS table (Auth integration)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT DEFAULT 'user',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Core Tables (from init_database())
CREATE TABLE customers (
  id BIGSERIAL PRIMARY KEY,
  customer_code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  gstin TEXT,
  pan_number TEXT,
  billing_address TEXT,
  shipping_address TEXT,
  city TEXT,
  state TEXT,
  state_code TEXT,
  pincode TEXT,
  payment_terms TEXT DEFAULT 'Net30',
  credit_limit NUMERIC(15,2) DEFAULT 0,
  opening_balance NUMERIC(15,2) DEFAULT 0,
  current_balance NUMERIC(15,2) DEFAULT 0,
  status TEXT DEFAULT 'Active',
  user_id UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Invoices (abridged - full 15 tables in TODO.md)
CREATE TABLE invoices (
  id BIGSERIAL PRIMARY KEY,
  invoice_number TEXT UNIQUE NOT NULL,
  customer_id BIGINT REFERENCES customers(id),
  invoice_date TIMESTAMPTZ DEFAULT NOW(),
  -- ... full fields from db_config.py
);

-- RAG pgvector
CREATE TABLE rag_documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  doc_id TEXT NOT NULL,
  content TEXT,
  metadata JSONB,
  embedding VECTOR(384),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX rag_hnsw ON rag_documents USING hnsw (embedding vector_cosine_ops);

-- Match function for RAG search
CREATE OR REPLACE FUNCTION match_documents (
  query_embedding VECTOR(384),
  match_threshold FLOAT,
  match_count INT
)
RETURNS TABLE (
  id UUID,
  content TEXT,
  metadata JSONB,
  similarity FLOAT
)
LANGUAGE SQL STABLE
AS $$
  SELECT 
    rag_documents.id,
    rag_documents.content,
    rag_documents.metadata,
    1 - (rag_documents.embedding <=> query_embedding) AS similarity
  FROM rag_documents
  WHERE 1 - (rag_documents.embedding <=> query_embedding) > match_threshold
  ORDER BY rag_documents.embedding <=> query_embedding
  LIMIT match_count;
$$;

-- Test data
INSERT INTO users (username, email, password_hash) VALUES ('test', 'test@example.com', 'hash') ON CONFLICT DO NOTHING;
INSERT INTO customers (customer_code, name) VALUES ('CUST001', 'Test Corp') ON CONFLICT DO NOTHING;

-- Verify
SELECT 'Setup complete' AS status;
SELECT COUNT(*) FROM customers;

