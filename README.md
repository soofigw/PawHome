# PawHome

## Descripción

PawHome es una aplicación móvil para iOS orientada a la
búsqueda, localización y recuperación de mascotas perdidas,
así como al bienestar animal en Torreón, Coahuila.

La aplicación permite registrar mascotas perdidas y
encontradas, consultar publicaciones, registrar avistamientos
y dar seguimiento a situaciones de abandono, maltrato o
animales en peligro.

## Objetivo

Facilitar el registro y seguimiento de mascotas perdidas
y encontradas mediante herramientas de geolocalización,
recursos multimedia y almacenamiento local de información,
promoviendo la participación comunitaria y el bienestar animal.

## Funcionalidades

### Mascotas perdidas y encontradas

- Creación, consulta, edición y eliminación de publicaciones.
- Registro de características físicas y datos de contacto.
- Selección de fotografías desde la galería.
- Registro de la fecha y ubicación del incidente.
- Registro de recompensas opcionales.
- Búsqueda y filtrado de publicaciones.
- Seguimiento de mascotas bajo resguardo.

### Geolocalización y mapas

- Obtención de la ubicación mediante GPS.
- Selección manual de ubicaciones en un mapa.
- Visualización de mascotas mediante marcadores.
- Cálculo de distancias respecto al usuario.
- Ordenamiento de publicaciones por cercanía.
- Visualización de radios de búsqueda.
- Actualización de la zona de búsqueda mediante avistamientos.
- Alertas locales de proximidad en primer plano.

### Avistamientos y seguimiento

- Registro de nuevos avistamientos.
- Historial de ubicaciones y observaciones.
- Registro de evidencia fotográfica.
- Información de contacto de las personas que brindan ayuda.
- Seguimiento de mascotas bajo resguardo temporal.

### Recursos multimedia y gestos

- Selección de múltiples fotografías desde la galería.
- Visualización de imágenes en pantalla completa.
- Grabación y reproducción de mensajes de voz del propietario.
- Desplazamiento entre fotografías.
- Ampliación de imágenes mediante gestos de pellizco
  y doble toque.
- Desplazamiento de imágenes ampliadas mediante arrastre.

### Favoritos y reencuentros

- Registro y consulta de mascotas favoritas.
- Actualización del estado de las publicaciones.
- Registro de mascotas reunidas con sus familias.
- Cálculo de los días transcurridos durante la búsqueda.
- Sección de mascotas que regresaron a casa.

### Bienestar animal

- Registro de animales heridos, enfermos, abandonados
  o en situaciones de maltrato y peligro.
- Registro de ubicación, descripción y evidencia fotográfica.
- Consulta, edición y eliminación de reportes.
- Seguimiento mediante estados pendiente, reportado y resuelto.
- Generación de mensajes para solicitar ayuda mediante WhatsApp.
- Acceso a los canales de Atención Ciudadana de Torreón.

## Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| Swift | Lenguaje de programación |
| SwiftUI | Interfaz gráfica y navegación |
| SwiftData | Almacenamiento local persistente |
| CoreLocation | Obtención de ubicación y cálculo de distancias |
| MapKit | Mapas, marcadores y radios de búsqueda |
| PhotosUI | Selección de fotografías |
| AVFoundation | Grabación y reproducción de audio |
| UserNotifications | Notificaciones locales |
| Git y GitHub | Control de versiones |
| Xcode | Entorno de desarrollo |

## Arquitectura del proyecto

El proyecto utiliza una organización basada en MVVM,
separando los modelos de datos, las vistas, la lógica
de los formularios y los servicios del dispositivo.

- App: configuración inicial y navegación principal.
- Models: modelos de datos y enumeraciones.
- Views: pantallas y flujos de navegación.
- ViewModels: lógica de formularios y validaciones.
- Components: componentes reutilizables de interfaz.
- Services: ubicación, audio, notificaciones y contacto.
- Utilities: funciones auxiliares.
- Resources: recursos gráficos y configuración visual.

## Almacenamiento de datos

PawHome utiliza SwiftData para almacenar información
localmente en el dispositivo.

Los modelos permiten conservar publicaciones de mascotas,
fotografías, grabaciones de voz, contactos, avistamientos,
favoritos y reportes de bienestar animal.

La información permanece disponible después de cerrar
y volver a abrir la aplicación.

## Permisos del dispositivo

La aplicación solicita los permisos necesarios para:

- Acceder a la ubicación del usuario.
- Utilizar el micrófono para grabar mensajes de voz.
- Mostrar notificaciones locales.

La selección de fotografías se realiza mediante el selector
de imágenes proporcionado por el sistema operativo.

## Instalación y ejecución

1. Clonar el repositorio:

   git clone https://github.com/soofigw/PawHome.git

2. Abrir PawHome.xcodeproj en Xcode.
3. Seleccionar un simulador o dispositivo iOS compatible.
4. Configurar la firma del proyecto si se utiliza
   un dispositivo físico.
5. Compilar y ejecutar la aplicación.

## Alcance de la versión

PawHome es un proyecto académico que utiliza almacenamiento
local y no requiere un servidor externo para gestionar
sus registros.

Las publicaciones no se sincronizan entre dispositivos.
Las alertas de proximidad funcionan en primer plano.

Los reportes de bienestar animal se almacenan localmente.
El envío de mensajes a las autoridades requiere la
confirmación del usuario desde WhatsApp.

## Contexto académico

Proyecto final de la asignatura Desarrollo de Aplicaciones
para iOS del Instituto Tecnológico de la Laguna.
