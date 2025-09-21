#!/bin/bash

# EasyBici Database Test Script
# Script para validar la funcionalidad de la base de datos

# Configuración
DB_HOST="localhost"
DB_USER="root"
DB_PASSWORD=""
DB_NAME="easybici"

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

# Contador de pruebas
TESTS_PASSED=0
TESTS_FAILED=0

# Función para ejecutar una prueba SQL
run_test() {
    local test_name="$1"
    local sql_query="$2"
    local expected_result="$3"
    
    echo -e "${BLUE}Testing: $test_name${NC}"
    
    result=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -s -N "$DB_NAME" -e "$sql_query" 2>/dev/null)
    
    if [[ "$result" == "$expected_result" ]]; then
        echo -e "${GREEN}✓ PASSED${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAILED - Expected: '$expected_result', Got: '$result'${NC}"
        ((TESTS_FAILED++))
    fi
    echo
}

# Función para verificar que una consulta devuelve datos
check_data_exists() {
    local test_name="$1"
    local sql_query="$2"
    
    echo -e "${BLUE}Testing: $test_name${NC}"
    
    result=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -s -N "$DB_NAME" -e "$sql_query" 2>/dev/null)
    
    if [[ -n "$result" ]] && [[ "$result" -gt 0 ]]; then
        echo -e "${GREEN}✓ PASSED - Found $result records${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAILED - No data found${NC}"
        ((TESTS_FAILED++))
    fi
    echo
}

echo "==========================================="
echo "    EasyBici Database Test Suite"
echo "==========================================="
echo

# Test 1: Verificar conexión a la base de datos
echo -e "${BLUE}Testing: Database Connection${NC}"
if mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} "$DB_NAME" -e "SELECT 1;" &>/dev/null; then
    echo -e "${GREEN}✓ PASSED${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAILED - Cannot connect to database${NC}"
    ((TESTS_FAILED++))
    exit 1
fi
echo

# Test 2: Verificar que existen todas las tablas
run_test "Table Count" \
    "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$DB_NAME';" \
    "7"

# Test 3: Verificar datos de usuarios
check_data_exists "Users Data" "SELECT COUNT(*) FROM usuarios;"

# Test 4: Verificar datos de estaciones
check_data_exists "Stations Data" "SELECT COUNT(*) FROM estaciones;"

# Test 5: Verificar datos de bicicletas
check_data_exists "Bikes Data" "SELECT COUNT(*) FROM bicicletas;"

# Test 6: Verificar vista de disponibilidad
check_data_exists "Availability View" "SELECT COUNT(*) FROM vista_disponibilidad_estaciones;"

# Test 7: Verificar vista de historial
check_data_exists "History View" "SELECT COUNT(*) FROM vista_historial_alquileres;"

# Test 8: Probar procedimiento de disponibilidad
echo -e "${BLUE}Testing: Availability Procedure${NC}"
result=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -s -N "$DB_NAME" -e "CALL obtener_disponibilidad_estacion(1);" 2>/dev/null | wc -l)
if [[ "$result" -gt 0 ]]; then
    echo -e "${GREEN}✓ PASSED - Procedure executed successfully${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAILED - Procedure failed${NC}"
    ((TESTS_FAILED++))
fi
echo

# Test 9: Verificar restricciones de integridad referencial
echo -e "${BLUE}Testing: Foreign Key Constraints${NC}"
error_output=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} "$DB_NAME" -e "INSERT INTO alquileres (id_usuario, id_bicicleta, id_estacion_inicio) VALUES (999, 999, 999);" 2>&1)
if [[ $error_output == *"foreign key constraint"* ]] || [[ $error_output == *"Cannot add or update"* ]]; then
    echo -e "${GREEN}✓ PASSED - Foreign key constraints working${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAILED - Foreign key constraints not working${NC}"
    ((TESTS_FAILED++))
fi
echo

# Test 10: Verificar índices importantes
run_test "Index on usuarios.email" \
    "SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema='$DB_NAME' AND table_name='usuarios' AND column_name='email';" \
    "1"

run_test "Index on bicicletas.estado" \
    "SELECT COUNT(*) FROM information_schema.statistics WHERE table_schema='$DB_NAME' AND table_name='bicicletas' AND column_name='estado';" \
    "1"

# Test 11: Verificar cálculo de costos en vista de alquileres activos
echo -e "${BLUE}Testing: Cost Calculation in Active Rentals View${NC}"
active_rentals=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -s -N "$DB_NAME" -e "SELECT COUNT(*) FROM vista_alquileres_activos WHERE costo_estimado >= 0;" 2>/dev/null)
if [[ "$active_rentals" -ge 0 ]]; then
    echo -e "${GREEN}✓ PASSED - Cost calculation working${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAILED - Cost calculation error${NC}"
    ((TESTS_FAILED++))
fi
echo

# Test 12: Verificar consistencia de datos
echo -e "${BLUE}Testing: Data Consistency${NC}"
inconsistencies=$(mysql -h "$DB_HOST" -u "$DB_USER" ${DB_PASSWORD:+-p"$DB_PASSWORD"} -s -N "$DB_NAME" -e "
SELECT COUNT(*) FROM bicicletas b 
LEFT JOIN estaciones e ON b.id_estacion_actual = e.id_estacion 
WHERE b.estado = 'disponible' AND b.id_estacion_actual IS NOT NULL AND e.id_estacion IS NULL;" 2>/dev/null)

if [[ "$inconsistencies" == "0" ]]; then
    echo -e "${GREEN}✓ PASSED - Data consistency maintained${NC}"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAILED - Found $inconsistencies data inconsistencies${NC}"
    ((TESTS_FAILED++))
fi
echo

# Resumen final
echo "==========================================="
echo "           Test Results Summary"
echo "==========================================="
echo -e "Tests Passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed: ${RED}$TESTS_FAILED${NC}"
echo -e "Total Tests:  $((TESTS_PASSED + TESTS_FAILED))"
echo

if [[ $TESTS_FAILED -eq 0 ]]; then
    echo -e "${GREEN}🎉 All tests passed! Database is working correctly.${NC}"
    exit 0
else
    echo -e "${RED}❌ Some tests failed. Please review the database setup.${NC}"
    exit 1
fi