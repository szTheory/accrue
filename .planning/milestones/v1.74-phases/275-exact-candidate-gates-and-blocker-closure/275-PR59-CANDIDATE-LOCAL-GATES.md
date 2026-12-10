# Phase 275 local gates

Initial candidate source: 891ed451b16905ea4a71d6b3653310202bb10b5e

Frozen repair successor: dbb8fad9294a85613d89d3d60850bd2593851e89

Candidate lineage: 891ed451b16905ea4a71d6b3653310202bb10b5e -> d0e164a376c1b48d104020799b7d430609e6a4be -> 9fd207e37f457ffa44948ecad52c44ee5188dee9 -> 75c43b99ee9d51129f3cd22d3d8bf112cc1b99c4 -> 7b4e9d8b22852e99c6bbe1682266337b0e235bc6 -> 7cf960d370bc52937a4b4db73288729202953b49 -> ff77dd2bafe9a37089aea8d362b9f3b47d1d5ded -> a087caf823d982c7fd13518cfd22b0daaae409db -> eb2b421d4408c46f8fff8a4b92f17c1a1358b667 -> a4758ee9a2aa424dad39e6a24f42400cf05d749b -> f4304e264354db5427b0fa92ffd41e6783e2b4bc -> 4250530c3f0baa6a9caf3a1b033c8803577ccd78 -> 077418030e2ee3139dc91ce37a88b3ea9a0e9f50 -> dbb8fad9294a85613d89d3d60850bd2593851e89

Workflow SHA-256: ae6f5d3425421ca3d902bf568e3da2f2c48d2eaba86427289e89912dc70ab27c

A valid accounting record is not a release-readiness pass.

| Proved | Failed | Skipped | Advisory | Not run |
|---:|---:|---:|---:|---:|
| 603 | 21 | 53 | 84 | 564 |

## 20261209024323-3049d1 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 40 ms | — |

## 20261209024330-619bda — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | failed | 1 | 601 ms | candidate workflow step returned a nonzero exit |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | failed | 1 | 6 ms | candidate workflow step returned a nonzero exit |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 16 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 172 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | failed | 1 | 392 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 7447 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 475 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | failed | 1 | 83 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 90321 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2251 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 93 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 9 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 251 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 30 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 104 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | failed | 1 | 383 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 66 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 844 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 47 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 117 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 3287 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 288 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 10395 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 10028 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 5022 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 50 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 974 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 111765 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | failed | 1 | 302 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 21157 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 143 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 17148 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 488 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1048 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 94 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 3017 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 206 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1148 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 297440 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | failed | 1 | 232 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 20 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 122 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | failed | 1 | 182 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | failed | 1 | 130 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | failed | 1 | 154 ms | candidate workflow step returned a nonzero exit |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 315 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 234 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 461 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 62 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 105 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 306 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 153 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 337 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 360 ms | — |

## 20261209031414-86bd84 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 38 ms | — |

## 20261209031559-062fe2 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 24471 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1081 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 13 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 139 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 316 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3160 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 305 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 292 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 27780 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 1753 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 110 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 98 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 54 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 257 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 31 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 116 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 483 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 70 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 721 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 100 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 283 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 281 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 6768 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 4902 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2335 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 60 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1037 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 82874 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 295 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9081 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 143 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7561 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 484 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 711 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 119 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1512 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 196 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1118 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 184928 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 361 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 9 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 80 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 118 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 123 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 138 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 134 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 202 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 22 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 56 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 119 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 103 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 150 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 192 ms | — |

## 20261209032852-497fe2 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 33 ms | — |

## 20261209032900-ae9e12 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 25054 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1152 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 136 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 326 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3233 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 311 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 295 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 26985 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 1784 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 114 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 12 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 179 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 32 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 115 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 523 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 77 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 745 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 89 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 305 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 308 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 7092 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5065 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2275 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 50 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1030 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 85264 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 288 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9504 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 146 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7823 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 490 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 720 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 85 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1573 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 199 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1157 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 201011 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 354 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 8 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 80 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 130 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 129 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 143 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 140 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 210 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 65 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 143 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 97 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 145 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 202 ms | — |

## 20261209034906-c5904e — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 25520 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1064 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 14 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 321 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3234 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 324 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 306 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 29077 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 1748 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 109 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 100 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 12 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 242 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 30 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 110 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 505 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 70 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 753 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 87 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 294 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 331 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 7568 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5199 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2317 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 42 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1022 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 82001 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 285 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9091 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 183 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7458 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 496 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 717 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 86 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1535 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 199 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1133 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 196184 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 375 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 9 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 81 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 106 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 121 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 122 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 140 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 134 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 214 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 60 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 129 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 152 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 173 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 255 ms | — |

