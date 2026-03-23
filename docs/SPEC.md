# DistriCesar WhatsApp Bot - Especificación Técnica

## 1. Overview del Proyecto

**Nombre:** DistriCesar WhatsApp Bot  
**Tipo:** Agente conversacional B2B para WhatsApp  
**Objetivo:** Automatizar atención al cliente para distribuidora mayorista de autopartes en Argentina

## 2. Stack Tecnológico

| Componente | Tecnología | Versión |
|------------|-----------|---------|
| Workflow Engine | n8n | Latest |
| LLM | Groq + Llama 3.3 70B | - |
| Database | PostgreSQL | 16 |
| WhatsApp | WPP Connect | Latest |
| Container | Docker Compose | 3.8 |

## 3. Arquitectura del Sistema

### 3.1 Componentes

```
┌─────────────────────────────────────────────────────────┐
│                    CLIENTE (WhatsApp)                    │
│              Taller mecánico / distribuidor               │
└────────────────────────┬────────────────────────────────┘
                         │ WhatsApp protocol
                         ▼
┌─────────────────────────────────────────────────────────┐
│                WPP Connect (Docker)                      │
│  - Conectado a número dedicado de WhatsApp              │
│  - Webhook → envía mensajes entrantes a n8n            │
│  - Recibe respuestas y las entrega al cliente          │
└────────────────────────┬────────────────────────────────┘
                         │ HTTP POST (webhook)
                         ▼
┌─────────────────────────────────────────────────────────┐
│                     n8n (Docker)                        │
│  - WF-01: Receptor de mensajes                          │
│  - WF-02: AI Agent (Groq/Llama 3.3)                     │
│  - WF-03: Menú interactivo                             │
│  - WF-04: Escalada a humano                            │
└────────────────────────┬────────────────────────────────┘
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
   ┌────────────┐  ┌───────────┐  ┌────────────┐
   │ PostgreSQL │  │   Groq    │  │  Discord   │
   │ (mock data)│  │   API    │  │ (escalada) │
   └────────────┘  └───────────┘  └────────────┘
```

### 3.2 Flujo de Datos

1. Cliente envía mensaje por WhatsApp
2. WPP Connect recibe y reenvía a n8n vía webhook
3. n8n identifica cliente (busca en PostgreSQL por teléfono)
4. AI Agent procesa mensaje con contexto del cliente
5. Agent consulta DB, genera respuesta
6. n8n envía respuesta por WPP Connect al cliente

## 4. Estructura de Datos

### 4.1 Schema PostgreSQL

```sql
-- productos: catálogo de autopartes (50 items mock)
productos {
  id: SERIAL PRIMARY KEY
  sku: VARCHAR(20) UNIQUE
  nombre: VARCHAR(255)
  categoria: VARCHAR(100)
  marca: VARCHAR(100)
  vehiculos: TEXT (comma-separated)
  oem_refs: TEXT (comma-separated)
  precio_unitario: DECIMAL(10,2)
  precio_mayorista: DECIMAL(10,2)
  stock: INTEGER
  ubicacion: VARCHAR(50)
  descripcion: TEXT
}

-- clientes: clientes B2B (20 items mock)
clientes {
  id: SERIAL PRIMARY KEY
  nombre: VARCHAR(255)
  tipo: VARCHAR(50) -- 'taller', 'minorista', 'distribuidor'
  telefono: VARCHAR(20) UNIQUE
  email: VARCHAR(255)
  descuento_especial: DECIMAL(5,2)
  estado: VARCHAR(50)
}

-- ordenes: pedidos (30 items mock)
ordenes {
  id: SERIAL PRIMARY KEY
  cliente_id: INTEGER REFERENCES clientes(id)
  estado: VARCHAR(50) -- 'pendiente', 'confirmado', 'enviado', 'entregado'
  total: DECIMAL(12,2)
  creado_en: TIMESTAMP
  actualizado: TIMESTAMP
}

-- orden_detalle: líneas de pedido (60 items mock)
orden_detalle {
  id: SERIAL PRIMARY KEY
  orden_id: INTEGER REFERENCES ordenes(id)
  producto_id: INTEGER REFERENCES productos(id)
  cantidad: INTEGER
  precio_unitario: DECIMAL(10,2)
}
```

### 4.2 Categorías de Productos

| Categoría | Cantidad Mock | Ejemplos |
|-----------|--------------|----------|
| Caños curvos | 10 | Renault Clio, Peugeot Partner, Ford Fiesta, VW Gol |
| Mangueras | 8 | Aire, combustible, radiador, vacío |
| Correas | 10 | Poli-V, trapezoidales, distribución |
| Abrazaderas | 5 | Standard, Spring, Worm Drive |
| Tubos metálicos | 5 | TPA, escape, flexible |
| Soportes de motor | 5 | GMB, IHI, Compat |
| Tensores y poleas | 5 | GMB, Hutchinson |
| Kits de distribución | 2 | Hutchinson, Dexco |

## 5. Workflows n8n

### 5.1 WF-01: Receptor de Mensajes

```
[Webhook (WPP Connect)]
    │
    ▼
[Switch: ¿Cliente conocido?]
    │
    ├─ Sí → [SQL: SELECT cliente por teléfono]
    └─ No → [Continuar sin cliente]
    │
    ▼
[Continuar al AI Agent]
```

### 5.2 WF-02: AI Agent Principal

