# tlania-sounds-es-mx

Paquete Debian de las locuciones de Asterisk 24 en español de México con la voz de **Tania**,
la mascota VTuber de Tlania, una distribución de central telefónica (PBX) basada en Issabel,
construida sobre Debian 13 "trixie".

Las locuciones vienen del proyecto de voces APBX (set 1.0.0): voz generada con ElevenLabs a
partir de una voz propia del proyecto, con los textos de Asterisk adaptados al español de
México. El español es el idioma por defecto de un sistema Tlania nuevo (`defaultlanguage = es`
en el `asterisk.conf` de `tlania-asterisk`); el inglés sigue disponible.

## Paquetes

| Paquete | Contenido |
|---|---|
| `tlania-asterisk-sounds-core-es` | Locuciones del núcleo (598) en `/var/lib/asterisk/sounds/es`, formatos GSM, G.711 u-law, G.711 a-law y G.722. `Provides: asterisk-core-sounds-es`, `-gsm`, `-g722`, `asterisk-prompt-es`, `asterisk-prompt-es-mx`, `asterisk-sounds-core-es-gsm`. Recomienda `-extra-es` |
| `tlania-asterisk-sounds-extra-es` | Locuciones *extra* (1344: frases de IVR, domótica, clima…), mismos formatos. `Provides: asterisk-extra-sounds-es`, `-gsm`, `-g722`. Asterisk no publica un set *extra* en español |

Los formatos `wav` y `sln16` del set no se empaquetan.

### Origen y actualización desde `tlania-asterisk`

Hasta `tlania-asterisk` 24.0.0-6 estos dos paquetes salían del paquete fuente de Asterisk; desde
24.0.0-7 salen de este (FX-29), para que una revisión nueva de Asterisk no vuelva a subir 82 MB
de locuciones sin cambios.

- **Versión** `24.0.0+1.0.0-1`: `24.0.0` es la serie de locuciones de Asterisk 24 que siguen los
  textos y `1.0.0` el set de voces de APBX. Es mayor que `24.0.0-6`, la última versión que
  construyó `tlania-asterisk`, así que `apt` actualiza los paquetes a esta fuente sin *epoch*.
- **Sin conflictos de archivos**: mismos nombres de paquete y la misma lista de archivos que en
  24.0.0-6; la actualización reemplaza cada paquete por su versión nueva. `-extra-es` conserva
  `Breaks`/`Replaces: tlania-asterisk-sounds-core-es (<< 24.0.0-6~)` para quien venga de las
  locuciones de upstream 1.6.1 (`tlania-asterisk` ≤ 24.0.0-5). `tlania-asterisk` sigue
  recomendando `tlania-asterisk-sounds-core-es`.

## Compilar

El paquete fuente usa el formato `3.0 (quilt)` (decisión D41): los ocho tarballs de APBX, uno
por set y formato (`apbx-{core,extra}-sounds-es-{gsm,ulaw,alaw,g722}-current.tar.gz`, de 2,6 a
18,4 MB, 92 MB en total), son los tarballs `orig` sin cambios. El núcleo en GSM es el tarball
principal (queda en la raíz del árbol); los otros siete son los componentes `core-<F>` y
`extra-<F>`. No se guardan en el repositorio: son los *assets* del
[release v1.0.0](https://github.com/tlaniapbx/tlania-sounds-es-mx/releases/tag/v1.0.0) de este
repositorio (con su `SHA256SUMS`). `sources/tlania-sounds-es-mx.sha256` fija su suma SHA-256 y
`sources/get-orig.sh` los descarga (o los toma de un caché), los comprueba con
`sha256sum --check --strict` y arma el árbol de fuentes con `debian/`:

```sh
TLANIA_SOUNDS_TOKEN=… sources/get-orig.sh ../build ../tarballs
cd ../build/tlania-sounds-es-mx-24.0.0+1.0.0
dpkg-buildpackage -us -uc
```

Mientras el repositorio sea privado, la descarga necesita un token de GitHub con lectura en
`TLANIA_SOUNDS_TOKEN` (se envía solo a `api.github.com`, desde un archivo de cabecera, nunca en
la línea de órdenes; la CI usa el token del propio flujo de trabajo). Sin token, se copian al
caché (segundo argumento) o se indica un directorio que los tenga, por ejemplo el `dist/` de una
copia de APBX:

```sh
TLANIA_SOUNDS_DIR=~/github/APBX/dist sources/get-orig.sh ../build ../tarballs
```

Después de `get-orig.sh` la compilación no usa la red.

## Pruebas

- `tests/deb_metadata_test.sh`: nombres, versión (mayor que 24.0.0-6, sin *epoch*), `Provides`,
  `Breaks`/`Replaces`, los 598 + 1344 prompts en los cuatro formatos, permisos y que núcleo y
  *extra* no compartan archivos. Recibe el directorio de los `.deb` en `TLANIA_DEB_DIR`.
- `tests/deb_upgrade_test.sh`: actualización real desde los paquetes de `tlania-asterisk`
  24.0.0-6 (sin conflictos de archivos, misma lista de archivos, `core show sound` en los cuatro
  formatos), eliminación y purga; como root en un sistema Debian 13 con systemd que se pueda
  descartar (por ejemplo un contenedor de `tlania/base:deb13`). La CI no la ejecuta
  (`.github/ci/skip`); para instalar los paquetes usa un `tlania-asterisk` vacío
  (`.github/ci/standins`).
- `tests/no_issabel_test.sh` y `tests/no_external_endpoints_test.sh`: las compuertas comunes de
  Tlania.

```sh
TLANIA_DEB_DIR=../build tests/deb_metadata_test.sh
TLANIA_OLD_DEB_DIR=… TLANIA_DEB_DIR=../build tests/deb_upgrade_test.sh
```

## Licencia y créditos

Las locuciones se distribuyen bajo CC-BY-SA-3.0, como los textos de Asterisk de los que se
adaptan; los tonos, pitidos y silencios vienen sin cambios de las locuciones en español de
upstream (Sangoma Technologies). La confirmación de que el plan de ElevenLabs permite
redistribuir el audio generado está pendiente (T20.3). El empaquetado de este repositorio se
distribuye bajo la GNU General Public License versión 2 (`LICENSE`). Detalle en
`debian/copyright` y `NOTICE`.

Tlania se distribuye con paquetes de Debian 13; Tlania no es Debian ni está respaldada por el
proyecto Debian.
