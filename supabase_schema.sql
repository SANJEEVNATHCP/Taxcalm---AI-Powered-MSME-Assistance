-- Supabase Schema Migration for TaxCalm
-- Run this in Supabase SQL Editor

-- 1. Enable pgvector for RAG
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. Core Tables (copy from db_config.py init_database())
CREATE TABLE IF NOT EXISTS customers (
  id BIGSERIAL PRIMARY KEY,
  customer_code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  email TEXT,
  -- ... full schema (paste from init_database() customers table)
);

-- 3. RAG Table (pgvector)
CREATE TABLE rag_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  doc_id TEXT NOT NULL,
  content TEXT,
  metadata JSONB,
  embedding VECTOR(384),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX ON rag_documents USING hnsw (embedding vector_cosine_ops);

-- 4. Test insert
INSERT INTO customers (customer_code, name, created_at) VALUES ('TEST001', 'Test Customer', NOW());

SELECT * FROM customers;

