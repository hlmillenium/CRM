# Requisitos para instalar crm_service detrás de un proxy

## Estado del entorno — aclaración 2026-11-17
El modo local sin proxy no demuestra cómo está configurado el hosting. La topología del servidor de destino debe comprobarse durante el diagnóstico antes de elegir configuración. Las pruebas y controles de este documento se aplican si el diagnóstico confirma un proxy; no habilitar encabezados reenviados por suposición.


> **Estado vigente:** La topología de hosting/producción no está verificada; comprobarla antes de afirmar HTTPS directo o proxy. Activar proxy requiere configuración explícita, rangos confiables y pruebas antes de producción.

La base Laravel instalada todavía no se considera validada detrás de proxy. Antes del primer despliegue deberán probarse `BASE_URL`, subdirectorio, cookie `__Host-SessionID`, encabezados reenviados confiables y rechazo de encabezados enviados por clientes.

Cuando el diagnóstico confirme la topología real, registrar el modo de publicación. Si se utiliza Cloudflare, Nginx, un balanceador u otro proxy inverso:

- el proxy debe publicar el sistema exclusivamente por HTTPS;
- la comunicación entre proxy y aplicación debe estar documentada;
- solo deben aceptarse `X-Forwarded-Proto`, `X-Forwarded-Host` y `X-Forwarded-For` desde proxies confiables;
- no se deben confiar encabezados reenviados enviados directamente por el cliente;
- el proxy debe conservar correctamente el host, puerto y subdirectorio de instalación;
- debe existir una lista explícita de proxies confiables;
- se debe verificar que la cookie `__Host-SessionID` mantenga `Secure`, `HttpOnly`, `SameSite=Strict` y `Path=/`;
- la detección de `BASE_URL` debe probarse con login, enlaces internos, CSS, imágenes y redirecciones.

La configuración del proxy no debe exponerse en mensajes de error al usuario final.

## Cuestionario obligatorio del instalador — 2026-10-30

Durante la instalación se debe preguntar la topología real del proxy, proxies encadenados, IP o rangos CIDR confiables IPv4/IPv6, encabezados aceptados, hosts públicos autorizados y la política ante encabezados faltantes o inválidos. También se confirmará que la configuración será editable durante el instalador y después únicamente por `GLOBAL_ADMIN`.

Sin proxy, CRM ignora los encabezados reenviados. Con proxy, solo los acepta cuando `REMOTE_ADDR` pertenece a una lista confiable declarada. La configuración debe conservar HTTPS, host, puerto y subdirectorio para `BASE_URL`.

## Actualización de contexto — 2026-11-12

- El desarrollo local puede ejecutarse directamente, sin proxy; esto no determina la configuración del hosting.
- Un cambio de IP invalida la sesión y exige nuevo login; la pausa preventiva se evalúa únicamente después de un fallo de reautenticación en cuentas privilegiadas.
