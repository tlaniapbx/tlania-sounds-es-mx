# Copyright

Not legal advice and not a legal certification. Facts are taken from `debian/copyright`, `NOTICE` and `README.md`. Unknown values are `NOASSERTION`.

| Component | Where | Holder | License | Origin |
|---|---|---|---|---|
| Debian packaging (`debian/*`), CI, tests, source manifests, documents | this repository | 2026 Evert Daniel Romero Garrido | GPL-2.0-only (the root `LICENSE` covers this packaging only) | Tlania original |
| es-MX voice prompts (APBX voice set 1.0.0, core and extra, gsm/ulaw/alaw/g722) | release assets, not stored in git | 2026 Evert Daniel Romero Garrido (APBX voice project); Sangoma Technologies Corporation (Digium, Inc.) for the original prompt texts | CC-BY-SA-3.0 (never GPL) | speech generated with ElevenLabs text to speech; texts adapted from Asterisk prompts |
| Tones, beeps and silences | release assets | Sangoma Technologies Corporation (Digium, Inc.) | CC-BY-SA-3.0 | copied unchanged from the upstream Spanish core sounds |
| `docs/images/*.webp` | this repository | Evert Daniel Romero Garrido (declared owner) | not determined (`LicenseRef-Tlania-Unresolved`) | NOASSERTION |

The ElevenLabs commercial-use and redistribution terms rest on the project owner's confirmation dated 2026-11-23; no terms snapshot is stored (open incident MED-03 in tlania-distro `MEDIA-LICENSE-COMPLIANCE.md`). The Tlania distribution derives from Issabel (Issabel Foundation and contributors), which derives from Elastix (PaloSanto Solutions S.A.); see `NOTICE`.

Original vs modified: the Spanish prompt texts are an adaptation of Asterisk prompt texts (Sangoma Technologies, CC-BY-SA-3.0); the audio itself is new Tlania work.
