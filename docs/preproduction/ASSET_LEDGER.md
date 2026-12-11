# A01 | File-by-file asset ledger

The [structured ledger](asset_ledger.json) carries the eight byte-verified [F04 candidates](ASSET_INTAKE.md), with SHA-256, credit, exact rights evidence or missing proof, dependency checks, intended V2 use, import state and fallback. It authorizes no downloads, uploads, imports, or new character generation.

A fingerprint verifies the file examined, not the legal license. The Arrow Tower and Zombie Woman probes confirmed those exact assets’ CC BY 4.0 notices. The unused Zombie Runner and the ryokan stay held pending their scoped validation and rights review; DRIFTWORKS is held from this public repo because the integration-only terms do not authorize distributing stand-alone source. Aurora's notice is sample-scoped, not evidence for a commercial pack. For missing assets, keep gameplay readable with original primitives rather than shipping unverified substitutes.

Track separately: direct file vs. metadata only, private probe vs. public resource, dependency state, and release clearance. Record original creator listing and license proof for the exact SHA before changing status. `python3 tools/asset_ledger_check.py` rejects promoted assets without the required provenance. No legacy project source was copied; there are no release imports.