## 20261209035545-033b61 — release

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#3:Install Hex | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#7:Install accrue deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#8:Accrue format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#9:Accrue compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#11:Accrue test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#12:Accrue credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#14:Create accrue PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#16:Accrue dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#17:Accrue docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#18:Verify ExDoc @doc since: badges | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#19:Accrue retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#23:Install accrue_admin deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#24:Accrue admin format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#25:Accrue admin compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#27:Accrue admin test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#28:Accrue admin credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#30:Create accrue_admin PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#32:Accrue admin dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#33:Accrue admin docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#34:Accrue admin retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#38:Install accrue_portal deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#39:Accrue portal format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#40:Accrue portal compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#42:Accrue portal test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#43:Accrue portal retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| phase18-default::phase18-tax-gate#3:Install Hex | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#5:Install accrue deps | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#6:Run Phase 18 Stripe Tax gate | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |

## 20261209035621-36f9ea — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 30 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 9 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 7 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 60 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 129 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 152 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 173 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 255 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 247 ms | — |
| admin-phase200-guardrails#14:Phase 254 selection | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#15:Run Phase 200 deterministic guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#2:Set host CI evidence path | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#7:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#8:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#9:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#10:Run host integration gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#11:Summarize host and CI setup evidence | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#13:Run host Hex smoke | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |

## 20261209035757-572a17 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 133270 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 81941 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1748 ms | — |

## 20261209040330-5ea6e4 — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |

## 20261209040344-ade08b — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 39 ms | — |

## 20261209045734-7659fa — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 37 ms | — |

## 20261209045744-8b755a — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 26863 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | failed | 1 | 5 ms | candidate workflow step returned a nonzero exit |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 12 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 329 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 5718 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 412 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | failed | 1 | 61 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 70336 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2572 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 112 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 94 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 58 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 270 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 28 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 519 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 73 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 877 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 125 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 3284 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 330 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 11293 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 11742 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 6095 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1151 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 115591 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 331 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 26492 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 151 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 19310 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 542 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1094 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 96 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 3390 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 200 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1215 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | — | 300002 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 424 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 90 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 135 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 160 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 149 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 321 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 27 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 82 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 172 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 106 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 189 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 242 ms | — |

## 20261209051059-4928a6 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 26863 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1813 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 12 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 329 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 5718 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 412 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 374 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 70336 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2572 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 112 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 94 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 58 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 270 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 28 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 519 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 73 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 877 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 125 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 3284 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 330 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 11293 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 11742 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 6095 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1151 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 115591 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 331 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 26492 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 151 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 19310 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 542 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1094 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 96 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 3390 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 200 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1215 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | — | 300003 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 424 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 90 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 135 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 160 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 149 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 321 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 27 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 82 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 172 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 106 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 189 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 242 ms | — |

## 20261209052411-517a67 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 26863 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1813 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 12 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 329 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 5718 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 412 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 374 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 70336 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2572 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 112 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 94 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 58 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 270 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 28 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 519 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 73 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 877 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 125 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 3284 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 330 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 11293 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 11742 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 6095 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1151 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 115591 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 331 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 26492 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 151 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 19310 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 542 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1094 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 96 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 3390 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 200 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1215 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 333558 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 424 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 90 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 135 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 160 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 149 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 321 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 27 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 82 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 172 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 106 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 189 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 242 ms | — |

## 20261209053830-0e9516 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 43 ms | — |

## 20261209053836-d2bec6 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 26244 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1458 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 135 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 334 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 6375 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 457 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 341 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 67235 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2329 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 115 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 259 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 33 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 122 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 569 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 75 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 902 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 52 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 310 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 310 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 10665 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 10470 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 5421 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 43 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 993 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 112900 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 307 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 22737 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 17740 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 511 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1051 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 93 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 3113 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 220 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1211 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 138758 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 374 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 16 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 81 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 105 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 126 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 122 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 129 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 214 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 22 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 60 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 126 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 94 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 136 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 188 ms | — |

## 20261209054615-dcd30d — release

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#3:Install Hex | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#7:Install accrue deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#8:Accrue format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#9:Accrue compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#11:Accrue test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#12:Accrue credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#14:Create accrue PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#16:Accrue dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#17:Accrue docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#18:Verify ExDoc @doc since: badges | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#19:Accrue retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#23:Install accrue_admin deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#24:Accrue admin format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#25:Accrue admin compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#27:Accrue admin test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#28:Accrue admin credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#30:Create accrue_admin PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#32:Accrue admin dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#33:Accrue admin docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#34:Accrue admin retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#38:Install accrue_portal deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#39:Accrue portal format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#40:Accrue portal compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#42:Accrue portal test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#43:Accrue portal retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| phase18-default::phase18-tax-gate#3:Install Hex | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#5:Install accrue deps | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#6:Run Phase 18 Stripe Tax gate | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |

## 20261209054624-fafea8 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 27 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 14 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 6 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 60 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 126 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 94 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 136 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 188 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 273 ms | — |
| admin-phase200-guardrails#14:Phase 254 selection | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#15:Run Phase 200 deterministic guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#2:Set host CI evidence path | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#7:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#8:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#9:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#10:Run host integration gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#11:Summarize host and CI setup evidence | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#13:Run host Hex smoke | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |

## 20261209054642-2b7093 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 143345 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 98032 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 2042 ms | — |

## 20261209055129-67365f — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |

## 20261209061805-a4ca6e — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 44 ms | — |

