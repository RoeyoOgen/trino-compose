import trino
import time
import argparse
import random

def run_queries(tag, count, sleep_time):
    print(f"Connecting to Trino for tag: {tag}...")
    
    # Connect as 'admin' to simulate a user
    conn = trino.dbapi.connect(
        host='localhost',
        port=8081,
        user='admin',
        catalog='tpch',
        schema='sf1',
        session_properties={
            'client_tags': tag
        }
    )
    
    cur = conn.cursor()
    
    queries = [
        "SELECT count(*) FROM lineitem",
        "SELECT sum(totalprice) FROM orders",
        "SELECT nationkey, count(*) FROM customer GROUP BY nationkey",
        "SELECT * FROM lineitem LIMIT 100",
        "SELECT partkey, count(*) FROM lineitem WHERE shipdate > '1995-01-01' GROUP BY partkey LIMIT 50"
    ]
    
    for i in range(count):
        query = random.choice(queries)
        print(f"[{i+1}/{count}] Executing: {query} (Tag: {tag})")
        try:
            cur.execute(query)
            rows = cur.fetchall()
            print(f"  Result: {len(rows)} rows")
        except Exception as e:
            print(f"  Error: {e}")
        
        if i < count - 1:
            time.sleep(sleep_time)

    cur.close()
    conn.close()

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description='Trino Load Generator')
    parser.add_argument('--tag', type=str, required=True, help='Client tag (e.g., tag_g1_c1_gc3)')
    parser.add_argument('--count', type=int, default=10, help='Number of queries to run')
    parser.add_argument('--sleep', type=float, default=1.0, help='Sleep time between queries (seconds)')
    
    args = parser.parse_args()
    
    run_queries(args.tag, args.count, args.sleep)
