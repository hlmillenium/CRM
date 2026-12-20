# Preguntas y pendientes: instalador CRM

Cierre realizado el 11-12-2026, con nombre de fecha 12-12-2026 solicitado por el usuario.

1. ¿Qué resultado arroja en cPanel el paquete `CRM_instalador_rutas_versionado_prueba_final.zip` al validar, confirmar y ejecutar la entrada? ¿Carga Laravel y qué mensaje aparece?
2. ¿Cómo debe funcionar HOME si no sigue `/home/usuario` o difiere de lo detectado? La prueba actual exige coincidencia con el valor detectado.
3. ¿Cómo seleccionar, cambiar y conservar con seguridad la versión activa cuando existan varias versiones públicas simultáneas? La prueba no reemplaza automáticamente una selección distinta.
4. ¿Cómo integrar las rutas elegidas al instalador y a las entradas reales, y tratar correctamente caché de configuración, almacenamiento y rutas públicas de cada versión?
5. ¿Cómo proteger y verificar la lectura de los archivos públicos de ruta PHP ante configuraciones del servidor que no ejecuten PHP? ¿Qué controles de acceso y retiro deben establecerse para scripts de diagnóstico?
6. ¿Qué ocurre si la carpeta elegida aún no existe? El paquete actual solo localiza instalaciones existentes, no instala archivos ni dependencias.
7. ¿Qué política de compatibilidad y pruebas corresponde al PHP 8.5.13 observado frente al objetivo de PHP 8.4? No hay pruebas concluyentes.
8. ¿Cómo se mantienen y recuperan .env, APP_KEY y claves criptográficas sin sobrescribir configuraciones previas? La ubicación privada de prueba es `<raíz>/.crm/config/.env`; requiere verificación de integración.
9. Revisar las directivas históricas contradictorias sobre ubicaciones y numeración sin cambiar reglas protegidas sin autorización.

No registrar secretos ni contenido del .env. Los cambios de código, configuración protegida o datos requieren la autorización aplicable.


## Revisión de vigencia — 2026-12-19

Este registro conserva las preguntas del cierre del 12/12. Las decisiones posteriores fijan que el usuario proporciona la ruta física privada y la ubicación pública se detecta desde el instalador; el paquete de programa lo carga y descomprime el instalador. La configuración se trata conforme a los pasos vigentes documentados en `docs/desarrollo/directivas/instalador/`. Por tanto, las preguntas 2, 6, 8 y 9 quedan históricas o subordinadas a esas decisiones. Las preguntas sobre resultado real del ZIP, selector de versiones, integración efectiva de rutas y protección del mecanismo público siguen sin evidencia suficiente en este registro. La observación de PHP 8.5.13 es histórica y no acredita compatibilidad. No tomar esta lista como autorización para desarrollar o desplegar.
