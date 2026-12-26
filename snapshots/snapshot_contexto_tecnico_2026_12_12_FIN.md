> **Registro histórico (2026-12-12), no estado vigente:** Se conserva para continuidad. Las ubicaciones, el empaquetado y la numeración del instalador descritos abajo pueden haber sido sustituidos por las directivas posteriores; consultar primero `AGENTS.md` y `docs/desarrollo/directivas/instalador/README.md`. Las observaciones de servidor y ZIP no acreditan que el flujo actual esté implementado o probado.

# Snapshot de contexto técnico CRM — cierre

**Archivo fechado 2026-12-12 por solicitud expresa.** La información de esta sesión llega hasta el 2026-12-11, hora de Argentina; no se presumen hechos del día siguiente. Base GitHub revisada: `hlmillenium/CRM`, `main` en `8affdcceae4d5461e2a8fdf8ee11ca2e568f025d`. Este cierre es documental; no modifica PHP ni datos. El 12-12-2026 el usuario autorizó la actualización de AGENTS.md para reflejar la continuidad del instalador.

## 1. Objetivo

Continuar el instalador nativo de prueba y resolver cómo la entrada localiza Laravel y el programa en un hosting cPanel, con rutas variables, preservando la configuración y las claves existentes.

## 2. Estado actual

- El proyecto objetivo es una aplicación Laravel para CRM Ventas, Service y Administración Central con base compartida; el instalador inicial de PHP nativo debe ser independiente del arranque de Laravel.
- El usuario confirmó previamente las pruebas de localización y acceso privado. La última prueba en pantalla encontró HOME y la raíz privada pero no Laravel porque lo buscó en otras ubicaciones.
- La imagen del explorador mostró la estructura `<raíz privada>/app/releases/0.0.2/app`, con directorios `bootstrap` y `vendor`. No se comprobaron desde esa imagen los archivos individuales dentro de esas carpetas.
- Se entregó `CRM_instalador_rutas_versionado_prueba_final.zip` con un instalador y una entrada de prueba. Pregunta HOME, raíz privada y modalidad con/sin versiones, valida una ruta de Laravel existente y solicita confirmación antes de guardar. Permite una ruta personalizada. No hay resultado reportado de la última entrega ni prueba de arranque completo.
- `main` contiene `HOME/crm/app/`, `HOME/crm/current/`, `HOME/crm/shared/` y `WWW/crm/app/`. El paquete de prueba es un artefacto separado; no se constató que esté integrado en GitHub.

## 3. Archivos modificados

- En sesiones previas se generaron las versiones de prueba `instalador_prueba.php` y `entrada_crm_prueba.php` incluidas en el paquete mencionado; no inferir que hayan reemplazado código en GitHub o en el servidor.
- En este cierre se actualizan notas de continuidad en `agents/instalador_dos_niveles.md`, `specs/spec_rutina_instalacion.md`, `docs/estructura_directorios_crm.md`, `docs/desarrollo/directivas/instalador/README.md`, `docs/desarrollo/directivas/instalador/01_localizacion_privada.md` y `dev_state/manuals/instalador_estado_2026-11-30.md`.
- Se agregan este snapshot, `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md` y `dev_state/improvements/2026-12-12-instalador.md`. `AGENTS.md` se actualizó el 12-12-2026 con autorización expresa. El código de `HOME/`, SQL, configuración y demás archivos protegidos no se modificaron.

## 4. Decisiones

- Preguntar HOME, el directorio privado y dónde se encuentran Laravel y el programa; mostrar la ruta completa antes de confirmar. La ubicación puede variar entre instalaciones.
- Consultar si habrá versiones. La prueba propone `app/releases/<versión>/app` para una instalación versionada y `app` sin versionado, y acepta una ruta personalizada. La estructura definitiva y su selección siguen sujetas a prueba.
- El `.env` de prueba se prevé en `<raíz privada>/.crm/config/.env`, fuera de las versiones. APP_KEY va en `.env`; no se debe mostrar ni regenerar una clave existente.
- La configuración de prueba guarda una selección explícita para la entrada. La selección global entre versiones simultáneas y su integración definitiva siguen pendientes.
- AES-256-GCM fue probado anteriormente según el historial; la gestión de claves RSA 4096 y su integración final requieren validación y diseño. No registrar valores de claves.

