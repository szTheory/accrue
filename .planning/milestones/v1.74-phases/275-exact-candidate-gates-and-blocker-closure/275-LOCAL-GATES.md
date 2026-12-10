# Phase 275 local gates

> **Active PR #59 candidate:** `dbb8fad9294a85613d89d3d60850bd2593851e89`. The historical ledger below belongs to the separate `50b4cb31` candidate and is not release evidence for PR #59. See [the PR #59 exact-source report](275-PR59-CANDIDATE-LOCAL-EVIDENCE.md) and its machine-readable files under [`pr59-dbb8fad9/`](pr59-dbb8fad9/).

Initial candidate source: 7703ad59eb3b1343b15dbe27227a255bce7a7c29

Frozen repair successor: 50b4cb311692796afd7cf7cd95e4c58071b7aed2

Candidate lineage: 7703ad59eb3b1343b15dbe27227a255bce7a7c29 -> 7ec86094a530a48e50c789859051ce79c40538a1 -> 4f33ab72d412f19fd7fd62fd0efc2ad9bc18a6c4 -> 9d95c35759156e6484d3d6601f60aadf37509e1e -> 93659a44846266bbac3c6285b58cfb022d8645c1 -> ef74ef1f0fb561ee7db32d61666cf225bd4bd4ac -> d5ea3c82cffa98386025127dc2c32484b1346b75 -> ef93786eff5b5a5a5742a34f543c0b483449ab01 -> bbe07c0a2b4aefb2059ee2654906133c04ff9681 -> d9e70f3f8026ebe0bf8aa56bd6ef938c41c37cbd -> da05e232ac0125dfaa52fe71ae77f4ff86d45841 -> fc745fef730cb5b4fc41f5e249bdb8743953be9c -> f525c3771b5eef45698b034e0b8c61317ba8d711 -> 50b4cb311692796afd7cf7cd95e4c58071b7aed2

Workflow SHA-256: ae6f5d3425421ca3d902bf568e3da2f2c48d2eaba86427289e89912dc70ab27c

A valid accounting record is not a release-readiness pass.

| Proved | Failed | Skipped | Advisory | Not run |
|---:|---:|---:|---:|---:|
| 729 | 48 | 66 | 168 | 1104 |

## 20261205231739-8fcb7b — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 53 ms | — |

## 20261205232135-38eb47 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 49691 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1806 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 24 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 236 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 481 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 4833 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 422 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 399 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 63865 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 17856 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 224 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 154 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 24 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 22 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 106 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 365 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 63 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 217 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 1245 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 26 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 4559 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 201 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 612 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 634 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 13929 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 12138 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 4539 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 64 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1593 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 125874 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | failed | 1 | 415 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 14453 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 179 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 11490 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 699 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 934 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 107 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2114 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 233 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1545 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 640 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 619 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 20 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 155 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 205 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 214 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 197 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 217 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 201 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 307 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 31 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 88 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 211 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 149 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 230 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 377 ms | — |

## 20261206000142-225807 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 62 ms | — |

## 20261206000205-82071b — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 45225 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 2593 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 30 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 304 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | failed | 1 | 667 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 5340 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 382 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 337 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 45800 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 9651 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 172 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 108 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 20 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 20 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 71 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 313 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 40 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 152 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 818 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 25 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 3011 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 60 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 111 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 385 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 364 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 9616 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 6991 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 3725 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 53 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1188 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 115345 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 354 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 13170 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 190 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 10844 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 651 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 955 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 111 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2202 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 249 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1637 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 782 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 631 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 124 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 154 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 175 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 167 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 208 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 205 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 324 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 34 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 99 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 218 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 149 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 232 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 287 ms | — |

## 20261206001603-f65ffd — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 52 ms | — |

## 20261206001623-a6907d — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 30539 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1583 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 21 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 204 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 450 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 4375 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 443 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 408 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 47264 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 9188 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 139 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 19 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 16 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 73 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 290 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 38 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 132 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 667 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 16 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 86 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 3067 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 57 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 105 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 413 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 335 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 8071 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 6169 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2915 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1093 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 120184 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 335 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 12783 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 208 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 13355 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 724 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 1196 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 139 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2666 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 294 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1633 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 795 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 607 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 137 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 157 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 182 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 194 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 198 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 188 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 339 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 31 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 103 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 228 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 138 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 236 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 307 ms | — |

