import os
import time
import psycopg2

DATABASE_URL = os.environ.get("DATABASE_URL", "postgresql://postgres:postgres@postgres-service:5432/todolist")

def run_migrations():
    for attempt in range(10):
        try:
            conn = psycopg2.connect(DATABASE_URL)
            cur = conn.cursor()
            cur.execute('''
                CREATE TABLE IF NOT EXISTS tasks (
                    id SERIAL PRIMARY KEY,
                    title VARCHAR(255) NOT NULL,
                    done BOOLEAN DEFAULT FALSE,
                    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                );
            ''')
            conn.commit()
            cur.close()
            conn.close()
            print("Migração concluída com sucesso!")
            return
        except Exception as e:
            print(f"Aguardando banco de dados ({attempt+1}/10): {e}")
            time.sleep(3)
    raise RuntimeError("Não foi possível conectar ao banco para executar a migração.")

if __name__ == "__main__":
    run_migrations()
