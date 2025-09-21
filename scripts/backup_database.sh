#!/bin/bash

# EasyBici Database Backup Script
# Script para realizar respaldos de la base de datos

# Configuración
DB_HOST="localhost"
DB_USER="root"
DB_PASSWORD=""
DB_NAME="easybici"
BACKUP_DIR="./backups"
DATE=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/easybici_backup_$DATE.sql"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Crear directorio de backups si no existe
mkdir -p "$BACKUP_DIR"

echo -e "${YELLOW}Iniciando backup de la base de datos EasyBici...${NC}"
echo "Archivo: $BACKUP_FILE"

# Realizar backup
if mysqldump -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} \
    --single-transaction \
    --routines \
    --triggers \
    "$DB_NAME" > "$BACKUP_FILE"; then
    
    echo -e "${GREEN}✓ Backup completado exitosamente${NC}"
    echo "Tamaño: $(du -h "$BACKUP_FILE" | cut -f1)"
    
    # Comprimir backup
    if command -v gzip &> /dev/null; then
        gzip "$BACKUP_FILE"
        echo -e "${GREEN}✓ Backup comprimido: ${BACKUP_FILE}.gz${NC}"
    fi
    
    # Limpiar backups antiguos (mantener solo los últimos 7)
    cd "$BACKUP_DIR"
    ls -t easybici_backup_*.sql.gz 2>/dev/null | tail -n +8 | xargs rm -f
    echo -e "${GREEN}✓ Backups antiguos eliminados${NC}"
    
else
    echo -e "${RED}✗ Error durante el backup${NC}"
    exit 1
fi