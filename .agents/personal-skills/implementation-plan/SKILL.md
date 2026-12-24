---
name: implementation-plan
description: Write source-grounded implementation plans organized by file, explaining what changes, why, and how the changes interact. Use when the user requests a concrete technical or code change plan before implementation, or asks to revise an existing plan.
---

# Implementation plans

Write in the user's language. Produce a reviewable plan, not an implementation. For non-code technical tasks, use an appropriate structure instead of inventing source files.

## 1. Establish scope

- Use explicit task descriptions, paths, and constraints first. With no arguments, use the current task. If several distinct tasks were discussed, identify those not yet implemented; clarify which pending tasks belong in the plan when scope is unclear. Treat completed changes as the current baseline, not additional planned work.
- Establish the intended behavior, constraints, and acceptance criteria from the request and current context. Ask only about unresolved ambiguities that materially affect scope, behavior, or design. Resolve routine technical choices independently.
- Retrieve GitLab task details only on explicit request or when the user supplies a task link. A task number alone does not authorize retrieval.
- Respect the current repository, checkout, project instructions, and existing working-tree changes. Do not assume the committed version is the current implementation.

## 2. Investigate the relevant architecture

Reuse current, reliable findings from the conversation. Re-read only missing, changed, or potentially stale evidence; do not repeat searches already resolved. Read applicable project instructions and relevant source before proposing changes.

Aim for medium-depth, task-proportional architectural understanding: identify participating components, responsibility and state ownership, dependencies, inputs, transformations, consumers, and relevant lifecycle, persistence, or asynchronous boundaries. Trace the actual affected paths and read implementations on both sides of changed contracts. Find reusable mechanisms and the best integration point for new code, or localize a defect to its cause rather than merely its symptom.

Stop when the evidence is sufficient to justify the integration point or defect localization, identify affected files and contracts, and explain consequential dependencies and behavior. Expand only to resolve a material gap; do not audit the entire repository or impose an arbitrary file count. For a small local change, a short trace may suffice.

Distinguish verified facts from hypotheses and proposals. Verify existing symbols and locations, never invent line numbers, and label new paths as proposed. Use clickable absolute file links where supported. If source or material evidence is unavailable, state the limitation and what would resolve it; do not present guesses as verified findings.

## 3. Choose the design

Choose the smallest sufficient solution. Prefer existing owners and mechanisms; avoid unnecessary state, functions, types, layers, dependencies, and unrelated refactoring. Do not sacrifice correctness, clarity, or existing boundaries for fewer lines or duplicate logic to avoid a small shared change. Justify new architectural entities.

Avoid new dependencies by default, but propose a dependency-based option when it substantially simplifies the implementation or replaces complex custom code. Explain the benefit, compatibility, limitations, and maintenance tradeoffs; flag the dependency for user approval before adoption. Do not install it during planning.

Recommend one approach. Discuss alternatives only when meaningful tradeoffs affect the decision. Flag consequential API changes, migrations, data-loss risks, or architectural changes for review. Report unrelated problems separately without adding fixes to the plan.

## 4. Present the plan

Start with the goal, recommended approach, and material decisions. Organize code changes by file, in implementation order where useful. For each file, identify the actual or proposed class, function, or block and explain:

- What behavior or contract changes.
- Why the change belongs there and how it relates to other affected code.
- Consequential choices: state ownership, defaults, lifecycle, error handling, and compatibility, where applicable.

Scale detail to the task. Use actual source names and name proposed fields, types, and method contracts when they affect integration. Leave incidental local naming for coding. Mention unchanged callers only when useful.

Use prose by default. Include short language-tagged excerpts to clarify complex algorithms, ordering, or contracts, and preferably show the essential architectural entities (interfaces, classes, state models, or public signatures) when they are important to reviewing the design. Omit boilerplate and full implementations. Distinguish existing code from proposed code.

Explain call order and data flow when consequential, especially across asynchronous, initialization, or persistence boundaries. Inspect the actual queue or serialization mechanism before claiming ordering guarantees. Use diagrams only when requested or when they clarify complex interactions.

Describe focused verification: starting conditions, actions, and observable results. Cover behavior rather than repeating checks for each file. Give exact commands only when verified from the project. Separate proposed checks from completed checks; inspection alone does not establish compilation, runtime behavior, persistence, or migration guarantees.

Before presenting, check consistency across file entries and event sequences, coverage of requested behavior, and the purpose of each addition. Include only material risks, assumptions, and unresolved decisions. Show the plan in the conversation; save a separate file only when requested or required by the project.

## 5. Revise or hand off

When revising an existing plan, reuse verified findings and unchanged decisions. Update only affected sections and their dependent contracts, data flows, and verification steps. Recheck overall consistency without repeating unrelated investigation.

Do not modify application code, run builds or tests, install dependencies, deploy, or commit as part of planning. Run builds or tests only when explicitly requested and permitted. Respect project and session restrictions. Approval of a plan alone does not authorize implementation; wait for explicit permission to implement. If implementation was already explicitly authorized, honor any agreed review checkpoint without requesting duplicate permission.
