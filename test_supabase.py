import os
from app.db_supabase import SupabaseDB

def test_connection():
    db = SupabaseDB()
    if db.test_connection():
        print('✅ Supabase Connected!')
        # Test table list
        tables = db.table_select('pg_class', {'relkind': 'r'})
        print(f'📊 Tables found: {len(tables)}')
        return True
    else:
        print('❌ Connection Failed')
        return False

if __name__ == '__main__':
    test_connection()

