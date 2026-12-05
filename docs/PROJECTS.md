# Proyectos, bóvedas y claves

[English](PROJECTS.en.md)

## Crear en tu carpeta

1. En **Opciones → Proyectos y bóvedas → Elegir carpeta…**, selecciona el destino predeterminado, por ejemplo una carpeta Bael dentro de Documentos.
2. Pulsa **Crear proyecto…**, escribe su nombre y pulsa **Elegir ubicación…**.
3. El panel de macOS permite cambiar la carpeta y el nombre del archivo, por ejemplo `Encuesta docente 2026.bael`.

El archivo contiene la bóveda cifrada. Su nombre es visible en Finder y se puede buscar como cualquier archivo de esa carpeta. Bael no puede prometer que Spotlight indexe inmediatamente todos los proveedores o volúmenes. La clave se guarda en el Llavero de este Mac y no se escribe junto a la bóveda.

## Continuar después de cerrar

Inicio muestra **Proyectos recientes**. Pulsa uno, o usa **Abrir bóveda…** (`⌘O`): el panel parte en la carpeta configurada. Al abrir un proyecto, Bael entra en Restaurar; abre allí el Excel o texto con tokens y prepara la restauración. Para proteger otros datos con esa bóveda, cambia a Proteger.

## Encontrar una bóveda anterior

Pulsa **Buscar proyectos anteriores…** en Inicio u Opciones. La consulta explícita lee hasta 50 bóvedas de la carpeta privada usada en versiones anteriores y solicita sus claves al Llavero para mostrar nombres reconocibles. macOS puede pedir autorización. Si no puede leer el nombre, conserva el nombre del archivo para que puedas intentar abrirlo y ver el error concreto. La consulta no mueve archivos ni reemplaza tu sesión actual.

Después de abrir la bóveda correcta, usa **Bóveda → Cambiar nombre o ubicación…**, o la misma acción en Opciones. Elige un nombre reconocible y la carpeta deseada. Bael verifica la nueva copia antes de retirar el archivo del origen y conserva su clave y correspondencias. No sobrescribe una bóveda que ya exista en el destino.

Cambiar únicamente la carpeta predeterminada **no mueve** proyectos existentes. Puedes usar Mostrar en Finder para ubicar la carpeta o el archivo abierto.

## Distinguir las claves

- **Clave de bóveda:** se administra automáticamente en el Llavero de macOS; normalmente no debes copiarla ni introducirla.
- **Clave de recuperación:** se muestra al crear un respaldo `.baelbackup`. Guárdala por separado; se usa al importar ese respaldo en otra instalación o recuperar su contenido.

Mover un `.bael` no transporta su clave a otro Mac. Para ese caso usa el respaldo cifrado con su clave de recuperación. El Excel original no sustituye el diccionario de tokens de la bóveda.

Los recientes contienen nombres, rutas y fechas locales para ayudarte a reconocer proyectos. No contienen claves ni celdas originales. Evita incluir datos personales innecesarios en el nombre visible del proyecto.
