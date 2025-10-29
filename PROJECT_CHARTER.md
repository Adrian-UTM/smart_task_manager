# Smart Task Manager - Project Charter

## Objetivo general
Construir una app Flutter llamada Smart Task Manager que pueda:
- Crear una tarea (POST).
- Consultar una tarea específica (GET).
- Listar tareas (GET).

El backend simulado será JSONPlaceholder.

## Arquitectura
- Estructura feature-first.
- Capas: data / domain / presentation.
- Network centralizada en lib/core/network usando Dio.
- Manejo de errores con NetworkException.
- Estado con Riverpod.

## Metas de aprendizaje
1. Entender el ciclo completo de una petición HTTP (request → response → manejo de errores).
2. Separar correctamente responsabilidades:
   - UI no llama directamente a Dio.
   - Repository actúa como intermediario.
3. Aprender a pedirle ayuda a la IA con contexto (proactivo), no solo que me escupa código.
