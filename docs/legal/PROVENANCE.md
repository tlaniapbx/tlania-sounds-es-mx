# Procedencia - tlania-sounds-es-mx

Este documento no constituye asesoría legal. Registra de dónde proviene `tlania-sounds-es-mx` para poder
rastrear la cadena de licencias. Los valores desconocidos se escriben `NOASSERTION`; ninguno se
supone.

| Dato | Valor | Evidencia |
|---|---|---|
| Repositorio de Tlania | https://github.com/tlaniapbx/tlania-sounds-es-mx | `git remote -v`: `official` |
| Proyecto original (upstream) | Ninguno: es empaquetado de Debian original de Tlania del conjunto de voces APBX; no es una bifurcación de un repositorio de IssabelFoundation | No existe ningún remoto `upstream` |
| Rama del upstream | NOASSERTION | NOASSERTION; no se puede obtener sin conexión |
| Commit del punto de bifurcación | NOASSERTION | El historial se reescribió una vez con filter-repo; no aplica |
| Primer commit local | NOASSERTION | No se puede calcular sin conexión |
| Licencia original (por evidencia) | CC-BY-SA-3.0 para el audio y los textos; GPL-2.0-only para el empaquetado | `debian/copyright` (`Files: debian/*`), `LICENSE` |
| Origen del contenido | Textos de los mensajes de Asterisk (Sangoma Technologies, CC-BY-SA-3.0) adaptados al español (México); tonos, pitidos y silencios copiados sin cambios de los sonidos básicos en español del proyecto original; audio generado con el modelo eleven_v4 de ElevenLabs | Evidencia de los términos: solo la confirmación del propietario del 2026-11-23 |
| Linaje de la distribución Tlania | Issabel 5, derivado de Elastix | `NOTICE` |

## Cambios de Tlania

Empaquetado y el audio en español (México) generado (básico: 598 y extra: 1344 mensajes por formato) en los recursos de la publicación fijados por `sources/tlania-sounds-es-mx.sha256`.

## Notas

La cadena de origen es Elastix (PaloSanto Solutions S.A.), luego Issabel y luego Tlania PBX. Las
licencias sin determinar se registran en `reports/license-audit/unresolved-licenses.csv` del
repositorio [tlania-distro](https://github.com/tlaniapbx/tlania-distro); los archivos asignados a
`LicenseRef-Tlania-Unresolved` en `REUSE.toml` forman parte de ese registro. Evidencia y puntos
abiertos: `COPYRIGHT.md`, `REUSE.toml`, `NOTICE` y `THIRD_PARTY.md`.
