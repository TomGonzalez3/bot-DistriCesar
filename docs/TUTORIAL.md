# Tutorial: Implementar el Bot de WhatsApp para DistriCesar

Este tutorial te guía paso a paso para poner en marcha el agente conversacional de WhatsApp.

---

## Requisitos Previos

| Requerimiento | Descripción |
|---------------|-------------|
| **Docker Desktop** | Windows: Docker Desktop \| macOS: Docker Desktop \| Linux: Docker Engine |
| **Docker Compose** | Incluido en Docker Desktop |
| **Número de WhatsApp** | Un número dedicado (no tu número personal) |
| **Cuenta Groq** | API key gratuita en https://console.groq.com |

---

## Paso 1: Preparar el Entorno

### 1.1 Crear la carpeta del proyecto

Si no tenés los archivos, cloná el repositorio o copiá la carpeta `districesar-bot`:

```bash
mkdir districesar-bot
cd districesar-bot
```

### 1.2 Copiar archivo de variables de entorno

```bash
cp .env.example .env
```

### 1.3 Configurar tu API Key de Groq

Editá el archivo `.env` y reemplazá:

```env
GROQ_API_KEY=your_groq_api_key_here
```

**Cómo obtener tu Groq API Key:**
1. Ve a https://console.groq.com
2. Iniciá sesión o creá una cuenta
3. Click en "API Keys" → "Create API Key"
4. Copiá la key y pegala en el archivo `.env`

---

## Paso 2: Levantar los Servicios

### 2.1 Iniciar Docker Compose

```bash
docker-compose up -d
```

Esto levanta:
- **n8n** en http://localhost:5678
- **PostgreSQL** en localhost:5432
- **WPP Connect** en http://localhost:8080

### 2.2 Verificar que todo esté corriendo

```bash
docker-compose ps
```

Deberías ver:
```
NAME                IMAGE                  STATUS
districesar-bot_n8n_1      n8nio/n8n          Up
districesar-bot_postgres_1  postgres:16       Up
districesar-bot_wpp-connect_1  wppconnect...   Up
```

### 2.3 Ver logs (si hay problemas)

```bash
docker-compose logs -f n8n
docker-compose logs -f postgres
docker-compose logs -f wpp-connect
```

---

## Paso 3: Configurar n8n

### 3.1 Acceder a n8n

1. Abrí tu navegador en **http://localhost:5678**
2. Iniciá sesión con:
   - **Usuario:** admin
   - **Contraseña:** districesar2026

### 3.2 Configurar Credenciales

#### a) PostgreSQL
1. Click en **Settings** (icono de engranaje)
2. Buscá **Credentials** → **Add Credential**
3. Seleccioná **PostgreSQL**
4. Completá:
   - **Name:** districesar-db
   - **Host:** postgres
   - **Port:** 5432
   - **Database:** districesar
   - **User:** districesar
   - **Password:** districesar123
5. **Save**

#### b) Groq API
1. En la misma sección **Credentials**
2. **Add Credential** → **HTTP Request** (Groq usa HTTP)
3. Completá:
   - **Name:** districesar-groq
   - **Authentication:** Predefined Header
   - **Header:** Authorization
   - **Value:** Bearer TU_API_KEY (sin las comillas)
4. **Save**

> **Nota:** Groq también puede configurarse directamente en el nodo AI Agent. Si usás el nodo nativo de Groq en n8n, configurá la API key ahí.

---

## Paso 4: Importar el Workflow

### 4.1 Importar el archivo JSON

1. En n8n, click en **Menu** → **Import from File**
2. Seleccioná el archivo: `n8n-workflows/ai-agent-workflow.json`
3. Click en **Import**

### 4.2 Conectar las credenciales

1. Después de importar, hacé click en el workflow para abrirlo
2. Hacé click en el nodo **"AI Agent Groq"**
3. En las propiedades del nodo, verificá que esté configurado el modelo **groq/llama-3.3-70b-versatile**
4. Si hay errores de credentials, seleccioná las credenciales que creaste en el Paso 3.2

### 4.3 Guardar y activar

1. Click en **Save** (botón azul arriba)
2. Click en el toggle **Active** para activar el workflow

---

## Paso 5: Configurar WPP Connect

### 5.1 Escanear el QR

1. Abrí **http://localhost:8080** en tu navegador
2. Verás un código QR
3. Desde el **número de WhatsApp dedicado**, escaneá el QR
4. Esperá a que diga "Conectado"

### 5.2 Configurar el Webhook

1. En WPP Connect, vas a **Settings** → **Webhooks**
2. Completá:
   - **URL:** `http://localhost:5678/webhook/whatsapp-receive`
   - **Events:** Seleccioná `onMessage` y `onAnyMessage`
3. **Save**

> **Importante:** Si estás en desarrollo local (localhost), el webhook no funcionará públicamente. Necesitás:
> - Usar **ngrok** para exponer localhost
> - O usar una **VPN** que permita webhooks entrantes

