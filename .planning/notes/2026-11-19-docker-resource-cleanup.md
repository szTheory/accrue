# Docker resource lifecycle for OpenGSD work

**Captured:** 2026-11-19  
**Scope:** Every Docker-backed OpenGSD plan, phase, milestone, local verification run, or review.

## Required lifecycle

1. Before starting, record a scoped inventory of containers and their Compose labels, images and tags, volumes, and `docker system df`. If BuildKit/buildx is involved, record the builder and inspect its cache separately.
2. Give temporary Compose projects and task-built images names or tags that include the project and phase/task. Keep build cache isolated when the tooling supports it.
3. After the task's final consumer/check, stop and remove its containers, task-built images, disposable named volumes, and isolated cache. Remove persistent volumes only when the stack is explicitly disposable and its data is not needed; a scoped `docker compose down --volumes --rmi local` is suitable for that isolated stack.
4. Re-inventory and verify that task-owned resources are gone. Record before/after disk summaries and list any task resources intentionally retained with the reason.

Keep active services, shared project infrastructure, default demo data, resources owned by other workspaces, and unattributed resources. Never use `docker system prune`, `docker volume prune`, or a global builder prune as routine cleanup. If a resource cannot be attributed confidently, retain it and report what evidence would establish ownership.

## 2026-11-19 workspace audit

The initial Docker disk summary showed 97.97 GB of images, 39.44 GB of local volumes, 27.15 GB of build cache, and 7.613 GB of containers; Docker reported 45.34 GB of images, 16.86 GB of volumes, 22.33 GB of build cache, and 6.322 GB of containers as reclaimable across the whole machine. That total spans multiple workspaces and is not a cleanup target by itself.

Two isolated Accrue demo stacks were attributable and already stopped for four weeks: `accrue-host-phase243-preview` and `accrue-host-phase245-ordinary`. Each had a task-specific web image (~1.9 GB), stopped web and Postgres containers, and ten Compose-labeled volumes including `pgdata`. They were removed with their exact Compose project names after confirming no containers in either project were running. The follow-up inventory found no containers, images, or labeled volumes for either project.

The default `accrue-host` data/volumes, active shared Traefik proxy, other projects' resources, and shared BuildKit cache were retained. No global prune was run. Whole-host disk totals immediately before and after were:

| Docker resource | Before | After |
| --- | ---: | ---: |
| Images | 97.97 GB (272 images) | 94.89 GB (256 images) |
| Containers | 7.613 GB (93 total, 16 active) | 7.612 GB (79 total, 16 active) |
| Local volumes | 39.44 GB (367 total, 227 active) | 38.17 GB (340 total, 204 active) |
| Build cache | 27.15 GB (577 records) | 27.15 GB (577 records) |

These totals cover every workspace on the Docker host. The Compose output attributes removal of the two phase stacks' four containers, two task images, and twenty named volumes; no ownership is inferred for the remaining global reclaimable resources.
