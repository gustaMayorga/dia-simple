from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base
from sqlalchemy.orm import sessionmaker
from dotenv import load_dotenv
import os
import urllib.parse

# Construir la ruta absoluta al archivo .env
env_path = os.path.join(os.path.dirname(__file__), '.env')

# Cargar variables de entorno desde .env, sobreescribiendo las del sistema
load_dotenv(dotenv_path=env_path, encoding='utf-8', override=True)

# --- CONEXIÓN ROBUSTA Y A PRUEBA DE ERRORES ---
# Se usa "or ''" para asegurar que si la variable no existe, se use una cadena vacía y no un valor nulo.
db_user = os.getenv("DB_USER") or ''
db_password_raw = os.getenv("DB_PASSWORD") or ''
db_host = os.getenv("DB_HOST") or 'localhost'
db_port = os.getenv("DB_PORT") or '5432'
db_name = os.getenv("DB_NAME") or ''

# Imprimir variables de entorno para depuración
print(f"DEBUG: DB_USER={db_user}")
print(f"DEBUG: DB_PASSWORD={'*' * len(db_password_raw)}") # No imprimir la contraseña real
print(f"DEBUG: DB_HOST={db_host}")
print(f"DEBUG: DB_PORT={db_port}")
print(f"DEBUG: DB_NAME={db_name}")

# Codifica la contraseña para que sea segura en una URL
db_password = urllib.parse.quote_plus(db_password_raw)

# Construye la URL a partir de las partes
DATABASE_URL = f"postgresql://{db_user}:{db_password}@{db_host}:{db_port}/{db_name}?client_encoding=utf8"

print(f"Attempting to connect to DATABASE_URL: {DATABASE_URL}")
engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()
print("Database engine and session configured.")

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
