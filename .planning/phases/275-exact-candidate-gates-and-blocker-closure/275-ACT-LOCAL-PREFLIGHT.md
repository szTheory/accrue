---
phase: 275-exact-candidate-gates-and-blocker-closure
candidate_source_sha: 50b4cb311692796afd7cf7cd95e4c58071b7aed2
act_version: 0.2.99
status: no_workflow_steps_executed
---

# Local Act preflight disposition

The installed `act` workflow validator passed for `.github/workflows/ci.yml`. `act --list` also resolved the workflow jobs. This did not establish runnable test coverage.

An `act --dryrun` of the required `release-gate` matrix panicked in its service-health check after printing the three required matrix cells. Despite dry-run mode, it left three empty `act-CI-Release-gate-…-network` networks. Those exact networks were absent from the pre-run inventory, had no attached containers, and were removed.

I then tried the bounded `phase18-tax-gate` job from a clean clone of candidate `50b4cb311692796afd7cf7cd95e4c58071b7aed2`, with no secrets and one job at a time. Act stopped after `DockerAuthConfig authentication for docker pull`; no setup-beam or workflow test step began. I interrupted the attempt after about 42 seconds. This is **not a test result** and does not change Phase 275's gate accounting.

The interrupted run created one job container, one Postgres service container, one task network, two named Act volumes, and one anonymous Postgres volume. All were removed. The `act-toolcache` volume was pre-existing and preserved. Act had resolved the runner and Postgres tags to new image IDs while starting; I restored both tags to their pre-run image IDs and removed the newly pulled images. The aggregate Docker disk summary returned to its pre-run values: 246 images, 57 containers, 138 volumes, and 296 build-cache records, with the same reported sizes. No Phase 275 Act container, network, volume, or newly pulled image remains.

Disposition: do not count Act output as a pass. The local Act installation is not currently a reliable, low-cost reproduction path for these service-backed jobs. The full Phase 275 runner remains the authoritative local record; GitHub-only candidate evidence still requires the owner decision recorded in the milestone audit.
