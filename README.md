# Medicinas de mamá

App para Android que avisa a la hora de cada pastilla (con el nombre y la dosis) y recuerda las citas médicas y exámenes, aunque la app esté cerrada y el teléfono bloqueado.

## Descargar e instalar

1. En el teléfono Android abre la sección **Releases** de este proyecto y descarga **MedicinasMama.apk**
   (enlace directo a la última versión: `https://github.com/Aulaalada/medicinas-mama/releases/latest/download/MedicinasMama.apk`).
2. Abre el archivo. Si el teléfono lo pide, permite **instalar apps de esta fuente**.
3. Abre la app, escribe tu nombre, elige un color y toca **Activar alarmas**. Acepta los permisos de **notificaciones** y de **alarmas y recordatorios**.
4. Toca **Probar alarma** para comprobar que suena con el teléfono bloqueado.

Para que las alarmas no se retrasen: Ajustes › Apps › Medicinas de mamá › Batería › **Sin restricciones**.

## Versión web (iPhone)

Se publica sola en `https://aulaalada.github.io/medicinas-mama/` (archivo `.github/workflows/pages.yml`).
En el iPhone: ábrela en Safari › Compartir › **Agregar a pantalla de inicio**. Con la misma cuenta y el mismo código familiar se ve todo; para que suenen las alarmas con la pantalla bloqueada usa **Guardar en el calendario**.

## Listas

- **Medicinas de mamá**: la ve toda la familia (código familiar).
- **Mis medicinas**: privada, solo la ve tu cuenta.

## Cómo se arma

Cada cambio que se sube a la rama `main` hace que GitHub Actions arme el APK y lo publique en **Releases** (archivo `.github/workflows/android.yml`).

- `www/index.html`: toda la app (pantallas, medicamentos, citas, colores).
- `capacitor.config.json`: nombre e identificador de la app.
- `scripts/prepare-android.sh`: íconos, permisos y número de versión.
- `keystore/debug.keystore`: firma fija para que las actualizaciones se instalen encima sin borrar los datos.

Los datos (medicinas, citas, tomas) se guardan solo en el teléfono; no se suben a este proyecto.