## 20261206004409-9c367d — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 62 ms | — |

## 20261206004424-235ef3 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 40849 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1546 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 18 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 167 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 392 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 3960 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 487 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 471 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 49037 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 8642 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 122 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 98 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 55 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 239 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 32 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 124 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 704 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 20 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 104 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 4006 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 67 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 134 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 378 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 364 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 8300 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 6243 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2666 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1105 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 115065 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 606 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 19115 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 185 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 11016 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 594 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 965 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 106 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2302 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 300 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1622 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 278228 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 421 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 12 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 92 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 117 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 130 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 134 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 147 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 143 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 289 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 29 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 81 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 156 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 119 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 187 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 238 ms | — |

## 20261206005435-296bf0 — release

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

## 20261206005500-241806 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 46 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 19 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 14 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 81 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 156 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 119 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 187 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 238 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 524 ms | — |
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

## 20261206010858-48e4cc — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | failed | 1 | 577 ms | candidate Docker smoke step returned a nonzero exit |
| host-docker-smoke#4:Wait for Docker host app | non_run | — | unknown ms | build/boot step failed; health probe not run against an unstarted service |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 212 ms | — |

## 20261207154550-1f7acc — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 41 ms | — |

## 20261207154559-83b3c9 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23123 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1018 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 324 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | failed | 1 | 2872 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 338 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 294 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 35890 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 8224 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 107 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 97 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 59 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 252 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 29 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 537 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 67 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2696 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 86 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 281 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 306 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 6850 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5197 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2945 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 43 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 982 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 87904 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 279 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9390 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7688 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 468 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 731 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 82 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1558 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 192 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1100 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 198963 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 346 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 101 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 125 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 121 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 138 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 138 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 213 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 24 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 128 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 98 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 148 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 195 ms | — |

## 20261207155424-681744 — release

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

## 20261207155449-36330a — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 33 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 11 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 8 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 128 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 98 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 148 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 195 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 335 ms | — |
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

## 20261207155520-a52fe4 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | failed | 1 | 192 ms | candidate Docker smoke step returned a nonzero exit |
| host-docker-smoke#4:Wait for Docker host app | non_run | — | unknown ms | build/boot step failed; health probe not run against an unstarted service |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 44 ms | — |

## 20261207163001-a59e1b — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 56 ms | — |

## 20261207163012-9c3df6 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 27923 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1333 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 25 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 170 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 382 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 4515 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 385 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 348 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 49022 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 8974 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 98 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 19 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 17 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 67 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 253 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 38 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 141 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 730 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 18 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2936 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 62 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 113 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 377 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 341 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 9050 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 7042 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 3397 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 60 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1162 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 96281 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | failed | 1 | 329 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 12947 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 165 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 10525 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 557 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 897 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 101 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2052 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 226 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1286 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 233183 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 403 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 107 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 121 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 138 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 160 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 149 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 281 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 27 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 74 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 166 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 120 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 192 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 253 ms | — |

## 20261207164301-d30622 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 55 ms | — |

## 20261207164310-a9bc5b — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 27316 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1368 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 19 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 176 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 372 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 4366 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 390 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 357 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | failed | 1 | 48108 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 8767 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 142 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 99 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 19 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 17 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 63 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 295 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 39 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 147 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 644 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 18 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 88 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2943 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 61 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 108 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 381 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 339 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 8940 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 6144 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2569 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 52 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1002 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 90299 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 289 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9959 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 143 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7966 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 507 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 782 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 87 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 2001 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 203 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1157 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 214806 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 357 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 88 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 110 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 130 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 127 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 151 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 147 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 253 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 26 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 70 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 150 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 122 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 171 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 229 ms | — |

## 20261207170952-9b830f — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 42 ms | — |

## 20261207171004-a149bf — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23780 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1055 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 131 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 327 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3320 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 328 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 299 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 36028 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 7774 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 106 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 95 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 59 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 254 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 30 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 112 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 511 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 72 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2697 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 85 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 284 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 307 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 6925 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5116 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2411 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 60 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 979 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 89022 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 278 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9379 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 145 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7617 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 487 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 732 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 83 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1550 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 191 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1105 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 205639 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 363 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 85 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 104 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 127 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 125 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 144 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 208 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 122 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 96 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 143 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 207 ms | — |

## 20261207171842-6eed1f — release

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

