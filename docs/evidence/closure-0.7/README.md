# Candidata de cierre 0.7.0 · 11 de diciembre de 2026

[Resumen](verification.json) · [paquete](package.json) · [Debug](tests-debug.txt) · [Release](tests-release.txt) · [perfil opcional](tests-profile.txt) · [instalador](tests-installer.txt) · [benchmark](benchmark-10000.json). Todas las entradas son sintéticas. Los extractos de pruebas omiten rutas locales y comandos del compilador; los tiempos de suite excluyen compilación.

La aceptación nativa sigue [pendiente](native/README.md): escritorio bloqueado, sin comprobación final de teclado/foco, VoiceOver o permisos concedidos mediante paneles. El paquete se reextrajo y verificó, pero no se ha instalado sobre 0.6.0, etiquetado como entrega final ni notarizado. La firma es ad hoc.

El benchmark cubre un recorrido CLI de 10.000 filas, no memoria/latencia de la GUI ni una comparación causal entre versiones. La revisión de código y sus límites están en [CLOSURE_REVIEW.md](../../CLOSURE_REVIEW.md).
