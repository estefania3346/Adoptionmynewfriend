# AI_LOG.md – Bitácora de uso de IA

**Proyecto:** mynewFriend
**Equipo:** Estefanía Hernández Durán, María José Serratos López, Saul Vargas Rivera

---

## Entrada #1 – Mover el proyecto de Git a Visual Studio Code

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [Claude / otra]
- **Tipo de uso:** Explicar concepto o procedimiento
- **Prompt (resumen):** Cómo pasar un proyecto que teníamos en Git a Visual Studio Code para poder trabajar desde nuestra computadora.
- **Respuesta de la IA (resumen):** Nos explicó cómo clonar el repositorio usando `git clone`, abrir la carpeta del proyecto en VS Code y empezar a trabajar desde ahí.
- **Qué hicimos con la respuesta:** Seguimos los pasos para descargar el proyecto y abrirlo en VS Code, así pudimos continuar trabajando desde el editor.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Necesitábamos trabajar en el proyecto desde nuestras computadoras, pero no sabíamos bien cómo abrir el repositorio localmente.

---

## Entrada #2 – Resolver modificaciones cruzadas (conflictos)

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Explicar concepto o error
- **Prompt (resumen):** Cómo solucionar los problemas que aparecen cuando dos integrantes modifican los mismos archivos en el repositorio.
- **Respuesta de la IA (resumen):** Nos explicó qué son los conflictos de merge, por qué suceden y cómo podemos solucionarlos. También recomendó actualizar los cambios con `pull` antes de subir nuestras modificaciones.
- **Qué hicimos con la respuesta:** Revisamos los archivos que tenían conflictos, comparamos los cambios de cada integrante y realizamos los ajustes necesarios para poder continuar trabajando.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Tuvimos problemas porque dos integrantes estábamos modificando los mismos archivos y GitHub no podía combinar los cambios automáticamente.

---

## Entrada #3 – Insertar imágenes en el repositorio

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Explicar procedimiento
- **Prompt (resumen):** Cómo agregar imágenes al repositorio de GitHub para utilizarlas en el proyecto y en el README.
- **Respuesta de la IA (resumen):** Nos explicó cómo agregar las imágenes a una carpeta del proyecto y subirlas utilizando `git add`, `commit` y `push`. También nos mostró cómo colocar las rutas para que aparecieran en el README.
- **Qué hicimos con la respuesta:** Agregamos las imágenes al proyecto y las subimos al repositorio para poder utilizarlas donde las necesitábamos.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** No sabíamos cómo agregar las imágenes correctamente para que también estuvieran disponibles cuando otros integrantes descargaran el repositorio.

---

## Entrada #4 – Error "This widget has been unmounted"

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Explicar error
- **Prompt (resumen):** Por qué no podíamos cambiar de pantalla y aparecía el error "This widget has been unmounted" en la consola.
- **Respuesta de la IA (resumen):** Nos explicó que el error ocurre cuando se intenta utilizar un widget que ya fue eliminado de la pantalla. Nos recomendó revisar el uso de `context`, el ciclo de vida del widget y comprobar si seguía activo con `mounted` antes de realizar ciertas acciones.
- **Qué hicimos con la respuesta:** Revisamos el código de navegación y las partes donde se utilizaba `context` después de realizar operaciones. Hicimos los ajustes necesarios para evitar utilizar widgets que ya no estaban activos.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** No podíamos navegar correctamente entre las pantallas y necesitábamos entender de dónde venía el problema para poder solucionarlo.

---

## Entrada #5 – Ajustar la paleta de colores

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Sugerir ideas de diseño
- **Prompt (resumen):** Ideas para mejorar los colores de la aplicación y conseguir que todas las pantallas tuvieran una apariencia más uniforme.
- **Respuesta de la IA (resumen):** Nos dio algunas opciones de colores y combinaciones, tomando en cuenta el contraste entre el fondo, los textos, los botones y los demás elementos de la aplicación.
- **Qué hicimos con la respuesta:** Revisamos las combinaciones que nos propuso y tomamos algunas ideas para ajustar los colores del tema general en `app_theme.dart`.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Queríamos que la aplicación tuviera una apariencia más agradable y que los colores se mantuvieran iguales en las diferentes pantallas.

---

## Entrada #6 – Logo de la app

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Generación de un recurso gráfico (no es código)
- **Prompt (resumen):** Se le pidió a la IA crear una propuesta de logo para nuestra aplicación mynewFriend.
- **Respuesta de la IA (resumen):** La IA generó una imagen con una propuesta de logo que pudiera representar la idea de la aplicación y utilizarse como parte de su identidad visual.
- **Qué hicimos con la respuesta:** Utilizamos la propuesta como recurso visual para la aplicación [indicar si se hicieron modificaciones y dónde se guardó].
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Necesitábamos un logo que identificara a nuestra aplicación, ya que todavía no contábamos con uno.
- **Nota:** El logo solamente se utilizó como apoyo para el diseño y no tiene relación con el funcionamiento interno de la aplicación.

---

## Entrada #7 – Datos de ejemplo para el Model

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** [ ]
- **Tipo de uso:** Generación de datos de ejemplo
- **Prompt (resumen):** Se le pidió a la IA generar algunos datos de ejemplo para el modelo Animal, que se encuentra en `assets/data/animales.json`.
- **Respuesta de la IA (resumen):** Nos ayudó a crear registros de animales con sus respectivos campos para poder utilizarlos como datos de prueba dentro de la aplicación.
- **Qué hicimos con la respuesta:** Revisamos los registros generados, verificamos que tuvieran la información necesaria y realizamos algunas correcciones para adaptarlos a nuestro modelo.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Necesitábamos tener información de ejemplo para probar el funcionamiento de la aplicación sin tener que conectar Firebase todavía.
- **Nota:** Los datos generados son ficticios y únicamente se utilizaron para realizar pruebas. No representan animales reales ni forman parte de la investigación.

---

## Entrada #8 – Dar formato Markdown a texto plano

- **Fecha:** [dd/mm/aaaa]
- **Integrante:** [nombre]
- **Herramienta:** ChatGPT
- **Tipo de uso:** Dar formato y organizar información
- **Prompt (resumen):** Se le compartió a la IA un texto plano con la información de la bitácora y se le pidió organizarlo con la estructura y el formato de un archivo Markdown (.md).
- **Respuesta de la IA (resumen):** La IA acomodó el contenido usando títulos, subtítulos, listas y texto en negritas para que tuviera una estructura más clara y pudiera guardarse como un archivo .md.
- **Qué hicimos con la respuesta:** Utilizamos la estructura que nos proporcionó y la guardamos en el archivo `AI_LOG.md`.
- **Quién puede explicarlo:** [nombre]
- **Justificación:** Queríamos pasar la información que teníamos en texto plano a un formato Markdown, manteniendo el contenido pero organizándolo para que fuera más fácil de leer.