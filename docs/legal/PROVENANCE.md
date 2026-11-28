# Provenance

Not legal advice. Unknown values are `NOASSERTION`.

- Repository: tlania-sounds-es-mx (`git remote -v`: `official` = https://github.com/tlaniapbx/tlania-sounds-es-mx). No `upstream` remote exists.
- Upstream of the repository: none. It is Tlania-original Debian packaging of the APBX voice set; it is not a fork of an IssabelFoundation repository.
- Upstream of the content: Asterisk prompt texts (Sangoma Technologies, CC-BY-SA-3.0) adapted to Spanish (Mexico); tones, beeps and silences copied unchanged from the upstream Spanish core sounds. Audio generated with ElevenLabs model eleven_v4 (terms evidence: owner's confirmation of 2026-11-23 only).
- Upstream branch and commit: NOASSERTION (not derivable offline; history was rewritten once).
- Original license by evidence: CC-BY-SA-3.0 for audio and texts (`debian/copyright`); GPL-2.0-only for the packaging (`debian/copyright` "Files: debian/*", `LICENSE`).
- Tlania changes: packaging, and the generated Spanish (Mexico) audio (core 598 and extra 1344 prompts per format) in release assets pinned by `sources/tlania-sounds-es-mx.sha256`.
- Lineage of the Tlania distribution: Issabel 5, derived from Elastix (see `NOTICE`).