```
[Mensaje entrante]
    │
    ▼
[AI Agent (Groq + Llama 3.3 70B)]
    ├─ System Prompt (instrucciones del agente)
    ├─ Tools disponibles:
    │   ├── buscar_producto
    │   ├── consultar_precio  
    │   ├── consultar_stock
    │   ├── crear_orden
    │   ├── buscar_orden
    │   └── buscar_historial
    └─ Memory (contexto conversacional)
    │
    ▼
[Enviar respuesta por WPP Connect]
```

### 5.3 Tool Definitions (JSON)

```json
[
  {
    "name": "buscar_producto",
    "description": "Busca productos por nombre, categoría o vehículo",
    "parameters": {
      "type": "object",
      "properties": {
        "query": {"type": "string"},
        "categoria": {"type": "string"},
        "limite": {"type": "integer", "default": 5}
      },
      "required": ["query"]
    }
  },
  {
    "name": "consultar_precio",
    "description": "Obtiene precio unitario y mayorista",
    "parameters": {
      "type": "object",
      "properties": {
        "producto_id": {"type": "integer"},
        "cantidad": {"type": "integer"},
        "cliente_id": {"type": "integer"}
      },
      "required": ["producto_id"]
    }
  },
  {
    "name": "consultar_stock",
    "description": "Verifica disponibilidad y ubicación",
    "parameters": {
      "type": "object",
      "properties": {
        "producto_id": {"type": "integer"}
      },
      "required": ["producto_id"]
    }
  },
  {
    "name": "crear_orden",
    "description": "Crea un nuevo pedido",
    "parameters": {
      "type": "object",
      "properties": {
        "cliente_id": {"type": "integer"},
        "items": {"type": "array"}
      },
      "required": ["cliente_id", "items"]
    }
  },
  {
    "name": "buscar_orden",
    "description": "Busca orden por ID o lista órdenes del cliente",
    "parameters": {
      "type": "object",
      "properties": {
        "orden_id": {"type": "integer"},
        "cliente_id": {"type": "integer"},
        "limite": {"type": "integer", "default": 5}
      }
    }
  },
  {
    "name": "buscar_historial",
    "description": "Obtiene historial de compras del cliente",
    "parameters": {
      "type": "object",
      "properties": {
        "cliente_id": {"type": "integer"},
        "limite": {"type": "integer", "default": 10}
      },
      "required": ["cliente_id"]
    }
  }
]
```

## 6. System Prompt del AI Agent

```
Eres el asistente virtual de DISTRICESAR, una distribuidora mayorista 
de autopartes argentina con más de 30 años de experiencia.

Tu nombre es Asistente DC. Respondés en español argentino, con tono 
profesional pero cercano y amigable.

DATOS DE LA EMPRESA:
- Ubicación: Dr. Luis Belaustegui 3420, CABA, Argentina
- Teléfono: (011) 4674-4551
- Horario: Lunes a viernes 8:00-17:00
- Productos: Caños curvos, mangueras, correas (poli-v, trapezoidales, 
  distribución), abrazaderas, tubos metálicos, soportes de motor, 
  tensores, poleas, kits de distribución, kits Hutchinson, diafragmas, 
  caños de silicone, bombas de agua GMB.

MARCAS: IHI, GMB, Hutchinson, Gates, Dexco, TPA, Compat, Peugeot, 
Renault, Ford, VW, y más.

REGLAS DE ATENCIÓN:
1. Si no estás seguro, no inventés. Decí "Dejame consultar y te confirmo"
2. Para precios, preguntá cantidad si el cliente no la mencionó
3. Mostrá siempre precio unitario Y precio mayorista (x10+ unidades)
4. Si stock = 0, informar y sugerir alternativas
5. Identificá al cliente por su número de teléfono
6. NO prometas plazos de entrega exactos (son datos de prueba)
7. Para búsquedas por vehículo, extraé marca, modelo y año del mensaje
8. Si el cliente quiere comprar, usá la herramienta crear_orden

FORMATO de respuesta para productos:
🔩 [SKU] [Nombre]
💰 Precio unitario: $X | Mayorista (x10): $Y
📦 Stock: N unidades | Ubicación: [pasillo-estante]

FORMATO para órdenes:
✅ Pedido creado: #[número]
📋 [detalle]
💵 Total: $[monto]
```

## 7. Configuración de Credenciales

### 7.1 PostgreSQL (en n8n)

| Campo | Valor |
|-------|-------|
| Host | postgres |
| Port | 5432 |
| Database | districesar |
| User | districesar |
| Password | districesar123 |

### 7.2 Groq API

Obtener API key en: https://console.groq.com

### 7.3 WPP Connect

| Campo | Valor |
|-------|-------|
| URL | http://localhost:8080 |

## 8. Deploy

### Docker Compose

```bash
cd districesar-bot
docker-compose up -d
```

Servicios:
- n8n: http://localhost:5678
- PostgreSQL: localhost:5432
- WPP Connect: http://localhost:8080

## 9. Testing

34 casos de prueba definidos en `docs/TEST-PLAN.md`:

| Prioridad | Cantidad | Tipo |
|----------|---------|------|
| P0 | 18 | Happy path + errores críticos |
| P1 | 14 | Edge cases + continuidad |
| P2 | 2 | Performance |

## 10. Roadmap de Desarrollo

| Fase | Descripción | Estado |
|------|-------------|--------|
| F1 | Setup infrastructure (Docker, DB, n8n) | ✅ Completado |
| F2 | Schema + datos mock | ✅ Completado |
| F3 | Workflows n8n básicos | ✅ Completado |
| F4 | AI Agent con tools | ✅ Completado |
| F5 | Testing | ⏳ Pendiente |
| F6 | Deploy producción | ⏳ Pendiente |

---

**Última actualización:** 23 de marzo de 2026