## 20261207171853-0048d2 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 28 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 9 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 7 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 62 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 122 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 96 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 143 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 207 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 301 ms | — |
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

## 20261207171907-445d63 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 146208 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 89924 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1834 ms | — |

## 20261207172402-90b42a — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |

## 20261207175706-3b3925 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 42 ms | — |

## 20261207175712-0e8360 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 25165 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1067 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 127 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 331 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3552 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 347 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 312 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 37556 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 8042 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 109 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 97 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 50 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 213 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 31 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 107 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 534 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 70 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2775 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 86 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 304 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 311 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 7069 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5336 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2513 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 50 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 999 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 87455 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 286 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9796 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 141 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 8025 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 494 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 739 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 85 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1620 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 197 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1134 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 206520 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 367 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 92 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 110 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 128 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 122 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 143 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 132 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 215 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 58 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 117 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 96 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 143 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 204 ms | — |

## 20261207180619-acf383 — release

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

## 20261207180628-1e06f9 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 34 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 16 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 10 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 58 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 117 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 96 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 143 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 204 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 338 ms | — |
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

## 20261207180638-961313 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 130520 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 92487 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1848 ms | — |

## 20261207181114-6311e1 — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |

## 20261207193330-ee3556 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 41 ms | — |

## 20261207193339-10e8f3 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23183 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1052 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 122 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 322 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3495 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 327 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 299 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 35533 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 7864 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 91 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 51 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 249 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 29 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 102 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 572 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 67 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2715 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 49 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 83 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 277 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 303 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 6682 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5074 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2413 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 57 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 947 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 87359 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 278 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9532 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 136 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 7796 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 458 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 722 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | failed | 1 | 81 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1538 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 192 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1083 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 201803 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 371 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 10 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 81 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 101 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 126 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 145 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 130 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 202 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 58 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 117 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 99 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 135 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 191 ms | — |

## 20261207194415-3c425d — release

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

## 20261207194426-a406ca — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 28 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 10 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 8 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 58 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 117 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 99 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 135 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 191 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 326 ms | — |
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

## 20261207194452-4770b2 — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 126370 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 87580 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1914 ms | — |

## 20261207194925-01bb6c — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |

## 20261207203906-388636 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 27686 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1265 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 17 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 156 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 387 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3886 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 353 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 329 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 43721 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 9578 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 121 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 98 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 13 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 53 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 225 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 33 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 115 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 642 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 15 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 74 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 3060 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 54 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 100 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 354 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | failed | 1 | 321 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 9987 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 6799 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2888 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 48 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 1038 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 90610 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 298 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 10545 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 158 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 8119 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 484 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 739 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 88 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1685 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 196 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1127 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | failed | 1 | 197597 ms | candidate workflow step returned a nonzero exit |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 365 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 85 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 105 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 124 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 140 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 131 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 219 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 23 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 60 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 139 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 104 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 162 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 206 ms | — |

## 20261207220419-b45989 — tracer

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#4:Verify Release Please manifest ↔ mix.exs @version | proved | 0 | 47 ms | — |

