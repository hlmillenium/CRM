# Preguntas pendientes de continuidad — 2026-11-17

Este documento registra decisiones que siguen abiertas para el proyecto. Las propuestas son recomendaciones para facilitar la decisión y no constituyen autorización. En conversación, se presentará una pregunta por vez. Las respuestas ya acordadas se marcan como resueltas y no deben volver a preguntarse.

## Resuelta: autenticación inicial de Ventas y Service

Decisión confirmada por el usuario: identidad/login común; acceso directo si solo un módulo está permitido, selector si hay varios y denegación si no hay ninguno. El cambio de módulo exige autenticación nueva y mantiene sesiones independientes. Administración Central conserva login/sesión propios. No volver a preguntar.

## 1. Aprobación del plan de reorganización física

**Estado:** pendiente del OK explícito.  
**Documento:** docs/plan_reorganizacion_directorios.md.  
**Propuesta:** ejecutar el plan tal como está escrito, primero inventariando y preparando el mapeo origen/destino; conservar íntegro el contenido actual de public_html; detenerse ante colisiones o archivos sin clasificación clara; no desplegar ni alterar producción.  
**Pregunta:** ¿Apruebas este plan para comenzar la reorganización física con esos límites?

## 2. Cambios en src/ y dependencias

**Estado:** pendiente de autorización específica; no se modificó código ni dependencias.  
**Propuesta:** primero entregar una lista concreta de archivos y cambios sugeridos. Después solicitar autorización para esa lista exacta, manteniendo protegidos SQL, archivos .env, vendor y dependencias bloqueadas salvo aprobación explícita.  
**Pregunta:** una vez revisada la lista concreta, ¿autorizas los cambios identificados en src/ y sus dependencias?

## 3. Mapeo definitivo del Laravel dentro de la estructura objetivo

**Estado:** pendiente.  
**Propuesta:** usar releases como unidad versionada del Laravel completo y shared para storage/configuración persistente; definir cómo se conectan home/app/Modules, home/current y home/public_html antes de mover archivos.  
**Pregunta:** ¿Confirmamos ese modelo de releases/shared si el inventario técnico demuestra que es compatible con Laravel y el hosting?

## 4. Datos reales del hosting

**Estado:** no verificados; no se contactó el servidor.  
**Propuesta:** antes de desplegar, obtener del administrador la ruta real de home, DocumentRoot/public_html, soporte de enlaces simbólicos, versión y configuración PHP, permisos requeridos y topología HTTPS/proxy.  
**Pregunta:** ¿Usamos ese inventario como requisito previo obligatorio antes de preparar un despliegue?

## 5. Motor de base de datos de validación

**Estado:** por confirmar para las pruebas futuras. El objetivo documental menciona MariaDB; el entorno local inspeccionado anteriormente reportó MySQL 8.0.46 en la base de desarrollo. No se ejecutaron consultas de escritura.  
**Propuesta:** fijar una copia de pruebas MariaDB compatible con el destino y mantener MySQL local solo como entorno auxiliar hasta que se apruebe una matriz de compatibilidad.  
**Pregunta:** ¿Adoptamos MariaDB de prueba como referencia de integración antes de validar cambios de esquema?

## 6. Credenciales en archivos versionados

**Estado:** pendiente de tratamiento; no se mostraron valores ni se editaron archivos de entorno. La inspección previa indicó que existen archivos de entorno bajo src/laravel y que están versionados.  
**Propuesta:** tratar las credenciales como potencialmente expuestas, coordinar su rotación con el proveedor/administrador y preparar una limpieza de seguimiento de Git, sin imprimir secretos ni cambiar esos archivos hasta autorización.  
**Pregunta:** ¿Autorizas preparar el procedimiento de rotación y saneamiento del historial, primero como propuesta revisable?

## Preguntas históricas

Los documentos fechados en dev_state/questions/ conservan preguntas de tareas anteriores. Deben revalidarse contra la documentación 00–16 antes de retomarlas; no se consideran automáticamente vigentes si contradicen la arquitectura actual.
