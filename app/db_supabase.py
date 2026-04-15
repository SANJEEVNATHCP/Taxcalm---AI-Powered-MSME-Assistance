from supabase import create_client, Client
import os
from typing import Dict, List, Any
import json

class SupabaseDB:
    def __init__(self):
        self.url = 'https://axsgritgcuqvwacdwrbx.supabase.co'
        self.anon_key = os.getenv('SUPABASE_ANON_KEY')
        self.service_key = os.getenv('SUPABASE_SERVICE_ROLE_KEY')
        self.client = create_client(self.url, self.anon_key)
    
    def get_connection(self) -> Client:
        '''Backward compatible - return client'''
        return self.client
    
    def execute(self, sql: str, params: List = []) -> List[Dict[str, Any]]:
        '''Raw SQL via RPC (create in Supabase)'''
        return self.client.rpc('execute_sql', {'query': sql, 'params': json.dumps(params)}).execute()
    
    def table_select(self, table: str, filters: Dict = None) -> List[Dict]:
        '''Supabase table select'''
        query = self.client.table(table).select('*')
        if filters:
            query = query.eq(**filters).execute()
        return query.data
    
    def test_connection(self) -> bool:
        try:
            self.client.table('pg_class').select('relname').limit(1).execute()
            return True
        except:
            return False

db_supabase = SupabaseDB()