## 20261207220431-cfeb74 — static

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| release-manifest-ssot#3:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| release-manifest-ssot#5:Verify linked release contract | proved | 0 | 23893 ms | — |
| release-manifest-ssot#6:Release branch is never force-reset by automation (Phase 251) | proved | 0 | 1031 ms | — |
| release-manifest-ssot#7:Verify grouped release-PR title round-trips | proved | 0 | 15 ms | — |
| release-manifest-ssot#8:Release PR readiness dry run (REL-05) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#2:VERIFY-01 README and Cadence identity contract | proved | 0 | 124 ms | — |
| docs-contracts-shift-left#4:Completion-mark evidence (SL-E) | proved | 0 | 337 ms | — |
| docs-contracts-shift-left#5:PR claims contract (SL-A) | proved | 0 | 3398 ms | — |
| docs-contracts-shift-left#6:Pipefail/SIGPIPE grep idiom ban (SL-D) | proved | 0 | 324 ms | — |
| docs-contracts-shift-left#7:CI efficiency shape contract | proved | 0 | 301 ms | — |
| docs-contracts-shift-left#8:Artifact fixed-point and derivation-cycle guard (SL-G) | proved | 0 | 36538 ms | — |
| docs-contracts-shift-left#9:Committed PR body matches the live PR body (SL-F) | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#10:Sensitive token census (SL-C) | proved | 0 | 7938 ms | — |
| docs-contracts-shift-left#12:Install Accrue dependencies for reference-scenario verification | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#13:verify_package_docs.sh | non_run | — | unknown ms | step requires actual GitHub event/check/secret data unavailable in a local candidate clone |
| docs-contracts-shift-left#14:Processor support matrix contract | proved | 0 | 113 ms | — |
| docs-contracts-shift-left#15:Core stays LiveView-runtime-free (ENT-07 D-05) | proved | 0 | 94 ms | — |
| docs-contracts-shift-left#16:Entitlement gate path stays advisory-cache-free (ENT-10 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#17:Dunning core stays Chimeway-free (DUN-03 D-04) | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#18:v1.17 friction + north-star SSOT contract | proved | 0 | 54 ms | — |
| docs-contracts-shift-left#19:Docker DX contract | proved | 0 | 256 ms | — |
| docs-contracts-shift-left#20:Production readiness discoverability contract | proved | 0 | 30 ms | — |
| docs-contracts-shift-left#21:Adoption proof matrix contract | proved | 0 | 104 ms | — |
| docs-contracts-shift-left#22:Reference scenario public-contract gate | proved | 0 | 519 ms | — |
| docs-contracts-shift-left#23:Core admin invoice VERIFY flow id drift guard | proved | 0 | 14 ms | — |
| docs-contracts-shift-left#24:Stable-core posture contract | proved | 0 | 69 ms | — |
| docs-contracts-shift-left#25:No absolute home paths (PII guard) | proved | 0 | 2721 ms | — |
| docs-contracts-shift-left#26:Roadmap hygiene contract | proved | 0 | 47 ms | — |
| docs-contracts-shift-left#27:Release notes freshness contract | proved | 0 | 85 ms | — |
| docs-contracts-shift-left#28:Release CHANGELOG sections are curated (Phase 251 SC1) | proved | 0 | 309 ms | — |
| docs-contracts-shift-left#29:Executable UAT contract self-test | proved | 0 | 344 ms | — |
| docs-contracts-shift-left#30:Repository preservation transaction matrix (REPO-02) | proved | 0 | 7028 ms | — |
| docs-contracts-shift-left#31:Repository inventory collect/render/verify units (REPO-01, REPO-02) | proved | 0 | 5332 ms | — |
| docs-contracts-shift-left#32:Repository inventory strict fixture contract (REPO-01) | proved | 0 | 2472 ms | — |
| docs-contracts-shift-left#33:Final handoff invariants (REPO-02) | proved | 0 | 53 ms | — |
| docs-contracts-shift-left#34:Exact-SHA CI monitor and wrapper contract (REPO-03) | proved | 0 | 998 ms | — |
| docs-contracts-shift-left#35:Repository truth gap-closure regression suite (CR-01..CR-10, WR-01, WR-02) | proved | 0 | 84776 ms | — |
| docs-contracts-shift-left#36:Phase-evidence archive-path sweep (D-22 standing invariant) | proved | 0 | 280 ms | — |
| docs-contracts-shift-left#37:Integration disposition triad units and fixture contract (D-04, D-15, D-20, D-21, D-37) | proved | 0 | 9668 ms | — |
| docs-contracts-shift-left#38:Shared module-boundary guard contract (D-29) | proved | 0 | 144 ms | — |
| docs-contracts-shift-left#39:Recut candidate shape and ancestry contract (D-01, D-04, D-07) | proved | 0 | 8042 ms | — |
| docs-contracts-shift-left#40:GATE-01 cohort triad units and fixture contract (D-09, D-10, D-18) | proved | 0 | 485 ms | — |
| docs-contracts-shift-left#41:Window dispositions triad units and fixture contract (D-22, D-26, D-30, D-31) | proved | 0 | 713 ms | — |
| docs-contracts-shift-left#42:Committed window dispositions at the pinned candidate SHA (D-16) | proved | 0 | 84 ms | — |
| docs-contracts-shift-left#43:Hygiene dispositions triad units and fixture contract (HYG-01) | proved | 0 | 1586 ms | — |
| docs-contracts-shift-left#44:Integration PR body contract (REL-04) | proved | 0 | 192 ms | — |
| docs-contracts-shift-left#45:CI baseline triad units and fixture contract (D-34) | proved | 0 | 1105 ms | — |
| docs-contracts-shift-left#46:Install host Playwright config dependencies (D-32 cohort) | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#47:CI script contract (D-32) | proved | 0 | 204633 ms | — |
| docs-contracts-shift-left#48:Install tokens harness | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| docs-contracts-shift-left#49:Regenerate tokens + specimens | proved | 0 | 374 ms | — |
| docs-contracts-shift-left#50:Tokens/specimens are reproducible (determinism gate, D-17) | proved | 0 | 11 ms | — |
| docs-contracts-shift-left#51:Verify tokens completeness (SC#1) | proved | 0 | 86 ms | — |
| docs-contracts-shift-left#52:Verify specimen content coverage (SC#3) | proved | 0 | 103 ms | — |
| docs-contracts-shift-left#53:Brand↔admin token parity (SC#2) | proved | 0 | 123 ms | — |
| docs-contracts-shift-left#54:Parity drift detection proof (SC#2 both directions) | proved | 0 | 120 ms | — |
| admin-ui-ratchet-selftests#3:Install admin Node dependencies | skipped | — | unknown ms | dependency/setup fetch not repeated; candidate lock is verified against the installed local tree |
| admin-ui-ratchet-selftests#4:Run ratchet ledger self-tests | proved | 0 | 135 ms | — |
| admin-ui-ratchet-selftests#5:Verify UI ratchet sign-off self-test | proved | 0 | 131 ms | — |
| admin-ui-ratchet-selftests#6:Phase 208 CI contract | proved | 0 | 212 ms | — |
| admin-ui-ratchet-selftests#7:Parked-lane expiry trigger (D-26) | proved | 0 | 22 ms | — |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 55 ms | — |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 119 ms | — |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 95 ms | — |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 142 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 206 ms | — |

