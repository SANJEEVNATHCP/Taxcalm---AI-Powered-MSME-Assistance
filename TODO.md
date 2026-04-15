# Supabase Migration TODO - TaxCalm

## Phase 1: Setup (70% Complete)
- [x] Install deps (supabase, pgvector, asyncpg)
- [ ] Add keys to .env
- [x] Create db_supabase.py
- [ ] Test connection (test_supabase.py)

## Phase 2: Schema (Tables + pgvector)
```
SQL Editor → Copy init_database() schema
Enable pgvector extension
CREATE rag_documents table (384-dim vectors)
```

## Phase 3: Code Migration
| File | Status |
|------|--------|
| db_config.py | Update get_db_connection() |
| rag_system.py | Chroma → Supabase pgvector |
| auth_routes.py | Cursor → supabase.table('users') |
| finance_router.py | Raw SQL → supabase.rpc() |

## Phase 4: Test & Deploy
- [ ] Migrate data (finance.db → Supabase)
- [ ] Test /api/rag/status
- [ ] RLS policies
- [ ] Deploy unified_server.py

