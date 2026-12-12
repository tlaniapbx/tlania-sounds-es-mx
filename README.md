<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo-horizontal-fondo-oscuro-640.png">
    <img src="docs/images/logo-horizontal-640.png" alt="Logotipo de Tlania PBX: emblema de la T con greca y el nombre TLANIA PBX" width="420">
  </picture>
</p>

<h1 align="center">La voz de Tania</h1>

<p align="center">
  <strong>Los mensajes de voz de Tlania, en español de México.</strong><br>
  Parte de <strong>Tlania</strong> · Software libre<br>
  <strong>Versión 0.1.0-beta.2 (beta)</strong>
</p>

> **Versión beta.** Tlania funciona de punta a punta y las funciones de la versión 0.1.0 ya están
> definidas, pero sigue en pruebas y corrección de errores: todavía puede cambiar y tener errores.
> Recomendamos probarla en equipos de prueba y no en una central que esté dando servicio. Los
> comentarios y reportes de errores son bienvenidos.

<p align="center">
  <img src="docs/images/greca_escalonada_piramide.png" alt="" width="820">
</p>

## ¿Qué es?

Este repositorio contiene el juego completo de **mensajes de voz en español de México** de
Tlania, locutados con la voz de **Tania**, la VTuber mascota del proyecto. Son los audios que
escuchan quienes llaman a la central y los usuarios de las extensiones.

## ¿Qué incluye?

- **Más de 1,900 mensajes:** saludos, menús, buzón de voz ("tiene un mensaje nuevo…"), números,
  fechas y horas, conferencias, colas de espera, desvíos, avisos del sistema y mucho más.
- **Dos juegos:** el básico, que usa la central en cada llamada, y el adicional, con mensajes
  para funciones extra.
- **Calidad para telefonía:** en los formatos que usan los teléfonos y proveedores (GSM,
  G.711 µ-law y A-law, y G.722 de alta definición).

## Dentro de Tlania

- **Español por defecto:** una instalación nueva de Tlania ya contesta y guía en español; el
  inglés sigue disponible para quien lo necesite.
- **Se instalan y actualizan solos:** llegan como paquetes del sistema junto con la central.

## Cómo obtenerlo

Viene incluido en Tlania. Se instala con la **imagen de instalación (ISO)** o con la
**instalación por red** sobre un Debian 13 recién instalado; las instrucciones, descargas y el
manual del usuario están en [tlania-distro](https://github.com/tlaniapbx/tlania-distro). Una vez instalado se administra desde el
navegador y se mantiene al día con las actualizaciones del sistema.

## Sobre qué funciona

Tlania usa una base moderna y con soporte a largo plazo: **Debian 13**, **Asterisk 24 LTS**,
**PHP 8.4** y **MariaDB**.

Tlania sigue [Versionado Semántico](https://semver.org/lang/es/): la versión actual es una
versión beta y **1.0.0** será la primera versión estable. Los detalles están en el README de
[tlania-distro](https://github.com/tlaniapbx/tlania-distro#versiones).

## El proyecto Tlania

La voz de Tania es una de las piezas del proyecto, que vive en
[github.com/tlaniapbx](https://github.com/tlaniapbx): la consola web
([tlaniaPBX](https://github.com/tlaniapbx/tlaniaPBX)), los módulos (reportes, seguridad, correo,
sistema y más), el motor de telefonía, las voces de Tania y la distribución completa con su
instalador y su manual ([tlania-distro](https://github.com/tlaniapbx/tlania-distro)).

**Para desarrolladores:** la guía para contribuir está en [CONTRIBUTING.md](CONTRIBUTING.md).

## Sobre este repositorio

Este repositorio contiene el empaquetado de las locuciones, no los audios: `sources/` trae
`get-orig.sh` y la lista de sumas de verificación con las que se arma el árbol de fuentes a
partir de los archivos de audio, y `debian/` define el empaquetado. Produce dos paquetes
Debian, `tlania-asterisk-sounds-core-es` (juego básico) y `tlania-asterisk-sounds-extra-es`
(juego adicional), ambos de arquitectura `all` y dependientes de `tlania-asterisk`. Las
pruebas están en `tests/` (scripts bash que revisan los `.deb` construidos) y la integración
continua las ejecuta con `.github/ci/deb13.sh` sobre Debian 13; los pasos para correrlas en su
equipo están en [CONTRIBUTING.md](CONTRIBUTING.md). Para reportar un problema, abra un caso en
los [Issues](https://github.com/tlaniapbx/tlania-sounds-es-mx/issues) del repositorio.

## Licencia

Las locuciones se distribuyen bajo CC BY-SA 3.0, como los textos de Asterisk de los que se
adaptan; los tonos, pitidos y silencios vienen sin cambios de las locuciones en español de
Asterisk (Sangoma Technologies). La cuenta del proyecto tiene un plan de pago de ElevenLabs
cuyos términos permiten el uso comercial y la redistribución del audio generado. El empaquetado de este repositorio se
distribuye bajo la GNU General Public License versión 2 (`LICENSE`); esa licencia no cubre el audio. Detalle en
`debian/copyright`, `NOTICE` y `COPYRIGHT.md`.

Tlania se distribuye con paquetes de Debian 13; Tlania no es Debian ni está respaldada por el
proyecto Debian.

## Aviso sobre terceros

Todos los nombres de productos y empresas son marcas comerciales™ o marcas registradas® de sus
respectivos titulares; su uso no implica afiliación ni respaldo. ASTERISK y DAHDI son marcas
registradas de Digium, Inc.

## Créditos

Tlania está basada en [Issabel 5](https://www.issabel.org/) y es software de código abierto.
Este repositorio conserva las licencias y los avisos de copyright del software original.

La voz de Tania fue generada con [ElevenLabs](https://elevenlabs.io) a partir de una voz propia del
proyecto; los textos adaptan al español de México los mensajes originales de Asterisk.

Tlania es desarrollada por **Evert Daniel Romero Garrido**
([tlaniapbx@gmail.com](mailto:tlaniapbx@gmail.com)).
