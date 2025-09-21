# Esquema de Base de Datos - EasyBici

## Descripción General

EasyBici es un sistema de gestión de base de datos para un servicio de alquiler de bicicletas. El sistema gestiona usuarios, bicicletas, estaciones, alquileres, pagos y mantenimiento.

## Estructura de la Base de Datos

### Tablas Principales

#### 1. usuarios
Almacena información de los usuarios del sistema.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_usuario | INT (PK) | Identificador único del usuario |
| nombre | VARCHAR(100) | Nombre del usuario |
| apellido | VARCHAR(100) | Apellido del usuario |
| email | VARCHAR(255) | Email único del usuario |
| telefono | VARCHAR(20) | Número de teléfono |
| fecha_registro | TIMESTAMP | Fecha de registro en el sistema |
| estado | ENUM | Estado del usuario (activo, inactivo, suspendido) |

#### 2. estaciones
Información sobre las estaciones de bicicletas.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_estacion | INT (PK) | Identificador único de la estación |
| nombre | VARCHAR(100) | Nombre de la estación |
| direccion | VARCHAR(255) | Dirección física |
| latitud | DECIMAL(10,8) | Coordenada de latitud |
| longitud | DECIMAL(11,8) | Coordenada de longitud |
| capacidad_total | INT | Número máximo de bicicletas |
| estado | ENUM | Estado de la estación (activa, mantenimiento, fuera_de_servicio) |
| fecha_instalacion | DATE | Fecha de instalación |

#### 3. bicicletas
Registro de todas las bicicletas del sistema.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_bicicleta | INT (PK) | Identificador único de la bicicleta |
| numero_serie | VARCHAR(50) | Número de serie único |
| modelo | VARCHAR(100) | Modelo de la bicicleta |
| año_fabricacion | YEAR | Año de fabricación |
| estado | ENUM | Estado actual (disponible, en_uso, mantenimiento, dañada) |
| id_estacion_actual | INT (FK) | Estación donde se encuentra |
| fecha_ultimo_mantenimiento | DATE | Fecha del último mantenimiento |
| kilometraje_total | DECIMAL(10,2) | Kilometraje acumulado |

#### 4. alquileres
Registro de todos los alquileres realizados.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_alquiler | INT (PK) | Identificador único del alquiler |
| id_usuario | INT (FK) | Usuario que realiza el alquiler |
| id_bicicleta | INT (FK) | Bicicleta alquilada |
| id_estacion_inicio | INT (FK) | Estación de inicio |
| id_estacion_fin | INT (FK) | Estación de finalización |
| fecha_inicio | TIMESTAMP | Momento de inicio del alquiler |
| fecha_fin | TIMESTAMP | Momento de finalización |
| duracion_minutos | INT | Duración en minutos |
| costo_total | DECIMAL(10,2) | Costo total del alquiler |
| estado | ENUM | Estado del alquiler (activo, finalizado, cancelado) |

#### 5. tarifas
Definición de las tarifas del sistema.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_tarifa | INT (PK) | Identificador único de la tarifa |
| nombre | VARCHAR(100) | Nombre de la tarifa |
| descripcion | TEXT | Descripción detallada |
| precio_por_minuto | DECIMAL(5,2) | Precio por minuto |
| precio_base | DECIMAL(10,2) | Precio base fijo |
| minutos_gratis | INT | Minutos sin costo |
| fecha_vigencia_inicio | DATE | Inicio de vigencia |
| fecha_vigencia_fin | DATE | Fin de vigencia |
| estado | ENUM | Estado de la tarifa (activa, inactiva) |

#### 6. pagos
Registro de los pagos realizados.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_pago | INT (PK) | Identificador único del pago |
| id_alquiler | INT (FK) | Alquiler asociado |
| id_tarifa | INT (FK) | Tarifa aplicada |
| monto | DECIMAL(10,2) | Monto del pago |
| metodo_pago | ENUM | Método de pago utilizado |
| fecha_pago | TIMESTAMP | Fecha y hora del pago |
| estado | ENUM | Estado del pago (pendiente, completado, fallido, reembolsado) |
| referencia_transaccion | VARCHAR(100) | Referencia externa |

#### 7. mantenimiento
Registro de mantenimientos realizados.

| Campo | Tipo | Descripción |
|-------|------|-------------|
| id_mantenimiento | INT (PK) | Identificador único |
| id_bicicleta | INT (FK) | Bicicleta en mantenimiento |
| tipo_mantenimiento | ENUM | Tipo (preventivo, correctivo, revision) |
| descripcion | TEXT | Descripción del trabajo |
| fecha_inicio | TIMESTAMP | Inicio del mantenimiento |
| fecha_fin | TIMESTAMP | Finalización del mantenimiento |
| costo | DECIMAL(10,2) | Costo del mantenimiento |
| tecnico_responsable | VARCHAR(100) | Técnico asignado |
| estado | ENUM | Estado (programado, en_proceso, completado, cancelado) |

## Relaciones

- Un usuario puede tener múltiples alquileres
- Una bicicleta puede estar en una estación o en uso
- Un alquiler relaciona un usuario con una bicicleta
- Los pagos están asociados a alquileres específicos
- El mantenimiento se registra por bicicleta

## Índices

Se han creado índices en:
- Campos de búsqueda frecuente (email, estado)
- Claves foráneas
- Campos de filtrado (fechas, ubicación)
- Campos únicos (numero_serie, email)

## Vistas Disponibles

- `vista_disponibilidad_estaciones`: Disponibilidad actual por estación
- `vista_historial_alquileres`: Historial completo con detalles
- `vista_estadisticas_usuario`: Estadísticas de uso por usuario
- `vista_estado_bicicletas`: Estado actual de todas las bicicletas
- `vista_ingresos_diarios`: Resumen de ingresos por día
- `vista_alquileres_activos`: Alquileres en curso

## Procedimientos Almacenados

- `iniciar_alquiler()`: Inicia un nuevo alquiler
- `finalizar_alquiler()`: Finaliza un alquiler en curso
- `obtener_disponibilidad_estacion()`: Consulta disponibilidad
- `programar_mantenimiento()`: Programa mantenimiento
- `completar_mantenimiento()`: Completa mantenimiento