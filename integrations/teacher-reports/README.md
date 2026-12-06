# Adaptador del generador docente / Teacher-generator adapter

`bael_profile.py` implementa el contrato compartible de Bael, sin originales ni claves. `generator.patch` contiene la adaptación mínima al generador de la skill `generar-informes-docentes-uss`: perfil explícito, identidades estables, nombres opacos y manifiesto. El generador completo y sus recursos institucionales no se redistribuyen aquí.

Para aplicar a una copia compatible de esa skill: revisar/aplicar `generator.patch` con `git apply --check` y `git apply`, y copiar `bael_profile.py` junto al script del generador. La skill instalada del propietario ya recibió esta adaptación. Las diferencias del generador se conservan en el parche; el módulo se mantiene idéntico entre ambos lugares.

The adapter implements Bael's shareable contract without original values or keys. The patch adds explicit profiles, stable identities, opaque filenames and a manifest to the existing skill generator. The full institutional generator and assets are not redistributed here. Review and apply the patch to a compatible skill copy, then place `bael_profile.py` beside its generator script.

Guía / Guide: [Español](../../docs/BATCH_REPORTS.md) · [English](../../docs/BATCH_REPORTS.en.md).
