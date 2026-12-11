# Infected behavior — owner direction

Roadmap links: A03, C04, P02, P07, V04. Design input only; does not close any packet.

## Approved direction
- Default infected are slow, weak, relentless shambling human zombies, inspired by George Romero's zombie behavior.
- Aggressive runner variants use frantic sprinting and collective swarm behavior inspired by World War Z. Extract behavior only; do not copy characters, assets, environments or gameplay systems.
- Preserve recognizable human anatomy. Massive hordes traverse the dedicated tower-defense lane, not an open-world combat map.
- Explosions and impacts should produce visible physical reactions, including ragdolls where budget permits.

## Proposed implementation contract (not yet approved balance)
Use separate data-driven movement profiles; deterministic seeded variation; lane progress as authoritative movement; bounded lateral offsets and local crowd compression. Avoid per-agent expensive path searches. Climbing is a later gated capability, not a prerequisite for basic walkers. Keep gameplay death and rewards independent of cosmetic physics. Pool ragdolls and cap their lifetime and count. Distant representations must not create duplicate damage or rewards.

## Acceptance evidence
1. Walkers are visibly slower and weaker than runners in a same-distance test.
2. Both profiles reach the objective without leaving valid lane bounds or blocking wave completion.
3. Death awards exactly once, including when ragdoll allocation is exhausted.
4. Report measured frame times, live counts and device settings before promising any horde capacity.
5. Use original or cleared human rigs and clips; record license and source in asset ledger.

Exact speed, health, lane dimensions, wave mix and horde limits remain provisional until balance and device testing. Coordinate with the live roadmap owner before integration.
