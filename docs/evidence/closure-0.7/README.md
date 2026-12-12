# Cierre local Bael 0.7.0/build 11

[Resumen](verification.json) · [paquete](package.json) · [instalación](install.json) · [Debug](tests-debug.txt) · [Release](tests-release.txt) · [perfil opcional](tests-profile.txt) · [instalador](tests-installer.txt) · [benchmark](benchmark-10000.json). Pruebas y capturas exclusivamente sintéticas. Los extractos de pruebas omiten comandos y rutas locales; los tiempos excluyen compilación.

103 pruebas/27 suites pasan en ambas configuraciones. El [ciclo nativo](native/README.md) pasó con permisos reales y autorización del sistema. La instalación 0.7.0/build11 y ambos respaldos (0.6.0/0.7.0) se verificaron. Las capturas base y los suplementos AppKit tienen procedencia separada. Los registros package-build8/9 son históricos, superados por package.json.

El benchmark cubre el motor CLI con 10.000 filas, no GUI/batería ni una comparación causal. [Revisión interna final de código](../../CLOSURE_CODE_REVIEW.md). Quedan sin acreditar foco/VoiceOver integral y ejecución directa en macOS14. Developer ID, notarización, otro Mac y preparación comercial están aplazados; la firma es ad hoc. Los checks remotos y la integración se contrastan en [PR1](https://github.com/AD0441/BAEL/pull/1).
