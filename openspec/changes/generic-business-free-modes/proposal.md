# Proposal: Evolución de Ticko por modos de producto

## Intent

Convertir la app Flutter actual en **Ticko**, una app genérica de Play Store para pequeños negocios que crean, exportan e imprimen tickets térmicos Bluetooth de 58 mm. El problema actual es que la app está atada a una identidad empresarial específica y a supuestos hardcodeados de negocio, recibo, logo y dominio operativo.

## Scope

### In Scope
- Planificar la evolución por fases: **V1 Gratis local**, **V1.5 Cuenta opcional**, **V2 Pro con Google Play Billing y cloud**, **V3 empresa con web admin y modo empleado**.
- Definir dirección de refactor V1: perfil de negocio configurable, modos/capacidades, límites, retención, exportación e identidad genérica.
- Establecer capacidades para specs y gates de preparación Play Store.

### Out of Scope
- Implementar código Flutter, backend, web admin, billing Pro o modo empresarial en esta propuesta.
- Reescribir la app o mover V1 a un backend obligatorio.
- Definir precios Pro finales o hosting empresarial.

## Capabilities

### New Capabilities
- `ticko-public-modes`: modos Gratis/Cuenta/Pro, límites, entitlements y degradaciones.
- `ticket-lifecycle`: inmutabilidad, eliminación, retención, folios, exportaciones y borrado de rastros.
- `play-store-readiness`: ficha, privacidad, permisos, AAB/firma, publicación y readiness de billing.
- `enterprise-roadmap`: precedente de tenant, web admin, roles, empleado, auditoría y sincronización futura.

### Modified Capabilities
- `app-branding`: ampliar identidad Ticko desde launcher/store hacia experiencia visible genérica, sin identidad fija de una empresa.

## Approach

Evolucionar incrementalmente el repo actual: mantener la app offline-first, extraer `BusinessProfile`, introducir modos/capabilities y parametrizar recibos, logos, límites y UI. Para Cuenta/Pro/empresa, recomendar **Django REST Framework + PostgreSQL** como backend futuro. El Pro público debe usar **Google Play Billing** para funciones digitales.

## Affected Areas

| Area | Impact | Description |
|---|---|---|
| `definición/definicion-del-producto.md` | Modified | Fuente de verdad de fases y decisiones. |
| `openspec/changes/generic-business-free-modes/` | Modified | Proposal, specs, design y tareas. |
| `lib/domain`, `lib/application`, `lib/presentation`, `lib/services` | Future Modified | Perfil, modos, capabilities, recibos, exportación e impresión. |
| Backend/web admin futuro | Future New | API, PostgreSQL, tenants, roles, sync y reportes. |
| Play Store artifacts | Future New | Privacidad, permisos, metadata, AAB, billing readiness. |

## Risks

| Risk | Likelihood | Mitigation |
|---|---|---|
| Scope creep hacia Pro/empresa | High | V1 se limita a Gratis local y gates. |
| Compliance Play Store | Med | `play-store-readiness` como capability verificable. |
| Borrado/privacidad de datos | Med | Reglas explícitas de retención y eliminación. |
| Ciclo de suscripción Pro | Med | Billing y entitlements quedan para V2. |
| Identidad hardcodeada actual | High | Refactor de perfil configurable. |
| Multi-tenant backend | High | Diferir a V2/V3 con DRF/PostgreSQL. |

## Rollback Plan

Esta fase solo crea artefactos de propuesta; no requiere rollback runtime. Las fases de implementación deberán ser reversibles por PR y mantener V1 independiente de Pro/empresa.

## Dependencies

- Definición de producto Ticko y exploración `generic-business-free-modes`.
- Google Play Billing para Pro público; DRF/PostgreSQL para nube futura.

## Success Criteria

- [ ] Specs y diseño pueden derivarse sin ambigüedad.
- [ ] V1 Gratis se puede acotar sin implementar Pro/empresa.
- [ ] Bloqueadores Play Store quedan visibles antes de implementación.
