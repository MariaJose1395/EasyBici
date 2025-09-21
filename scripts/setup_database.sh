#!/bin/bash

# EasyBici Database Setup Script
# Script para crear y configurar la base de datos EasyBici

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuración por defecto
DB_HOST="localhost"
DB_USER="root"
DB_PASSWORD=""
DB_NAME="easybici"

# Función para mostrar ayuda
show_help() {
    echo "EasyBici Database Setup Script"
    echo "Uso: $0 [opciones]"
    echo ""
    echo "Opciones:"
    echo "  -h, --help              Mostrar esta ayuda"
    echo "  -H, --host HOST         Host de MySQL (default: localhost)"
    echo "  -u, --user USER         Usuario de MySQL (default: root)"
    echo "  -p, --password PASS     Contraseña de MySQL"
    echo "  -d, --database DB       Nombre de la base de datos (default: easybici)"
    echo "  --create-only           Solo crear esquema, sin datos de ejemplo"
    echo "  --data-only             Solo insertar datos (asume que existe el esquema)"
    echo "  --reset                 Eliminar y recrear toda la base de datos"
    echo ""
    echo "Ejemplos:"
    echo "  $0                                    # Configuración por defecto"
    echo "  $0 -u myuser -p mypass               # Con usuario y contraseña específicos"
    echo "  $0 --reset                           # Recrear completamente la BD"
}

# Función para ejecutar SQL
execute_sql() {
    local sql_file=$1
    local description=$2
    
    echo -e "${YELLOW}Ejecutando: $description${NC}"
    
    if mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} < "$sql_file"; then
        echo -e "${GREEN}✓ $description completado${NC}"
        return 0
    else
        echo -e "${RED}✗ Error en: $description${NC}"
        return 1
    fi
}

# Función para verificar conexión a MySQL
check_mysql_connection() {
    echo -e "${YELLOW}Verificando conexión a MySQL...${NC}"
    
    if mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -e "SELECT 1;" &>/dev/null; then
        echo -e "${GREEN}✓ Conexión a MySQL exitosa${NC}"
        return 0
    else
        echo -e "${RED}✗ Error conectando a MySQL${NC}"
        echo "Verifique host, usuario y contraseña"
        return 1
    fi
}

# Función para eliminar base de datos existente
drop_database() {
    echo -e "${YELLOW}Eliminando base de datos existente...${NC}"
    mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -e "DROP DATABASE IF EXISTS $DB_NAME;"
    echo -e "${GREEN}✓ Base de datos eliminada${NC}"
}

# Parsear argumentos
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -H|--host)
            DB_HOST="$2"
            shift 2
            ;;
        -u|--user)
            DB_USER="$2"
            shift 2
            ;;
        -p|--password)
            DB_PASSWORD="$2"
            shift 2
            ;;
        -d|--database)
            DB_NAME="$2"
            shift 2
            ;;
        --create-only)
            CREATE_ONLY=true
            shift
            ;;
        --data-only)
            DATA_ONLY=true
            shift
            ;;
        --reset)
            RESET_DB=true
            shift
            ;;
        *)
            echo -e "${RED}Opción desconocida: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Obtener directorio del script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATABASE_DIR="$(dirname "$SCRIPT_DIR")/database"

echo "=========================================="
echo "    EasyBici Database Setup Script"
echo "=========================================="
echo "Host: $DB_HOST"
echo "Usuario: $DB_USER"
echo "Base de datos: $DB_NAME"
echo "=========================================="

# Verificar que existan los archivos SQL
required_files=("schema.sql" "sample_data.sql" "views.sql" "procedures.sql")
for file in "${required_files[@]}"; do
    if [[ ! -f "$DATABASE_DIR/$file" ]]; then
        echo -e "${RED}✗ Archivo no encontrado: $DATABASE_DIR/$file${NC}"
        exit 1
    fi
done

# Verificar conexión
if ! check_mysql_connection; then
    exit 1
fi

# Eliminar BD si se especifica reset
if [[ "$RESET_DB" == true ]]; then
    drop_database
fi

# Ejecutar scripts según las opciones
if [[ "$DATA_ONLY" != true ]]; then
    # Crear esquema
    if ! execute_sql "$DATABASE_DIR/schema.sql" "Creación de esquema"; then
        exit 1
    fi
    
    # Crear vistas
    if ! execute_sql "$DATABASE_DIR/views.sql" "Creación de vistas"; then
        exit 1
    fi
    
    # Crear procedimientos
    if ! execute_sql "$DATABASE_DIR/procedures.sql" "Creación de procedimientos almacenados"; then
        exit 1
    fi
fi

if [[ "$CREATE_ONLY" != true ]]; then
    # Insertar datos de ejemplo
    if ! execute_sql "$DATABASE_DIR/sample_data.sql" "Inserción de datos de ejemplo"; then
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}=========================================="
echo "  ✓ Configuración de base de datos completada"
echo "==========================================${NC}"
echo ""
echo "Para conectarse a la base de datos:"
echo "mysql -h $DB_HOST -u $DB_USER ${DB_PASSWORD:+-p} $DB_NAME"
echo ""
echo "Consultas útiles:"
echo "- SELECT * FROM vista_disponibilidad_estaciones;"
echo "- SELECT * FROM vista_alquileres_activos;"
echo "- CALL obtener_disponibilidad_estacion(1);"