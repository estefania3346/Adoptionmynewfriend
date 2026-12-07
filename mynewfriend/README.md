# mynewFriend

App móvil en Flutter para la adopción de perros y gatos en situación de calle en Pachuca, Hidalgo.
Proyecto Final · Aplicaciones Móviles con Flutter · Etapa 1 (MVP local) · Ruta B: Problemática social
Universidad Politécnica Metropolitana de Hidalgo · Grupo 9A

**Integrantes:** Estefanía Hernández Durán (233110029) · María José Serratos López (223112129) · Saul Vargas Rivera (233111906)

---

**web** Para subirlo a web se utilizo Firebase Housing: https://mynewfriend-69dc5.web.app/


## Instalación y ejecución

**Requisitos previos:** Flutter SDK instalado (`flutter doctor` sin errores) y un emulador Android o un dispositivo físico.

```bash
# 1. Clonar el repositorio
git clone https://github.com/estefania3346/Adoptionmynewfriend.git
cd Adoptionmynewfriend/mynewfriend

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar la app
flutter run

# 4. (Opcional) Generar el APK
flutter build apk --release
```

El APK generado queda en `build/app/outputs/flutter-apk/app-release.apk`.

---

- **Wireframes (Figma): https://www.figma.com/design/1oWZ57exCCEKZnNzEnWrUU/Sin-t%C3%ADtulo?node-id=0-1&t=rK5K5FNTdSZJllhs-1

---

## Decisiones técnicas

### 1. Organización por carpetas
```
lib/
├── main.dart
├── core/          # tema global y componentes reutilizables (AnimalCard, AppButton, InfoChip)
├── models/        # Animal, SolicitudAdopcion
├── data/          # AnimalRepository y su implementación local
├── providers/     # FavoritosProvider, SolicitudesProvider
└── features/      # una carpeta por pantalla: splash, onboarding, catalogo, detalle, favoritos, adopcion, acerca
assets/
├── images/        # logo y fotos de los animales
└── data/animales.json
```

### 2. Model y Repository

**Qué es:** separamos los datos en dos partes:
- **Model** (`Animal`, `SolicitudAdopcion`): clases que describen cómo es un dato, por ejemplo que un animal tiene nombre, especie, edad, tamaño, fotos e historia.
- **Repository** (`AnimalRepository`): la clase que se encarga de *conseguir* esos datos. Las pantallas le piden los animales al repositorio y no saben de dónde vienen.

```dart
abstract class AnimalRepository {
  Future<List<Animal>> obtenerAnimales();
}

class LocalAnimalRepository implements AnimalRepository {
  // Etapa 1: lee los animales desde assets/data/animales.json
}
```

**Por qué:** en la Etapa 2 los datos vendrán de Firebase. Gracias a esta separación solo creamos un `FirebaseAnimalRepository` con el mismo contrato y cambiamos una línea; las pantallas no se tocan. Es la misma arquitectura que trabajamos en Vivero+.

### 3. Datos locales en JSON

**Qué es:** la información de los animales está en un archivo `assets/data/animales.json`, declarado en `pubspec.yaml`, y no escrita directamente dentro del código Dart.

```json
{
  "id": "1",
  "nombre": "Canela",
  "especie": "Perro",
  "edadMeses": 24,
  "tamano": "Mediano",
  "historia": "Fue rescatada cerca del centro de Pachuca..."
}
```

**Por qué:**
- Para agregar o corregir un animal solo se edita el JSON, sin modificar el código.
- Cada animal en el JSON tiene la misma forma que tendrá un documento en Firestore, así que la migración a la Etapa 2 es directa.

### 4. Estado compartido con Provider

**Qué es:** Provider guarda información que varias pantallas necesitan al mismo tiempo. Usamos `FavoritosProvider` (animales favoritos) y `SolicitudesProvider` (solicitudes enviadas).

**Por qué:** un animal puede marcarse como favorito desde el Catálogo o desde el Detalle, y debe aparecer en Favoritos y en el contador de la barra inferior. Con `setState` cada pantalla tendría su propia copia y se desincronizarían; con Provider todas leen el mismo dato.

```dart
// watch: el widget se redibuja cuando cambian los favoritos (ej. el corazón)
final esFavorito = context.watch<FavoritosProvider>().esFavorito(animal);

// read: solo ejecuta una acción, sin redibujar (ej. al presionar el botón)
onPressed: () => context.read<FavoritosProvider>().alternar(animal);
```

Usamos `watch` donde se **muestra** el estado y `read` donde solo se **modifica**, para no redibujar widgets sin necesidad.

### 5. Navegación con argumentos

