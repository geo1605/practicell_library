# Digital Library Management System

Sistema de gestión de biblioteca digital compuesto por una **API REST en AdonisJS 6 + MySQL** (con integración a **Open Library**) y un **cliente multiplataforma en Flutter** (Web y Android).

---

## Integrantes del equipo

| Integrante / Usuario GitHub | Correo |
| :--- | :--- |
| **Angel Geovany Arenas Reta** (`geo1605`) | `angel_3041230328@utd.edu.mx` |
| **Leonardo Vallejo Herrera** (`Vallejo Herrera Leoardo`) | `leonardo_3041230313@utd.edu.mx` |
| **Maria Fernanda Guerrero Calderon** (`senshimarier`) | `calderonfernanda63@gmail.com` |
| **Cesar Fernando Sarmiento Solis** (`TakeaKSV`) | `cesar_3141230079@utd.edu.mx` |
| **Jesús Ramiro Rivera Bracho** (`Jesus76543`) | `jesus_3041230346@utd.edu.mx` |

---

## Estructura del proyecto

```text
practicell_library/
├── digital_library_api/    # Backend REST API (AdonisJS 6, Lucid ORM, VineJS, MySQL)
└── digital_library/        # Cliente Flutter (Material UI, HTTP, Web & Android)
```

---

## Requisitos previos

- **Node.js** 20+ y **npm**
- **MySQL 8** (local o mediante **Docker Desktop**)
- **Flutter SDK** instalado y agregado al `PATH`

---

## 1. Configurar y ejecutar el Backend (`digital_library_api`)

1. Entra a la carpeta del backend e instala dependencias:
   ```bash
   cd digital_library_api
   npm install
   ```

2. Crea tu archivo `.env` a partir de `.env.example` y configura tus credenciales de MySQL:
   ```env
   PORT=3333
   HOST=0.0.0.0
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=tu_password
   DB_DATABASE=app
   CORS_ORIGIN=http://localhost:8080
   ```
   > **Nota:** Usa `HOST=0.0.0.0` para que tanto el emulador Android (`10.0.2.2`) como teléfonos físicos en la red local puedan conectarse al puerto `3333`. Asegúrate de que MySQL esté encendido y que la base de datos indicada en `DB_DATABASE` exista.

3. Ejecuta migraciones, carga las cuentas demo y verifica las rutas:
   ```bash
   node ace migration:run
   node ace db:seed
   node ace list:routes
   ```

4. Inicia el servidor en modo desarrollo:
   ```bash
   node ace serve --hmr
   ```
   El servidor quedará disponible en `http://localhost:3333` (y en tu IP local en el puerto `3333`).

---

## 2. Configurar y ejecutar la App Flutter (`digital_library`)

1. Entra a la carpeta de Flutter y descarga las dependencias:
   ```bash
   cd digital_library
   flutter pub get
   ```

2. Configura la URL del backend como variable de entorno creando `digital_library/.env` a partir de `digital_library/.env.example`:
   ```env
   API_URL=http://TU_IP_LOCAL:3333
   ```
   *(Ejemplo: `API_URL=http://192.168.100.66:3333` para teléfono físico en la misma red Wi-Fi.)*

3. Ejecuta la aplicación según el dispositivo:
   - **Web (Chrome, puerto 8080):**
     ```bash
     flutter run -d chrome --web-port=8080
     ```
   - **Emulador Android** *(apunta por defecto a `http://10.0.2.2:3333`)*:
     ```bash
     flutter run
     ```
   - **Teléfono físico Android** *(cargando `API_URL` desde `.env`)*:
     ```bash
     flutter run --dart-define-from-file=.env
     ```
     *(También puedes pasarla directo: `flutter run --dart-define=API_URL=http://TU_IP_LOCAL:3333`.)*

---

## Cuentas demo

Generadas por `node ace db:seed`:

| Rol | Correo | Contraseña |
| :--- | :--- | :--- |
| **Administrador** | `admin@library.test` | `DemoAdmin123!` |
| **Estudiante** | `student@library.test` | `DemoStudent123!` |

---

## Pruebas y verificación

### Backend
```bash
cd digital_library_api
node ace test
```

### Flutter
```bash
cd digital_library
flutter analyze
flutter test
```
