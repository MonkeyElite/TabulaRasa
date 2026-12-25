# First campaign · A settlement that changes while you are away

A player walks through a small settlement, meets a resident and learns what that resident knows. The player leaves wood, moves away while the simulation keeps ticking and returns. Did anyone choose to use it? What changed, who crossed the bridge and how can we tell?

The experiment and the game share an authoritative simulation. Preserve the separation of World state, agent intentions, validated simulation actions and generic execution described in the [Vault](../../TabulaRasaVault/00-General-Guide.md). Keep the Inspector as a developer surface. Dialogue must work without an LLM and admit unknowns. Keep existing behavior outside the issue scope.

## Work graph

The linked issues define paths, allowed edits, commands, deliverables and exclusions. Every path starts at accepted TR-00. A dependency means merged, main verified and contract available. The [tracker](https://github.com/MonkeyElite/TabulaRasa/issues/1) records current release decisions.

| Task | Needs | Evidence to bring to review |
| --- | --- | --- |
| [TR-00](https://github.com/MonkeyElite/TabulaRasa/issues/3) Bootstrap | Owner and independent review | Protected PR, tested credentials and dispatch, healthy main |
| [TR-01](https://github.com/MonkeyElite/TabulaRasa/issues/4) Measurement | 00 | Extend Runner, short/long history and stage distributions |
| [TR-02](https://github.com/MonkeyElite/TabulaRasa/issues/5) Birth | 00 | Autonomous newborn, two parents, traits and later action |
| [TR-03](https://github.com/MonkeyElite/TabulaRasa/issues/6) Continuation | 00 | Round trip, state diff and next random decision |
| [TR-04](https://github.com/MonkeyElite/TabulaRasa/issues/7) Browser 3D | 00 | Separate marked fixture, movement, camera and interaction |
| [TR-05](https://github.com/MonkeyElite/TabulaRasa/issues/8) Player protocol | 00 | Validated, idempotent commands and compact knowledge-limited view |
| [TR-06](https://github.com/MonkeyElite/TabulaRasa/issues/9) Paired experiments | 01, 02 | Inheritance, learner and recipient outcomes |
| [TR-07](https://github.com/MonkeyElite/TabulaRasa/issues/10) Engine trial | 00 + agreed fixture, 04 for decision | Equivalent trial, measured comparison and reviewed client choice |
| [TR-08](https://github.com/MonkeyElite/TabulaRasa/issues/11) Repair | 05 | Wood provenance, independent task and traversed route |
| [TR-09](https://github.com/MonkeyElite/TabulaRasa/issues/12) Live game | 04, 05, 07, 08 | Live leave/return and delivery/frame measurements |
| [TR-10](https://github.com/MonkeyElite/TabulaRasa/issues/13) Acceptance | 01, 03, 06, 09 | Reproduction, regressions, limitations and human verdict |

## Trial record

- For each arm record commit, runtime, configuration, seed, intervention tick, observation interval, expected effect and sufficiency rule in advance. Keep raw per-seed outcomes including extinction, insufficient samples, no change and errors. Fast CI checks invariants. Publish longer multi-seed trials separately with replay commands.
- Use fresh paired runs with matched seeds and times. A draft, snapshot, subset hash or successful load cannot establish continuation. Compare uninterrupted and restored health, learning, memory, knowledge, tasks, routes, reservations, randomness and subsequent actions. A negative audit is useful evidence and keeps the fresh-run requirement in force.
- Survival for 1,000 ticks cannot establish that a birth occurred. Trace actual births and compare newborn cohorts within species. Distinguish no births, no inherited shift and no behavioral effect. Show later use by the learner and separately by a recipient of shared knowledge or technology. A higher counter alone is insufficient.
- For no wood, offered but unused wood and wood consumed in repair, correlate lot, quantities, decisions, reservation, task, structure, topology and actual crossing by tick. Explain confounders. A cosmetic change or scripted reward fails.
- Trial both clients on the same marked fixture, population, path, camera, interaction, resolution and comparable hardware. Record backend, startup, input and frame latency, usability, packaging and integration costs. No engine selection by default. Measure tick execution, snapshot construction, serialization, network delivery and client frames independently. No core rewrite in this campaign.

## Stop condition

Finish at a reproducible live causal loop with grounded speech, intact Inspector, accepted evidence, explicit limitations, healthy main and owner acceptance. A fixture screenshot or unit tests alone cannot establish gameplay. Human perception and playability remain **pending** until someone actually plays and records a verdict. Close the milestone and stop dispatch. Further simulation research and larger game ambitions require a new scope.
