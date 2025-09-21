# Manual de Instalación - EasyBici

## Requisitos del Sistema

### Prerrequisitos
- MySQL 5.7 o superior (recomendado: MySQL 8.0)
- Bash shell (para scripts de instalación)
- Permisos de administrador en la base de datos

### Herramientas Opcionales
- MySQL Workbench (para administración visual)
- phpMyAdmin (interfaz web)

## Instalación

### 1. Clonar el Repositorio

```bash
git clone https://github.com/Kromilla/EasyBici.git
cd EasyBici
```

### 2. Configuración Rápida

Para una instalación con configuración por defecto:

```bash
# Hacer ejecutables los scripts
chmod +x scripts/*.sh

# Ejecutar instalación completa
./scripts/setup_database.sh
```

### 3. Configuración Personalizada

```bash
# Con usuario y contraseña específicos
./scripts/setup_database.sh -u mi_usuario -p mi_contraseña

# En un servidor remoto
./scripts/setup_database.sh -H 192.168.1.100 -u admin -p secreto

# Solo crear esquema (sin datos de ejemplo)
./scripts/setup_database.sh --create-only

# Recrear completamente la base de datos
./scripts/setup_database.sh --reset
```

### 4. Instalación Manual

Si prefiere instalar manualmente:

```bash
# 1. Conectar a MySQL
mysql -u root -p

# 2. Ejecutar scripts en orden
mysql -u root -p < database/schema.sql
mysql -u root -p < database/views.sql
mysql -u root -p < database/procedures.sql
mysql -u root -p < database/sample_data.sql
```

## Parámetros del Script de Instalación

| Parámetro | Descripción | Valor por defecto |
|-----------|-------------|-------------------|
| `-h, --help` | Mostrar ayuda | - |
| `-H, --host` | Host de MySQL | localhost |
| `-u, --user` | Usuario de MySQL | root |
| `-p, --password` | Contraseña de MySQL | (vacía) |
| `-d, --database` | Nombre de la base de datos | easybici |
| `--create-only` | Solo crear esquema | false |
| `--data-only` | Solo insertar datos | false |
| `--reset` | Recrear la base de datos | false |

## Verificación de la Instalación

### 1. Verificar Conexión

```bash
mysql -u root -p easybici -e "SELECT COUNT(*) as total_tables FROM information_schema.tables WHERE table_schema='easybici';"
```

Debe mostrar 7 tablas.

### 2. Verificar Datos de Ejemplo

```sql
USE easybici;

-- Verificar usuarios
SELECT COUNT(*) FROM usuarios;

-- Verificar estaciones
SELECT COUNT(*) FROM estaciones;

-- Verificar bicicletas
SELECT COUNT(*) FROM bicicletas;
```

### 3. Probar Vistas

```sql
-- Ver disponibilidad de estaciones
SELECT * FROM vista_disponibilidad_estaciones;

-- Ver alquileres activos
SELECT * FROM vista_alquileres_activos;
```

### 4. Probar Procedimientos

```sql
-- Obtener disponibilidad de una estación
CALL obtener_disponibilidad_estacion(1);
```

## Estructura de Archivos

```
EasyBici/
├── database/
│   ├── schema.sql           # Esquema principal
│   ├── sample_data.sql      # Datos de ejemplo
│   ├── views.sql           # Vistas del sistema
│   ├── procedures.sql      # Procedimientos almacenados
│   └── queries.sql         # Consultas útiles
├── scripts/
│   ├── setup_database.sh   # Script de instalación
│   └── backup_database.sh  # Script de respaldo
├── docs/
│   ├── database_schema.md  # Documentación del esquema
│   └── installation.md    # Este archivo
└── README.md
```

## Configuración Adicional

### 1. Crear Usuario Específico para la Aplicación

```sql
-- Crear usuario para la aplicación
CREATE USER 'easybici_app'@'localhost' IDENTIFIED BY 'password_seguro';

-- Otorgar permisos necesarios
GRANT SELECT, INSERT, UPDATE, DELETE ON easybici.* TO 'easybici_app'@'localhost';
GRANT EXECUTE ON easybici.* TO 'easybici_app'@'localhost';

-- Aplicar cambios
FLUSH PRIVILEGES;
```

### 2. Configurar Backups Automáticos

```bash
# Añadir a crontab para backup diario a las 2:00 AM
crontab -e

# Agregar línea:
0 2 * * * /ruta/a/EasyBici/scripts/backup_database.sh
```

## Solución de Problemas

### Error: "Access denied for user"
Verificar usuario y contraseña de MySQL.

### Error: "Database exists"
Usar `--reset` para recrear la base de datos.

### Error: "Table doesn't exist"
Verificar que el esquema se haya creado correctamente.

### Error de permisos en scripts
Ejecutar: `chmod +x scripts/*.sh`

## Siguientes Pasos

1. Revisar los datos de ejemplo
2. Familiarizarse con las vistas disponibles
3. Probar los procedimientos almacenados
4. Configurar backups regulares
5. Crear usuarios específicos para aplicaciones