# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Personas que instalan la aplicación como una utilidad o entretenimiento para crear botones de sonido personalizados y usarlos cuando lo necesiten.

## Product Purpose

Permitir crear fácilmente botones que reproduzcan al instante sonidos guardados localmente en el teléfono. El producto tiene éxito cuando el usuario puede configurar botones con facilidad, reconocer visualmente los que ha creado y activar rápidamente el sonido deseado.

## Positioning

Una soundboard personalizable donde cada persona crea sus propios botones para reproducir los sonidos que elige.

## Capabilities and Constraints

- La aplicación se dirige a Android y está implementada con Flutter.
- El modelo de producto contempla botones con nombre, ruta de audio, color, favorito y estado habilitado; la aplicación permite gestionarlos.
- Requisito de producto: reproducir sonidos almacenados localmente en el dispositivo y hacer que su activación sea inmediata.
- Pendiente de decidir: cómo selecciona o incorpora el usuario archivos de sonido desde el dispositivo.
- En el código actual, la acción del botón todavía no está conectada a un reproductor de audio.

## Evidence on Hand

- `assets/sounds/pedo.mp3` es el archivo de sonido incluido actualmente en el repositorio; no demuestra por sí solo un flujo de importación de sonidos del usuario.

## Product Principles

- Hacer rápida e intuitiva la creación de botones.
- Permitir reconocer los botones creados de un vistazo.
- Reproducir el sonido elegido inmediatamente al activar su botón.
- Mantener la personalización de los botones al servicio de su identificación y uso.