## 5. Problemas

- El diagnóstico del servidor notificó cero instalaciones en las rutas buscadas originalmente. La estructura mostrada después explica que esa búsqueda era incompleta; no demuestra por sí sola que Laravel arranque.
- El hosting mostró PHP 8.5.13 / LiteSpeed; el objetivo de referencia de pruebas es PHP 8.4. No se ha demostrado la compatibilidad de la entrega con el entorno observado.
- La prueba actual asume HOME bajo `/home/usuario` y exige que coincida con el detectado; todavía no resuelve todos los hosting posibles.
- El archivo de selección de prueba no sustituye otra selección diferente automáticamente. Falta diseñar el cambio seguro de versión y cubrir exposición de rutas, enlaces, múltiples raíces web y caché.
- Algunas referencias históricas de documentación sobre directorios y numeración pueden ser contradictorias; verificar versión y contexto antes de adoptar una como implementada.

## 6. Pruebas realizadas

- El usuario aportó capturas del diagnóstico: HOME, DOCUMENT_ROOT y raíz privada correctos; búsqueda original de Laravel sin resultado.
- El usuario aportó imagen del directorio de release que muestra carpetas de una aplicación Laravel, incluidas `bootstrap` y `vendor`.
- Se comprobó la integridad del ZIP final con `unzip -t`, sin errores. Esa comprobación solo valida el archivo comprimido.
- El entorno de preparación de la entrega no disponía de PHP: no se ejecutaron `php -l`, Laravel ni pruebas automatizadas para el paquete final. Su ejecución posterior en cPanel no fue informada.

## 7. Pendientes

- Probar el paquete final en el hosting de desarrollo, verificar HOME, raíz privada, versión, confirmación, lectura de la selección y el arranque; registrar resultados y capturas sin secretos.
- Probar modalidad sin versiones, rutas personalizadas y errores; revisar PHP 8.4 y el PHP 8.5 observado.
- Verificar carga del .env, APP_KEY existente, caché, storage y recursos públicos. No borrar caché ni regenerar claves como reacción automática.
- Definir selección y cambio de versiones, protección de archivos de ruta y acceso a diagnósticos. Validar o actualizar la documentación histórica y la integración en el proyecto tras las autorizaciones correspondientes.
- La conexión de base de datos, usuarios y siguientes fases del instalador requieren pruebas y definiciones propias. Consultar `dev_state/questions/CRM_INSTALADORES_PREGUNTAS.md`.

## 8. Próximo paso

En desarrollo, reemplazar solamente los dos archivos de prueba conforme al LEEME del ZIP, abrir el instalador, validar y confirmar `0.0.2`, y ejecutar la entrada con `?diagnostico=1`. Compartir el resultado antes de concluir que Laravel inicia.

## 9. Restricciones y autorizaciones

- Durante este cierre: no modificar código fuente, SQL, datos, workflows ni configuraciones operativas. La única excepción autorizada de archivos protegidos es la actualización documental de `AGENTS.md`. No modificar el dump protegido.
- Si un pendiente requiere tocar código o un archivo protegido, detener esa modificación y solicitar autorización expresa identificando archivo y motivo. Este snapshot no concede autorización para implementarlo.
- Respetar la preservación de datos existentes y claves; no ejecutar operaciones destructivas ni modificar servidor o base desde el cierre documental.
- El 12-12-2026 el usuario autorizó expresamente actualizar `AGENTS.md`; el cambio se limita a la continuidad del instalador y no autoriza modificar código ni otros archivos protegidos.
