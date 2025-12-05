# Conti Diario - App de Gastos Diarios

## Resumen del Proyecto

Una aplicación móvil desarrollada en Flutter/Dart para gestionar gastos diarios con autenticación de usuarios, diferenciación de roles (Admin/Usuario), y visualización de gastos mediante gráficas.

## Estado Actual: Base de Datos y Autenticación ✅

### Lo que hemos implementado:

#### 1. **Base de Datos SQLite**
- ✅ Estructura completa con 3 tablas principales:
  - `users`: Gestión de usuarios con roles
  - `categories`: Categorías de gastos personalizables
  - `expenses`: Registro de gastos diarios
- ✅ Relaciones con Foreign Keys
- ✅ Datos iniciales (seed):
  - Usuario admin (username: `admin`, password: `admin123`)
  - 6 categorías predefinidas: Hogar, Lujo, Salida, Emergencia, Recibos, Crédito

#### 2. **Modelos de Datos**
- ✅ `User`: Modelo con roles y validaciones
- ✅ `Category`: Modelo con iconos y colores asociados
- ✅ `Expense`: Modelo para gastos con joins

#### 3. **Servicios**
- ✅ `AuthService`: Login, registro, cambio de contraseña
- ✅ `CategoryService`: CRUD completo de categorías
- ✅ `DatabaseHelper`: Gestión SQLite con hash SHA256

#### 4. **Autenticación Completa**
- ✅ Sistema de login con validación
- ✅ Sistema de registro de usuarios
- ✅ Provider para gestión de estado
- ✅ Diferenciación de roles (Admin/Usuario)

#### 5. **UI/UX Moderna**
- ✅ Vista Welcome con explicación de la app
- ✅ Modal de Login (diseño moderno y limpio)
- ✅ Modal de Registro (validaciones completas)
- ✅ Dashboard Usuario (con placeholders)
- ✅ Dashboard Admin (con estadísticas)
- ✅ Paleta de colores: Blancos, Azules claros, Negros, Grises, Amarillos

## Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada
├── config/
│   ├── app_colors.dart               # Paleta de colores
│   └── app_theme.dart                # Tema de la app
├── core/
│   └── database/
│       └── database_helper.dart      # Gestión SQLite
├── models/
│   ├── user.dart                     # Modelo Usuario
│   ├── category.dart                 # Modelo Categoría
│   └── expense.dart                  # Modelo Gasto
├── services/
│   ├── auth_service.dart             # Servicio autenticación
│   └── category_service.dart         # Servicio categorías
├── providers/
│   └── auth_provider.dart            # Estado autenticación
├── screens/
│   ├── welcome/
│   │   └── welcome_screen.dart       # Pantalla bienvenida
│   ├── user/
│   │   └── dashboard_screen.dart     # Dashboard usuario
│   └── admin/
│       └── admin_dashboard_screen.dart # Dashboard admin
└── widgets/
    └── auth/
        ├── login_modal.dart          # Modal de login
        └── register_modal.dart       # Modal de registro
```

## Esquema de Base de Datos

### Tabla: users
| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | INTEGER PRIMARY KEY | ID único |
| username | TEXT UNIQUE | Nombre de usuario |
| email | TEXT UNIQUE | Email |
| password | TEXT | Contraseña hasheada (SHA256) |
| role | TEXT | 'admin' o 'user' |
| full_name | TEXT | Nombre completo (opcional) |
| created_at | TEXT | Fecha de creación (ISO8601) |
| is_active | INTEGER | 1=activo, 0=inactivo |

### Tabla: categories
| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | INTEGER PRIMARY KEY | ID único |
| name | TEXT UNIQUE | Nombre categoría |
| icon | TEXT | Nombre del icono Flutter |
| color | TEXT | Código hex del color |
| created_by | INTEGER | FK a users(id) |
| created_at | TEXT | Fecha de creación |
| is_active | INTEGER | 1=activo, 0=inactivo |

### Tabla: expenses
| Campo | Tipo | Descripción |
|-------|------|-------------|
| id | INTEGER PRIMARY KEY | ID único |
| user_id | INTEGER | FK a users(id) |
| category_id | INTEGER | FK a categories(id) |
| amount | REAL | Monto del gasto |
| description | TEXT | Descripción (opcional) |
| date | TEXT | Fecha del gasto |
| created_at | TEXT | Fecha de creación |
| updated_at | TEXT | Fecha de actualización |

## Categorías Predefinidas

| Categoría | Icono | Color |
|-----------|-------|-------|
| Hogar | home | Verde (#4CAF50) |
| Lujo | diamond | Púrpura (#9C27B0) |
| Salida | restaurant | Naranja (#FF9800) |
| Emergencia | local_hospital | Rojo (#F44336) |
| Recibos | receipt | Azul (#2196F3) |
| Crédito | credit_card | Gris azulado (#607D8B) |

## Funcionalidades por Rol

### Usuario (role: 'user')
- ✅ Login y registro
- ⏳ Registrar gastos diarios
- ⏳ Ver historial de gastos
- ⏳ Visualizar gráficas (pastel, barras, líneas)
- ⏳ Establecer presupuestos
- ⏳ Editar perfil

### Administrador (role: 'admin')
- ✅ Login (credenciales por defecto)
- ⏳ Gestionar usuarios (CRUD)
- ⏳ Gestionar categorías (CRUD)
- ⏳ Ver estadísticas globales
- ⏳ Reportes del sistema
- ⏳ Configuración del sistema

## Credenciales de Prueba

**Administrador:**
- Usuario: `admin`
- Contraseña: `admin123`

## Cómo Ejecutar

1. Instalar dependencias:
```bash
flutter pub get
```

2. Ejecutar la app:
```bash
flutter run
```

3. Para análisis de código:
```bash
flutter analyze
```

## Próximos Pasos

1. **Gestión de Gastos**
   - Crear pantalla para agregar gastos
   - Crear pantalla para editar gastos
   - Crear pantalla de historial con filtros

2. **Visualización de Datos**
   - Implementar gráficas con fl_chart
   - Dashboard con resumen diario/semanal/mensual
   - Filtros por fechas y categorías

3. **Funciones Admin**
   - CRUD de usuarios
   - CRUD de categorías
   - Reportes globales

4. **Mejoras Adicionales**
   - Sistema de presupuestos
   - Exportar datos (PDF/Excel)
   - Notificaciones de presupuesto
   - Modo oscuro

## Tecnologías Utilizadas

- **Framework**: Flutter 3.9+
- **Lenguaje**: Dart
- **Base de Datos**: SQLite (sqflite)
- **Estado**: Provider
- **Gráficas**: fl_chart
- **Fuentes**: Google Fonts (Poppins)
- **Seguridad**: crypto (SHA256)

## Paleta de Colores

- **Primary**: Azul (#2196F3)
- **Accent**: Amarillo (#FFC107)
- **Background**: Gris claro (#F5F5F5)
- **Surface**: Blanco (#FFFFFF)
- **Text**: Negro (#000000) y Gris (#9E9E9E)

## Notas Técnicas

- La base de datos se crea automáticamente en el primer inicio
- Las contraseñas se hashean con SHA256
- Los modales usan `showModalBottomSheet` con diseño moderno
- La navegación usa `Navigator.pushReplacement` para evitar back
- El código está analizado sin errores (`flutter analyze`)
