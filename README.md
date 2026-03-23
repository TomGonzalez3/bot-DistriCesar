# 🤖 DistriCesar WhatsApp Bot

Agente conversacional de IA para WhatsApp usando n8n + Groq + PostgreSQL.

## 📋 Descripción

Chatbot automatizado para una distribuidora mayorista de autopartes en Argentina. Atiende consultas de productos, precios, disponibilidad, y gestiona pedidos las 24/7.

## 🏗️ Arquitectura

```
┌─────────────┐    WhatsApp    ┌─────────────┐
│  Cliente    │ ◄──────────────►│ WPP Connect │
└─────────────┘                └──────┬──────┘
                                       │ HTTP
                                       ▼
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│  PostgreSQL │◄──│    n8n      │◄──│    Groq     │
│   (datos)   │   │ (workflow)  │   │ (LLM/Llama) │
└─────────────┘   └─────────────┘   └─────────────┘
```

## 🚀 Quick Start

### 1. Clonar y configurar

```bash
cd districesar-bot

# Crear archivo de variables de entorno
cp .env.example .env
# Editar .env con tus credenciales
```

### 2. Levantar servicios

```bash
docker-compose up -d
```

### 3. Acceder a n8n

- URL: http://localhost:5678
- Usuario: admin
- Contraseña: (la que definiste en N8N_PASSWORD)

### 4. Importar workflows

1. En n8n: Settings → Import from File
2. Seleccionar `n8n-workflows/ai-agent-workflow.json`
3. Configurar credentials:
   - **postgres**: credenciales de PostgreSQL (host: postgres, user: districesar, password: districesar123, database: districesar)
   - **groq**: tu API key de Groq (obtener en https://console.groq.com)

### 5. Configurar WPP Connect

1. Acceder a http://localhost:8080
2. Escanea el QR con el número de WhatsApp dedicado
3. Configurar webhook en Settings → Webhooks:
   - URL: http://tu-servidor:5678/webhook/whatsapp-receive

## 📁 Estructura

```
districesar-bot/
├── docker-compose.yml      # Servicios: n8n, PostgreSQL, WPP Connect
├── .env.example            # Variables de entorno
├── sql/
│   └── init.sql           # Schema + datos mock (50 productos, 20 clientes, 30 órdenes)
├── n8n-workflows/
│   └── ai-agent-workflow.json  # Workflow principal del bot
└── docs/
    ├── SPEC.md            # Especificación técnica
    └── TEST-PLAN.md       # Plan de pruebas
```

## 🔧 Configuración de Variables

```env
# n8n
N8N_PASSWORD=tu_contraseña_segura

# PostgreSQL  
POSTGRES_PASSWORD=districesar123

# Groq (obtir en https://console.groq.com)
GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxx

# WPP Connect
WPP_CONNECT_URL=http://localhost:8080

# Notificaciones de escalada (Discord)
DISCORD_WEBHOOK=https://discord.com/api/webhooks/xxx/yyy
```

## 🎯 Funcionalidades del Bot

| Flujo | Descripción |
|-------|-------------|
| **Búsqueda de productos** | Por nombre, categoría o vehículo (ej: "caño curvo Clio 2015") |
| **Consulta de precios** | Unitario y mayorista (x10, x20, x50 unidades) |
| **Disponibilidad** | Stock actual y ubicación en almacén |
| **Creación de pedidos** | Carrito de compras conversacional |
| **Tracking de pedidos** | Estado de órdenes por número o최근 |
| **Reorden rápido** | Repetir último pedido con un comando |
| **Escalada a humano** | Si no puede resolver, notifica al vendedor |

## 🧪 Testing

El proyecto incluye 34 casos de prueba cubriendo:

- **P0 (18 tests)**: Búsqueda de productos, precios, creación de pedidos, manejo de errores
- **P1 (14 tests)**: Stock, tracking, reorden, continuidad conversacional, escalada
- **P2 (2 tests)**: Performance y concurrencia

Ver `docs/TEST-PLAN.md` para detalle completo.

## 📊 Métricas Objetivo

| Métrica | Objetivo |
|---------|----------|
| Containment rate | >70% consultas sin intervención humana |
| Response time | <10 segundos |
| Búsqueda por vehículo | >85% accuracy |
| CSAT (pilot) | >4.0/5 |

## 🛠️ Tecnologías

- **n8n**: Workflow automation (self-hosted)
- **Groq**: LLM API con Llama 3.3 70B (gratis, 30 req/sec)
- **PostgreSQL**: Base de datos
- **WPP Connect**: WhatsApp self-hosted

## 📝 Notas

- Los datos son **mocks de prueba** — hay que reemplazar con datos reales de DistriCesar
- El bot está configurado para español argentino
- Requiere un número de WhatsApp dedicado (no personal)

## 📄 Licencia

MIT