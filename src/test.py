from db.database import get_connection, get_cursor

def test_basic_connection():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT version();")
    version = cur.fetchone()
    print("✅ Conexión exitosa. PostgreSQL version:", version[0])
    cur.close()
    conn.close()

def test_with_cursor():
    with get_cursor() as cur:
        cur.execute("SELECT current_database();")
        dbname = cur.fetchone()[0]
        print("✅ Conectado a la base de datos:", dbname)

if __name__ == "__main__":
    test_basic_connection()
    test_with_cursor()