## 20261209061810-c2170c — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23993 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1347 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 14 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 122 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 319 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 5805 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 411 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 306 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 61332 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2384 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 94 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 16 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 53 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 250 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 29 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 496 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 65 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 825 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 52 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 83 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 266 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 311 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 9679 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 9932 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 5067 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 44 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 975 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 99788 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 283 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 19370 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 135 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 16855 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 476 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 959 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 92 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2847 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 196 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1112 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 311743 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 377 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 77 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 98 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 119 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 122 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 133 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 127 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 192 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 21 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 53 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 113 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 93 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 133 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 192 ms | — |

## 20261209063916-2b8789 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23752 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1347 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 13 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 319 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 5752 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 426 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 295 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 62963 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 2200 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 107 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 91 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 47 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 245 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 30 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 101 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 506 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 12 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 67 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 826 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 47 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 81 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 272 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 307 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 9736 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 9792 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 5002 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 977 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 99327 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 287 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 19405 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 139 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 15508 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 476 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 956 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 89 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2754 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 193 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1099 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 261691 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 400 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 18 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 84 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 108 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 132 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 129 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 144 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 136 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 216 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 22 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 135 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 104 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 155 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 214 ms | — |

## 20261209064841-56010a — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 43 ms | — |

## 20261209064857-7dc516 — release

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| floor-elixir-1.19.0-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-off::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#3:Install Hex | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#6:Prune first-party apps from the restored accrue _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#7:Install accrue deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#8:Accrue format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#9:Accrue compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#11:Accrue test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#12:Accrue credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#14:Create accrue PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#16:Accrue dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#17:Accrue docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#18:Verify ExDoc @doc since: badges | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#19:Accrue retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#22:Prune first-party apps from the restored accrue_admin _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#23:Install accrue_admin deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#24:Accrue admin format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#25:Accrue admin compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#27:Accrue admin test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#28:Accrue admin credo | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#30:Create accrue_admin PLTs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#32:Accrue admin dialyzer | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#33:Accrue admin docs | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#34:Accrue admin retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#37:Prune first-party apps from the restored accrue_portal _build | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#38:Install accrue_portal deps | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#39:Accrue portal format | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#40:Accrue portal compile | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#42:Accrue portal test | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-on-otel-off::release-gate#43:Accrue portal retired package audit | advisory | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#3:Install Hex | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#6:Prune first-party apps from the restored accrue _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#7:Install accrue deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#8:Accrue format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#9:Accrue compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#11:Accrue test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#12:Accrue credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#14:Create accrue PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#16:Accrue dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#17:Accrue docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#18:Verify ExDoc @doc since: badges | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#19:Accrue retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#22:Prune first-party apps from the restored accrue_admin _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#23:Install accrue_admin deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#24:Accrue admin format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#25:Accrue admin compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#27:Accrue admin test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#28:Accrue admin credo | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#30:Create accrue_admin PLTs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#32:Accrue admin dialyzer | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#33:Accrue admin docs | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#34:Accrue admin retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#37:Prune first-party apps from the restored accrue_portal _build | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#38:Install accrue_portal deps | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#39:Accrue portal format | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#40:Accrue portal compile | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#42:Accrue portal test | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| primary-elixir-1.19.5-otp-28.0-sigra-off-otel-on::release-gate#43:Accrue portal retired package audit | non_run | — | unknown ms | workflow matrix requires OTP 28.0; the local OTP 28.5 patch is not a valid substitute |
| phase18-default::phase18-tax-gate#3:Install Hex | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#5:Install accrue deps | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |
| phase18-default::phase18-tax-gate#6:Run Phase 18 Stripe Tax gate | non_run | — | unknown ms | required OTP 28.0 runtime is unavailable; OTP 28.5 is not substituted |

## 20261209064911-e15a52 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 32 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 16 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 7 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 135 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 104 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 155 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 214 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 303 ms | — |
| admin-phase200-guardrails#14:Phase 254 selection | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#15:Run Phase 200 deterministic guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#2:Set host CI evidence path | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#7:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#8:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#9:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#10:Run host integration gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#11:Summarize host and CI setup evidence | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| host-integration#13:Run host Hex smoke | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-1::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-2::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#7:Prune first-party apps from the restored host _build | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#8:Install host deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#10:Compile host | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#12:Build host assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#13:Prepare E2E database fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#14:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#15:Run Playwright shard | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#17:Run Phase 238 Admin browser contract with host-forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#18:Compile host for real async search lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#19:Run real database-backed global search | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#20:Restore SQL Sandbox host compile for later browser lanes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#23:Run configured Braintree return ExUnit suite | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#24:Refresh Braintree checkout browser fixture | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#25:Run configured Braintree checkout browser lane | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#26:Run Phase 236 Portal self-service browser contract | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#27:Run Phase 236 Portal Hosted Fields with forced light theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| playwright-shard-3::playwright-e2e#28:Run Phase 236 Portal Hosted Fields with forced dark theme | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |

## 20261209064938-812bfc — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 129935 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 89975 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1935 ms | — |

## 20261209065805-20bb6c — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |
