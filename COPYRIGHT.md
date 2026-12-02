# Copyright - tlania-sounds-es-mx

Este documento no constituye asesoría legal ni una certificación de cumplimiento legal. Los datos
provienen de `debian/copyright`, de `NOTICE` y de `README.md`; los valores desconocidos se escriben
`NOASSERTION`.

Tlania PBX es un proyecto independiente de código abierto basado en Issabel 5. Los avisos de
copyright originales se conservan sin cambios en cada archivo (el origen de este repositorio está
descrito en `docs/legal/PROVENANCE.md`). El titular del crédito de Tlania es Evert Daniel Romero
Garrido <tlaniapbx@gmail.com>; se registra solo para modificaciones propias verificadas o para
archivos originales, nunca para código de origen externo (*upstream*).

## Titulares por componente

| Componente | Dónde | Titular | Licencia | Origen |
|---|---|---|---|---|
| Empaquetado de Debian (`debian/*`), CI, pruebas, manifiestos de fuentes, documentos | este repositorio | 2026 Evert Daniel Romero Garrido | GPL-2.0-only (el `LICENSE` de la raíz cubre solo este empaquetado) | Original de Tlania |
| Mensajes de voz es-MX (conjunto de voces APBX 1.0.0, básico y extra, gsm/ulaw/alaw/g722) | recursos de la publicación, no se almacenan en git | 2026 Evert Daniel Romero Garrido (proyecto de voces APBX); Sangoma Technologies Corporation (Digium, Inc.) por los textos originales de los mensajes | CC-BY-SA-3.0 (nunca GPL) | voz generada con síntesis de voz de ElevenLabs; textos adaptados de los mensajes de Asterisk |
| Tonos, pitidos y silencios | recursos de la publicación | Sangoma Technologies Corporation (Digium, Inc.) | CC-BY-SA-3.0 | copiados sin cambios de los sonidos básicos en español del proyecto original |
| `docs/images/*.webp` | este repositorio | Evert Daniel Romero Garrido (titular declarado) | no determinada (`LicenseRef-Tlania-Unresolved`) | NOASSERTION |

## Original y trabajo de Tlania

- **Original:** los textos de los mensajes en español son una adaptación de los textos de los mensajes de Asterisk (Sangoma Technologies, CC-BY-SA-3.0); el audio en sí es trabajo nuevo de Tlania.
- Los avisos de copyright, los autores, los titulares y los avisos de licencia originales se conservan sin cambios; no se quitó ni se reemplazó ninguno.
- El crédito de Tlania se añade solo para modificaciones verificadas o archivos originales, nunca para código heredado.
- El texto de la cabecera de cada archivo determina su licencia; las etiquetas de `LICENSE`, `NOTICE`, `README.md` y `debian/copyright` no la sustituyen.
- Los componentes de terceros conservan sus propios titulares y licencias (ver `THIRD_PARTY.md`).

## Archivos sin licencia determinada

Los archivos sin cabecera de licencia se asignan en `REUSE.toml` a `LicenseRef-Tlania-Unresolved`:
la licencia no está determinada y ese marcador no concede ninguna licencia. El registro de casos
pendientes está en `reports/license-audit/unresolved-licenses.csv`, en el repositorio
[tlania-distro](https://github.com/tlaniapbx/tlania-distro).

El logotipo y el arte de `docs/images/` no tienen licencia ni autor documentados: el titular
declarado es Evert Daniel Romero Garrido y la licencia no está determinada.

- Los términos de uso comercial y redistribución de ElevenLabs descansan en la confirmación del propietario del proyecto con fecha 2026-11-23; no se almacena ninguna copia de los términos (caso abierto; véase `MEDIA-LICENSE-COMPLIANCE.md` en tlania-distro).

La distribución Tlania deriva de Issabel (Issabel Foundation and contributors), que a su vez deriva
de Elastix (PaloSanto Solutions S.A.); issabelPBX deriva de FreePBX 2.x. El linaje se conserva en
`NOTICE`. El nombre y el logotipo de Tlania, como marca, no están licenciados por la concesión de
derechos de autor.
