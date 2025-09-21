# EasyBici 🚲

Sistema de gestión de base de datos para alquiler de bicicletas

## Descripción

EasyBici es un sistema completo de base de datos diseñado para gestionar un servicio de alquiler de bicicletas. Incluye manejo de usuarios, estaciones, bicicletas, alquileres, pagos y mantenimiento.

## Características Principales

- **Gestión de Usuarios**: Registro y administración de usuarios del sistema
- **Gestión de Estaciones**: Control de ubicaciones y capacidad de estaciones
- **Gestión de Bicicletas**: Seguimiento del estado y ubicación de bicicletas
- **Sistema de Alquileres**: Proceso completo de alquiler desde inicio hasta finalización
- **Sistema de Pagos**: Manejo de diferentes métodos de pago y tarifas
- **Control de Mantenimiento**: Programación y seguimiento de mantenimientos

## Estructura del Proyecto

```
EasyBici/
├── database/
│   ├── schema.sql           # Esquema principal de la base de datos
│   ├── sample_data.sql      # Datos de ejemplo para testing
│   ├── views.sql           # Vistas útiles para consultas frecuentes
│   ├── procedures.sql      # Procedimientos almacenados
│   └── queries.sql         # Consultas de ejemplo
├── scripts/
│   ├── setup_database.sh   # Script de instalación automática
│   └── backup_database.sh  # Script de respaldo de la base de datos
├── docs/
│   ├── database_schema.md  # Documentación detallada del esquema
│   └── installation.md    # Manual de instalación
└── README.md
```

## Instalación Rápida

### Prerrequisitos
- MySQL 5.7 o superior
- Bash shell

### Instalación
```bash
# Clonar el repositorio
git clone https://github.com/Kromilla/EasyBici.git
cd EasyBici

# Hacer ejecutable el script de instalación
chmod +x scripts/setup_database.sh

# Instalar con configuración por defecto
./scripts/setup_database.sh

# O con parámetros personalizados
./scripts/setup_database.sh -u mi_usuario -p mi_contraseña
```

## Uso

### Consultas Básicas

```sql
-- Ver disponibilidad de estaciones
SELECT * FROM vista_disponibilidad_estaciones;

-- Ver alquileres activos
SELECT * FROM vista_alquileres_activos;

-- Estadísticas de usuarios
SELECT * FROM vista_estadisticas_usuario;
```

### Procedimientos Almacenados

```sql
-- Iniciar un alquiler
CALL iniciar_alquiler(1, 5, 2);

-- Finalizar un alquiler
CALL finalizar_alquiler(1, 3);

-- Verificar disponibilidad de una estación
CALL obtener_disponibilidad_estacion(1);
```

## Modelo de Datos

### Tablas Principales
- **usuarios**: Información de usuarios registrados
- **estaciones**: Ubicaciones de las estaciones de bicicletas
- **bicicletas**: Inventario y estado de bicicletas
- **alquileres**: Registro de todos los alquileres
- **tarifas**: Configuración de precios
- **pagos**: Registro de transacciones
- **mantenimiento**: Historial de mantenimientos

### Vistas Disponibles
- `vista_disponibilidad_estaciones`
- `vista_historial_alquileres`
- `vista_estadisticas_usuario`
- `vista_estado_bicicletas`
- `vista_ingresos_diarios`
- `vista_alquileres_activos`

## Herramientas Incluidas

### Scripts de Administración
- **setup_database.sh**: Instalación completa del sistema
- **backup_database.sh**: Respaldo automático de la base de datos

### Consultas Predefinidas
El archivo `database/queries.sql` incluye consultas útiles para:
- Análisis de disponibilidad
- Estadísticas de uso
- Reportes de ingresos
- Control de mantenimiento

## Contribuir

1. Fork el proyecto
2. Crear una rama para la nueva característica (`git checkout -b feature/nueva-caracteristica`)
3. Commit los cambios (`git commit -am 'Agregar nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Crear un Pull Request

## Documentación Adicional

- [Esquema de Base de Datos](docs/database_schema.md)
- [Manual de Instalación](docs/installation.md)

## Soporte

Para soporte y consultas, por favor crear un issue en el repositorio de GitHub.

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.
