# GrupoMedios Backend API

API backend para GrupoMedios construida con FastAPI.

## Requisitos

- Python 3.9+
- PostgreSQL
- Redis (opcional)

## Instalación

1. Clonar el repositorio

2. Crear y activar un entorno virtual:
```bash
python3 -m venv venv
source venv/bin/activate  # En Windows: venv\Scripts\activate
```

3. Instalar dependencias:
```bash
pip3 install -r requirements.txt
```

4. Configurar variables de entorno:
```bash
cp .env.example .env
# Editar .env con tus configuraciones
```

5. Ejecutar la aplicación:
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

## Estructura del Proyecto

```
GrupoMedios_Backend/
├── app/
│   ├── api/
│   │   └── v1/
│   │       ├── api.py
│   │       └── endpoints/
│   │           └── health.py
│   ├── core/
│   │   └── config.py
│   ├── db/
│   ├── models/
│   ├── schemas/
│   ├── services/
│   └── main.py
├── .env
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

## Endpoints

- `GET /` - Mensaje de bienvenida
- `GET /health` - Health check
- `GET /api/v1/health` - Health check de la API

## Documentación

Una vez que la aplicación esté corriendo, puedes acceder a:

- Swagger UI: http://localhost:8001/docs
- ReDoc: http://localhost:8001/redoc
- API Root: http://localhost:8001/
- Health Check: http://localhost:8001/health

## Desarrollo

Para ejecutar en modo desarrollo:
```bash
uvicorn app.main:app --reload
```

## Testing

```bash
pytest
```

## Configuración de Base de Datos

Asegúrate de configurar correctamente las variables de base de datos en tu archivo [.env](.env):

```
DATABASE_URL=postgresql://usuario:password@localhost:5432/grupomedios_db
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=grupomedios_db
DATABASE_USER=usuario
DATABASE_PASSWORD=password
```

## Licencia

Privado - Todos los derechos reservados
