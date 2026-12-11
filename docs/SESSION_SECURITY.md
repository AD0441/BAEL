# Seguridad de sesión · 0.6.0

Incremento autorizado el 2026-12-10. Bloqueo local tras inactividad y autorización macOS para restaurar texto, tablas, lotes, crear respaldos con clave e importar respaldos. Una autorización nueva por acción/lote; sin modificar criptografía, formato de bóveda o ACL de Keychain. Touch ID, Apple Watch o contraseña según macOS; nunca pedir la contraseña dentro de Bael.

Default5min, opciones1/5/15/30. Solo eventos de la app (teclado/clic/scroll), sin monitor global ni contenido de teclas. Reloj monotónico, comprobación cada5s. Progreso de trabajo no renueva actividad; bloqueo puede cancelar lotes largos, conservando archivos ya completados/resumen en disco y retirando resultados sensibles de la interfaz. Sleep/bloqueo de sesión del sistema también cancelan autorización y operación.

Autorización fallida/cancelada no restaura ni crea salida de lote. Tras suspensión comprobar cancelación y revisión de sesión/entrada; un éxito tardío no debe reabrir ni restaurar una sesión bloqueada. Bloqueo en actor ordenado antes de nuevas acciones. Revisión y recibos también se retiran. Sin promesa de zeroización, borrado del portapapeles o eliminación de copias exportadas.

Conservación inicial: avisar sobre los últimos10 proyectos no abiertos en30/90/180/365 días; no equivale a edad del contenido ni inventario global. Acción confirmada para olvidar historial local de recientes, sin borrar bóvedas, claves o respaldos. Eliminación automática/criptográfica requiere otro incremento.

Pruebas sintéticas de autenticación inyectada (éxito, rechazo, cancelación y éxito tardío), reloj/actividad/límites, bloqueo y reapertura, una autorización por lote y privacidad del historial. Contexto real macOS debe comprobarse aparte; la aprobación biométrica/contraseña corresponde al usuario.

Fuentes oficiales: [LAPolicy.deviceOwnerAuthentication](https://developer.apple.com/documentation/localauthentication/lapolicy/deviceownerauthentication), [LAContext.invalidate](https://developer.apple.com/documentation/localauthentication/lacontext/invalidate()), [monitor local de eventos](https://developer.apple.com/documentation/appkit/nsevent/addlocalmonitorforevents(matching:handler:)).

## Uso y evidencia

Opciones → Seguridad configura el plazo; Opciones → Conservación revisa recientes. Las ayudas «?» explican cada concepto. Rojo, amarillo y verde se acompañan de texto e iconos; verde no significa anónimo. La autorización real sobre una restauración sintética fue aprobada por macOS, sin registrar credenciales ni identificar el método. El temporizador real bloqueó con una fecha de actividad vencida simulada. No son pruebas de cancelación nativa ni de cinco minutos reales de espera.

[English](SESSION_SECURITY.en.md) · [Validación](VALIDATION.md)