## 20261207221236-c69db1 — release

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

## 20261207221249-d6a361 — browser-host

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| admin-drift-docs#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#4:Install deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#5:Rebuild package assets | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-drift-docs#6:Ensure the Storybook bundle embeds the rebuilt admin bundle | proved | 0 | 28 ms | — |
| admin-drift-docs#7:Ensure committed bundle is fresh | proved | 0 | 15 ms | — |
| admin-drift-docs#8:Verify guide mentions mount path and asset task | proved | 0 | 8 ms | — |
| admin-group-contracts#2:Detect Phase 190 browser-relevant changes | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#3:Phase 190 automation contract | proved | 0 | 55 ms | — |
| admin-group-contracts#5:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#8:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#9:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#10:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#11:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-group-contracts#12:Run Phase 190 group-contract browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#2:Phase 192 CI contract | proved | 0 | 119 ms | — |
| admin-hardening-guardrails#4:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#7:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#11:Phase 192 local guardrail contract | proved | 0 | 95 ms | — |
| admin-hardening-guardrails#12:Phase 214.2 advisory entitlement integration and browser gate | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-hardening-guardrails#13:Run Phase 192 admin hardening guardrails | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#3:Install Hex | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#6:Install admin deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#7:Install accrue, accrue_portal and accrue_host deps (Phase 252 production-boundary and held-out lanes) | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#8:Compile admin package | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#9:Install browser deps | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#10:Install Chromium | non_run | — | unknown ms | workflow lane requires Elixir/OTP 28.0, database, or a browser app; local OTP 28.5 is not substituted |
| admin-phase200-guardrails#11:Phase 200 CI contract | proved | 0 | 142 ms | — |
| admin-phase200-guardrails#12:Phase 200 local guardrail contract | proved | 0 | 206 ms | — |
| admin-phase200-guardrails#13:Phase 254 machine fingerprint | proved | 0 | 304 ms | — |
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

## 20261207221303-3409ec — docker

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| host-docker-smoke#2:Ensure Docker proxy network exists | skipped | — | unknown ms | shared proxy network already exists and is preserved |
| host-docker-smoke#3:Build and boot Docker host app | proved | 0 | 127241 ms | — |
| host-docker-smoke#4:Wait for Docker host app | proved | 0 | 81990 ms | — |
| host-docker-smoke#5:Stop Docker host app | proved | 0 | 1847 ms | — |

## 20261207221726-7868eb — annotation

| Step | State | Exit | Duration | Reason |
|---|---|---:|---:|---|
| annotation-sweep#2:Sweep release-facing annotations | non_run | — | unknown ms | candidate GitHub annotations/check runs are unavailable for this unpushed SHA; no local equivalent exists |