### 5.3 Solución alternativa para desarrollo local

Si no podés recibir webhooks desde WhatsApp, usá **ngrok**:

```bash
# Instalar ngrok (si no lo tenés)
# https://ngrok.com/download

# Exponer el puerto de n8n
ngrok http 5678

# Copiar la URL que te da ngrok (ej: https://abc123.ngrok.io)
# Usar esa URL en el webhook de WPP Connect:
# https://abc123.ngrok.io/webhook/whatsapp-receive
```

---

## Paso 6: Probar el Bot

### 6.1 Desde WhatsApp

1. Enviá un mensaje al número de WhatsApp que conectaste
2. Probá comandos como:
   - "Hola"
   - "Busco caño curvo para Clio"
   - "¿Cuánto sale?"
   - "Necesito 10 correas"

### 6.2 Desde n8n (debug)

1. En n8n, abrí el workflow
2. Mirá el panel de **Executions** (abajo)
3. Cada mensaje que llegue va a aparecer ahí
4. Podés ver qué pasos ejecutó y si hubo errores

### 6.3 Pruebas sugeridas

| Prueba | Qué escribir | Qué esperar |
|--------|--------------|-------------|
| Saludo | "Hola" | Menú de opciones |
| Buscar producto | "caño curvo Renault Clio" | Lista de productos encontrados |
| Precio | "¿Cuánto sale el caño curvo?" | Precio + stock |
| Pedido | "Quiero comprar 2" | Confirmación de orden |

---

## Solución de Problemas Comunes

### ❌ "Connection refused" al webhook

**Causa:** Tu servidor localhost no es accesible desde internet

**Solución:**
1. Usá ngrok: `ngrok http 5678`
2. Actualizá el webhook en WPP Connect con la URL de ngrok

### ❌ El bot no responde

**Causas posibles:**
1. El workflow no está activo → Verificá el toggle "Active"
2. Las credenciales están mal → Revisá Paso 3.2
3. WPP Connect no está conectado → Verificá en http://localhost:8080

**Solución:**
1. Mirá los logs: `docker-compose logs -f n8n`
2. Verificá las ejecuciones en el panel de n8n

### ❌ Error de base de datos

**Causa:** PostgreSQL no inicializó correctamente

**Solución:**
```bash
# Reiniciar PostgreSQL
docker-compose restart postgres

# Verificar que la base existe
docker-compose exec postgres psql -U districesar -c "\dt"
```

### ❌ Groq API error

**Causa:** API key incorrecta o sin créditos

**Solución:**
1. Verificá tu API key en https://console.groq.com
2. Chequeá el balance (es gratuito pero tiene límites)

---

## Cómo Personalizar el Bot

### Agregar más productos

Editá `sql/init.sql` y agregá más INSERTs:

```sql
INSERT INTO productos (sku, nombre, categoria, marca, vehiculos, precio_unitario, precio_mayorista, stock, ubicacion) 
VALUES ('SKU-NEW','Nuevo Producto','nueva categoría','Marca','Vehículo compatible',10000,8000,50,'A1-N1');
```

Luego reiniciá PostgreSQL:
```bash
docker-compose restart postgres
```

### Cambiar el System Prompt

1. Abrí el workflow en n8n
2. Hacé click en el nodo "AI Agent Groq"
3. Editá el campo **System Prompt**
4. **Save** y verificá los cambios

### Agregar más herramientas

En el nodo AI Agent, agregá más herramientas en el array **Tools**:
```json
{
  "name": "nueva_funcion",
  "description": "Qué hace esta función",
  "parameters": { ... }
}
```

---

## Estructura de Archivos

```
districesar-bot/
├── docker-compose.yml        # Define los servicios
├── .env                      # Tus credenciales (NO compartir)
├── .env.example              # Plantilla de variables
├── README.md                 # Documentación general
├── sql/
│   └── init.sql             # Schema + datos mock
├── n8n-workflows/
│   └── ai-agent-workflow.json  # Workflow del bot
└── docs/
    └── SPEC.md              # Especificación técnica
```

---

## Siguientes Pasos (Opcional)

| Mejora | Descripción |
|--------|-------------|
| **Menú interactivo** | Crear workflow con botones de opciones |
| **Escalada a Discord** | Notificar al vendedor cuando el bot no pueda resolver |
| **Datos reales** | Reemplazar los mocks con datos de DistriCesar |
| **WhatsApp Business API** | Migrar de WPP Connect a la API oficial de Meta |
| **Analytics** | Agregar tracking de métricas |

---

## Soporte

Si tenés problemas:
1. Revisá los logs: `docker-compose logs -f`
2. Verificá las ejecuciones en n8n
3. Consultá la documentación en `docs/SPEC.md`

---

**¡Listo!** Tu bot de WhatsApp para DistriCesar debería estar funcionando. 🚀