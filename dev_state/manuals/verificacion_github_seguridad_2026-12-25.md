# Verificación de configuración de seguridad en GitHub

- **Fecha:** 2026-12-25
- **Repositorio:** `hlmillenium/CRM` (privado)
- **Rama objetivo:** `main`
- **Método:** verificación manual en la interfaz web de GitHub.
  La API pública devuelve `401` (repo privado, sin token autenticado), por lo que
  la comprobación se realizó en el navegador.
- **Autorización:** el usuario autorizó los cambios de configuración aplicados
  durante la verificación.

## 1. Rules / Branches — ruleset "AI RULE"

URL: `https://github.com/hlmillenium/CRM/settings/rules/30520860`

| Elemento | Estado final | Cumple |
|---|---|---|
| Enforcement status | Active | ✔ |
| Target | `main` (1 target) | ✔ |
| Bypass list | vacía | ✔ |
| Require a pull request before merging | activo, Required approvals = 1 | ✔ |
| Require status checks to pass | activo, check `tests` (GitHub Actions) | ✔ |
| Block force pushes | activo | ✔ |
| Restrict deletions | activo | ✔ |

Reglas encendidas (4): Restrict deletions, Block force pushes,
Require a pull request before merging, Require status checks to pass.

### Cambios aplicados durante la verificación
- Enforcement status: `Disabled` → **Active**.
- Bypass list: se retiró `hlmillenium Users — Always allow` → **vacía**.
- Required approvals: `0` → **1**.

## 2. Security

URL: `https://github.com/hlmillenium/CRM/settings/security_analysis`

| Opción | Estado | Cumple |
|---|---|---|
| Dependabot alerts | Enabled | ✔ |
| Dependabot security updates | Enabled | ✔ |
| Secret scanning (Secret Protection) | Enabled | ✔ |
| Push protection | On | ✔ |

Nota: la fila "Secret scanning" no aparece como opción independiente; la sección
**Secret Protection** muestra el botón **Disable**, lo que confirma que está
activada. Push protection no puede estar en `On` sin secret scanning activo.

## 3. Actions

URL: `https://github.com/hlmillenium/CRM/settings/actions`

| Opción | Estado | Cumple |
|---|---|---|
| Workflow permissions | Read repository contents and packages | ✔ |
| Allow GitHub Actions to create and approve pull requests | desmarcado | ✔ |

## 4. Branches clásico

URL: `https://github.com/hlmillenium/CRM/settings/branches`

Sin reglas clásicas de protección (no hay duplicados ni conflictos con el ruleset). ✔

## 5. Tags

URL: `https://github.com/hlmillenium/CRM/settings/tag_protection`

Sin reglas de protección de tags. Opcional (no hay tags de versión que proteger).

## 6. General

URL: `https://github.com/hlmillenium/CRM/settings`

| Opción | Estado |
|---|---|
| Default branch | `main` ✔ |
| Allow merge commits | ✔ |
| Allow squash merging | ✔ |
| Allow rebase merging | ✔ |
| Automatically delete head branches | ✘ (opcional) |

## 7. Acceso y superficie

| Elemento | Estado |
|---|---|
| Collaborators | vacío (solo el propietario) ✔ |
| Deploy keys | ninguna ✔ |
| Webhooks | ninguno ✔ |
| Secrets (Actions) | ninguno ✔ |
| Environments | ninguno ✔ |
| GitHub Apps | ChatGPT Codex Connector (openai) — intencional |

## 8. Cuenta

URL: `https://github.com/settings/security`

| Elemento | Estado |
|---|---|
| Two-factor authentication | **activado** ✔ (durante esta verificación) |
| Personal access tokens | ninguno ✔ |
| SSH keys | 1 — `home-linux-mint` (read/write, del usuario) ✔ |
| GPG keys | ninguna |

## 9. Pendientes / opcionales

- *Automatically delete head branches* (apagado, opcional).
- *Private vulnerability reporting* (opcional en repo privado sin colaboradores externos).
- Si `hlmillenium` es una **organización**: exigir 2FA a todos los miembros.

## 10. Resultado

Todos los controles verificados cumplen. Quedan solo puntos opcionales.
No se modificó código, SQL ni archivos protegidos durante esta verificación.
