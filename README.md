# 🏠 Estructura del Proyecto fleminf-rust API_REST en Rust utilizando Actix Web, PostgreSQL, SeaORM, Utoipa y Arquitectura DDD

## 📌 Contexto

La arquitectura basada en *
*[Domain-Driven Design (DDD)](https://www.hiberus.com/crecemos-contigo/domain-driven-design-ddd/)** busca modelar con
precisión el dominio del negocio, dividiendo el sistema en módulos que reflejen fielmente los procesos y reglas de ese
dominio.  
En este proyecto, hemos implementado un enfoque DDD en un backend REST API desarrollado en *
*[Rust](https://www.rust-lang.org/es)**, utilizando el framework **[Actix Web](https://actix.rs/)**.

---

## 🧠 Enfoque en el Dominio

Este proyecto está organizado alrededor del dominio del negocio, como por ejemplo el subdominio `seguridad::usuarios`.  
Cada subdominio es un **[Bounded Context](https://martinfowler.com/bliki/BoundedContext.html)** independiente, lo que
facilita la comprensión, mantenimiento y escalabilidad del sistema.

---

## 🗂️ Organización del Proyecto

La estructura del proyecto refleja los principios
de [DDD](https://www.hiberus.com/crecemos-contigo/domain-driven-design-ddd/), dividiendo cada módulo del negocio en las
siguientes capas:

### 🧩 `modules/`

Contiene todos los módulos del dominio. Cada módulo (ej. `seguridad`, `emergencia`) incluye submódulos organizados con
las siguientes capas internas:

- **`domain/`**  
  Representa el núcleo del dominio. Incluye:
    - Entidades (`entities.rs`)
    - Interfaces de repositorio (`repositories.rs`)
    - Lógica de negocio pura

- **`application/`**  
  Contiene los casos de uso que coordinan la lógica de negocio. Incluye:
    - `commands/`: Operaciones que mutan el estado (crear, registrar)
    - `queries/`: Consultas de solo lectura
    - `dtos/`: Objetos de transferencia de datos (Request/Response)

- **`infrastructure/`**  
  Implementación técnica de dependencias:
    - Adaptadores de repositorios (ej. conexión a base de datos)
    - Implementaciones de [SeaORM](https://www.sea-ql.org/SeaORM/)
    - Integraciones externas

- **`interfaces/`**  
  Define los puntos de entrada al sistema:
    - `controllers/`: Lógica HTTP
    - `routes/`: Declaración de rutas para el módulo

---

### 🛠️ `infrastructure/`

Infraestructura compartida por todo el sistema:

- `db/`: Conexión y configuración de la base de datos
- `swagger/`: Integración de documentación OpenAPI

---

### 🌐 `interfaces/`

Capas de entrada genéricas y agregadas:

- `http/`: Enrutador HTTP raíz que conecta todas las rutas de los módulos
- `routes/`: Centraliza las rutas del sistema para evitar romper el encapsulamiento de cada módulo
- `other/`: Espacio para otras interfaces (gRPC, CLI, etc.)

---

### ⚙️ `config/`

Configuración general del sistema:

- Variables de entorno
- Constantes globales
- Utilidades de configuración

---

### 🧱 `shared/`

Componentes reutilizables entre módulos:

- `domain/`: Tipos y errores comunes
- `infrastructure/`: Servicios o adaptadores reutilizables

---

### 🚀 `src/bin/server.rs`

Punto de entrada del servidor [Actix Web](https://actix.rs/). Inicia el servidor HTTP cargando rutas, middlewares y
configuración global.

---

## ✅ Principios aplicados

- **[Bounded Context](https://martinfowler.com/bliki/BoundedContext.html)**: Cada módulo representa un contexto bien
  delimitado (ej. `seguridad::usuarios`)
- **Ubiquitous Language**: El nombre de archivos, módulos y funciones refleja directamente conceptos del negocio
- **Separación de responsabilidades**: Cada capa del módulo tiene una responsabilidad única y clara
- **Escalabilidad**: Es fácil agregar nuevos módulos replicando la misma estructura

---

## 🎯 Beneficios de esta arquitectura

✅ Mejora la comunicación entre desarrolladores y expertos del negocio  
✅ Facilita la comprensión y mantenimiento del código  
✅ Aumenta la cohesión y reduce el acoplamiento entre componentes  
✅ Permite la reutilización de lógica común en `shared`  
✅ Se adapta con facilidad a cambios en el negocio

---

## 📁 Vista rápida de la estructura

<p align="center">
  <img src="images/imagen1.png" alt="Estructura" width="200" />
</p>

## 🤖 Stack Tecnológico

- **[Actix Web](https://actix.rs/)**: Framework web asincrónico y altamente performante.
- **[SeaORM](https://www.sea-ql.org/SeaORM/)**: ORM asincrónico y amigable con Rust.
- **PostgreSQL**: Base de datos relacional utilizada.
- **[Utoipa + utoipa-swagger-ui](https://docs.rs/utoipa/latest/utoipa/openapi/index.html)**: Generación automática de
  documentación Swagger/OpenAPI.

---

## 📦 Uso de SeaORM y PostgreSQL

El proyecto utiliza **[SeaORM](https://www.sea-ql.org/SeaORM/)** como ORM asincrónico y PostgreSQL como motor de base de
datos. La conexión se configura en `infrastructure/db.rs`, y los modelos se generan en el dominio de la entidad por
ejemplo con el submodulo: `seguridad::usuarios` el modelo se genera en `src/modules/seguridad/usuarios/domain/entities`.

SeaORM permite:

- Generación automática de entidades desde la base de datos.
- Queries asincrónicas y seguras por tipo.
- Migraciones compatibles mediante `sea-orm-cli` o `refinery`.

```bash
# Para generar una tabla en específico
# Específicar en .env el esquema (ej. DATABASE_SCHEMA=seguridad)
sea-orm-cli generate entity --tables nombre_tabla -o src/modules/seguridad/usuarios/domain/entities
```

---

## 📄 Documentación Swagger (OpenAPI)

El proyecto incluye documentación OpenAPI accesible desde el endpoint `http://127.0.0.1:8080/docs-v1/`, gracias a:

- `utoipa`: Deriva automáticamente los esquemas y documentación desde las entidades y handlers.
- `utoipa-swagger-ui`: Provee la interfaz Swagger UI.

Ejemplo de integración:

```rust
#[derive(OpenApi)]
#[openapi(paths(
	access_controller::perfil,
	authentication::exchange_code,
	authentication::validate_token,
	Origenesconsultas::obtener_origenes_consultas,
	Origenesconsultas::obtener_origenes_consulta_por_id,
	Origenesconsultas::obtener_origenes_consulta_por_nombre,
	Origenesconsultas::agregar_origenes_consulta,
	Origenesconsultas::editar_origenes_consulta,
	Origenesconsultas::eliminar_origen_consulta,
),
	tags((name = "API", description = "Basic API")),
	modifiers(&SecurityAddon))]
pub struct ApiDoc;
```

```rust
#[utoipa::path(
	context_path = "/api/v1",
	path = "/origenes_consulta/obtener_origenes_consulta_por_id/{id}",
	tag = "Orígenes Consultas",
	operation_id = "obtener_origenes_consulta_por_id",
	description = "Obtiene datos de la tabla orígenes consultas por medio de su id",
	security(("Token" = [])),
	responses(
        (status = 200, description = "Token válido"),
        (status = 401, description = "Token inválido"),
        (status = 400, description = "Falta token"),
        (status = 500, description = "Error del servidor")
	)
)]
#[get("/obtener_origenes_consulta_por_id/{id}")]
pub async fn obtener_origenes_consulta_por_id(
	path: web::Path<i64>,
	//_user: AuthenticatedUser,
) -> Result<impl Responder, AppError> {
	let id = path.into_inner();

	validate_id::validate_positive_id(id)?;

	let db = connection::establish_connection().await;
	let repo = OrigenesConsultaRepositorySeaOrm { db };
	let handler = ObtenerOriginesConsultasPorIdQuery { repo };

	let origenes_consulta = handler.handle(id).await.map_err(|e| {
		if e == "Not found" {
			AppError::NotFound
		} else {
			AppError::InternalError
		}
	})?;

	Ok(HttpResponse::Ok().json(ApiResponse::ok(origenes_consulta)))
}
```

## 📄 Documentación de Paginación – Endpoint `/obtener_origenes_consultas`

La paginación se encarga de calcular los valores relacionados con la paginación de resultados en una API, como la página
actual, la cantidad total de páginas, la siguiente página y la anterior. Utiliza parámetros `offset` y `limit` para
controlar la cantidad de resultados devueltos y la página actual.

### 📥 Parámetros

| Parámetro | Tipo | Requerido | Descripción                                                   |
|-----------|------|-----------|---------------------------------------------------------------|
| `limit`   | int  | No        | Cantidad de elementos por página (por defecto: 10)            |
| `offset`  | int  | No        | Número de elementos a omitir desde el inicio (por defecto: 0) |
| `total`   | int  | Si        | Total de elementos disponibles en la consulta                 |

- - -

### 🔧 Función: `calcular_paginacion`

```rust
pub fn calcular_paginacion(offset: u64, limit: u64, total: u64) -> (i32, i32, i32, i32) {
	let current = ((offset / limit) + 1) as i32;
	let total_pages = ((total as f64 / limit as f64).ceil()) as i32;
	let next = if (offset + limit) < total { current + 1 } else { current };
	let previous = if current > 1 { current - 1 } else { 0 };

	(current, total_pages, next, previous)
}
```

- - -

### 🌐 Endpoint: GET /obtener_origenes_consultas

```rust
#[get("/obtener_origenes_consultas")]
pub async fn obtener_origenes_consultas(
	query: web::Query<QueryParams>,
) -> Result<impl Responder, AppError> {
	let limit = query.limit.unwrap_or(10);
	let offset = query.offset.unwrap_or(0);

	let db = connection::establish_connection().await;
	let repo = OrigenesConsultaRepositorySeaOrm { db };
	let handler = ObtenerOrigenesConsultasQuery { repo };

	let (items, total) = handler
		.handle(limit, offset)
		.await
		.map_err(|e| if e == "Not found" {
			AppError::NotFound
		} else {
			AppError::InternalError
		})?;

	let (current, total_pages, next, previous) = calcular_paginacion(offset, limit, total);

	let paginated = ApiResponsePagination::ok(
		next,
		previous,
		current,
		total_pages,
		ApiResponse::ok(items)
	);

	Ok(HttpResponse::Ok().json(paginated))
}

```

- - -

### 📊 Ejemplo de Respuesta

```json
{
  "next": 3,
  "previous": 1,
  "current": 2,
  "total_pages": 5,
  "results": {
    /* Resultados */
  }
}
```

- - -

### 🧠 Consideraciones

- Si no se proporcionan limit u offset, se usarán valores por defecto: limit = 10, offset = 0.
- La página next no incrementa si ya se alcanzó el final de los resultados.
- La página previous será 0 si ya estás en la primera página.