**Qué es:** cuando el usuario toca una tarjeta, enviamos el objeto `Animal` completo a la pantalla de detalle. El detalle, a su vez, se lo pasa al formulario de adopción.

```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => DetalleScreen(animal: animal)),
);
```

**Por qué:** una sola pantalla de detalle sirve para todos los animales; solo cambia el dato que recibe. Además no hay que volver a buscar el animal, porque ya llega con toda su información. Entre Catálogo, Favoritos y Sobre mynewFriend nos movemos con una barra de navegación inferior.

### 6. Lógica fuera de las pantallas

**Qué es:** las pantallas solo se encargan de **mostrar** información. Las reglas del programa viven en archivos aparte:
- **Filtrado del catálogo:** una función recibe la lista de animales y los filtros elegidos (búsqueda, especie, tamaño, sexo, edad) y regresa solo los que coinciden.
- **Validaciones del formulario:** funciones que revisan cada campo y regresan un mensaje de error si algo está mal.

```dart
static String? validarTelefono(String? valor) {
  if (valor == null || valor.length != 10) return 'Ingresa un teléfono de 10 dígitos';
  return null;
}
```

**Por qué:** así el código de cada pantalla es más corto y fácil de leer, las reglas se pueden reutilizar y, si una regla cambia, se corrige en un solo lugar.

### 7. Tema global y componentes reutilizables

**Qué es:**
- **Tema global:** los colores de la paleta (`#321BA4` y `#E42C64` para títulos, `#4CAF50` y `#FF3D00` para notificaciones, fondo blanco o hueso) y la tipografía Nunito se definen **una sola vez** en `app_theme.dart`. Todas las pantallas los toman de ahí.
- **Componentes reutilizables:** widgets propios que usamos en varias pantallas:
  - `AnimalCard`: tarjeta de un animal (Catálogo y Favoritos).
  - `AppButton`: botón

---

## Backlog de la Etapa 2

Prioridad: **Alta** = indispensable · **Media** = importante · **Baja** = si hay tiempo. Estimación en puntos de historia.

### Épica 1. Firebase y datos en la nube
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 01 | Configurar Firebase en el proyecto (Android) | Alta | 2 |
| 02 | Crear `FirebaseAnimalRepository` con el mismo contrato `AnimalRepository` | Alta | 5 |
| 03 | Migrar los datos del JSON a la colección `animales` en Firestore | Alta | 3 |
| 04 | Subir fotos a Firebase Storage y guardar sus URLs | Alta | 3 |
| 05 | Guardar las solicitudes de adopción en Firestore | Alta | 3 |

### Épica 2. Cuentas de usuario
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 06 | Como adoptante, quiero registrarme e iniciar sesión para dar seguimiento a mis solicitudes | Alta | 5 |
| 07 | Como adoptante, quiero que mis favoritos se guarden en mi cuenta | Media | 3 |
| 08 | Como adoptante, quiero ver el estado de mis solicitudes | Media | 3 |

### Épica 3. Administración
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 09 | Como administrador, quiero iniciar sesión con rol de administrador | Alta | 3 |
| 10 | Como administrador, quiero registrar un animal con fotos, datos e historia | Alta | 8 |
| 11 | Como administrador, quiero marcar un animal como "En proceso" o "Adoptado" | Alta | 3 |
| 12 | Como administrador, quiero ver y responder las solicitudes recibidas | Media | 5 |

### Épica 4. Pendientes de la Etapa 1
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 13 | Galería de varias fotos en el detalle | Media | 2 |
| 14 | Ordenar el catálogo por recientes o por edad | Baja | 2 |
| 15 | Botón de contacto por WhatsApp | Media | 1 |
| 16 | Compartir la ficha de un animal | Baja | 2 |
| 17 | Modo oscuro | Baja | 2 |

### Épica 5. Nuevas funciones
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 18 | Como ciudadano, quiero reportar un animal en la calle con foto y ubicación | Media | 8 |
| 19 | Como adoptante, quiero recibir notificaciones de animales que coincidan con mis filtros | Baja | 5 |
| 20 | Sección de información sobre esterilización, vacunación y cuidados | Media | 2 |

### Épica 6. Calidad y despliegue
| ID | Historia / tarea | Prioridad | Est. |
|----|------------------|-----------|:----:|
| 21 | Reglas de seguridad de Firestore y Storage | Alta | 3 |
| 22 | Estados de carga, error y sin conexión en todas las pantallas | Alta | 3 |
| 23 | Pruebas con usuarios del MVP e incorporación de retroalimentación | Media | 3 |
| 24 | Generar APK firmado y desplegar la app | Alta | 3 |


---
