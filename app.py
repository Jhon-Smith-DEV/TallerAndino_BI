from flask import Flask, render_template
import psycopg2
import os

app = Flask(__name__)

# Configuración de la base de datos
DB_HOST = os.environ.get("DB_HOST", "db")  # nombre del servicio docker de postgres
DB_NAME = os.environ.get("DB_NAME", "mydb")
DB_USER = os.environ.get("DB_USER", "postgres")
DB_PASS = os.environ.get("DB_PASS", "postgres")
DB_PORT = os.environ.get("DB_PORT", "5432")

conn = psycopg2.connect(
    host=DB_HOST,
    database=DB_NAME,
    user=DB_USER,
    password=DB_PASS,
    port=DB_PORT
)

# Lista de tablas a mostrar
TABLES = [
    'Rol', 'Usuario', 'Material', 'Producto', 'Color',
    'ProductoMaterial', 'Pedido', 'PedidoDetalle', 'Pago',
    'Cuota', 'Produccion'
]

@app.route('/')
def index():
    data = {}
    cur = conn.cursor()
    for table in TABLES:
        cur.execute(f"SELECT * FROM {table};")
        columns = [desc[0] for desc in cur.description]
        rows = cur.fetchall()
        data[table] = {'columns': columns, 'rows': rows}
    cur.close()
    return render_template('index.html', data=data, tables=TABLES)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)
