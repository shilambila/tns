type Primitive = string | number | boolean | null;
type Row = Record<string, unknown>;

type QueryOptions = {
  table: string;
  method: 'SELECT' | 'INSERT' | 'UPDATE' | 'DELETE';
  filters: Array<{ op: string; column: string; value: Primitive | Primitive[] }>;
  orderBy?: { column: string; ascending: boolean };
  limitCount?: number;
  rangeStart?: number;
  rangeEnd?: number;
  payload?: Row | Row[];
  selectClause?: string;
};

type QueryResult<T = any> = { data: T | null; error: any; count?: number | null };

const API_BASE = (import.meta as any)?.env?.VITE_MYSQL_API_BASE || '/api/mysql';

class MySQLQueryBuilder {
  private q: QueryOptions;

  constructor(table: string) {
    this.q = { table, method: 'SELECT', filters: [] };
  }

  select(columns = '*') { this.q.method = 'SELECT'; this.q.selectClause = columns; return this; }
  insert(payload: Row | Row[]) { this.q.method = 'INSERT'; this.q.payload = payload; return this; }
  update(payload: Row) { this.q.method = 'UPDATE'; this.q.payload = payload; return this; }
  upsert(payload: Row | Row[]) { this.q.method = 'INSERT'; this.q.payload = payload; return this; }
  delete() { this.q.method = 'DELETE'; return this; }

  eq(column: string, value: Primitive) { this.q.filters.push({ op: 'eq', column, value }); return this; }
  neq(column: string, value: Primitive) { this.q.filters.push({ op: 'neq', column, value }); return this; }
  gt(column: string, value: Primitive) { this.q.filters.push({ op: 'gt', column, value }); return this; }
  gte(column: string, value: Primitive) { this.q.filters.push({ op: 'gte', column, value }); return this; }
  lt(column: string, value: Primitive) { this.q.filters.push({ op: 'lt', column, value }); return this; }
  lte(column: string, value: Primitive) { this.q.filters.push({ op: 'lte', column, value }); return this; }
  like(column: string, value: Primitive) { this.q.filters.push({ op: 'like', column, value }); return this; }
  ilike(column: string, value: Primitive) { this.q.filters.push({ op: 'ilike', column, value }); return this; }
  in(column: string, value: Primitive[]) { this.q.filters.push({ op: 'in', column, value }); return this; }
  not(column: string, _operator: string, value: Primitive) { this.q.filters.push({ op: 'not', column, value }); return this; }
  or(_expr: string) { return this; }

  order(column: string, opts?: { ascending?: boolean }) { this.q.orderBy = { column, ascending: opts?.ascending ?? true }; return this; }
  limit(count: number) { this.q.limitCount = count; return this; }
  range(from: number, to: number) { this.q.rangeStart = from; this.q.rangeEnd = to; return this; }
  single() { return this.limit(1); }
  maybeSingle() { return this.limit(1); }

  private async execute(): Promise<QueryResult> {
    try {
      const res = await fetch(`${API_BASE}/query`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(this.q),
      });
      const json = await res.json().catch(() => ({}));
      if (!res.ok) return { data: null, error: json?.error || `HTTP ${res.status}` };
      return { data: json?.data ?? null, error: null, count: json?.count ?? null };
    } catch (error) {
      return { data: null, error };
    }
  }

  then<TResult1 = QueryResult, TResult2 = never>(
    onfulfilled?: ((value: QueryResult) => TResult1 | PromiseLike<TResult1>) | null,
    onrejected?: ((reason: any) => TResult2 | PromiseLike<TResult2>) | null
  ): Promise<TResult1 | TResult2> {
    return this.execute().then(onfulfilled as any, onrejected as any);
  }
}

const auth = {
  getSession: async () => ({ data: { session: null }, error: null }),
  getUser: async () => ({ data: { user: null }, error: null }),
  signInWithPassword: async (payload: any) => {
    const res = await fetch(`${API_BASE}/auth/sign-in`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload),
    });
    const data = await res.json().catch(() => ({}));
    return { data, error: res.ok ? null : data?.error || 'Sign in failed' };
  },
  signUp: async (payload: any) => {
    const res = await fetch(`${API_BASE}/auth/sign-up`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload),
    });
    const data = await res.json().catch(() => ({}));
    return { data, error: res.ok ? null : data?.error || 'Sign up failed' };
  },
  signOut: async () => ({ error: null }),
};

const storage = {
  from: (_bucket: string) => ({
    upload: async (_path: string, _file: File) => ({ data: null, error: 'Implement upload endpoint in MySQL API' }),
    getPublicUrl: (_path: string) => ({ data: { publicUrl: '' } }),
  }),
};

const channel = (_name: string) => ({
  on: (_event: string, _filter: any, _cb: any) => channel(_name),
  subscribe: () => ({ unsubscribe: () => undefined }),
});

export const mysqlClient = {
  from: (table: string) => new MySQLQueryBuilder(table),
  auth,
  storage,
  channel,
  removeChannel: (_ch: any) => undefined,
};
