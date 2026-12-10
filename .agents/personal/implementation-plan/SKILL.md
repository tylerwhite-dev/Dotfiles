---
name: implementation-plan
description: Write source-grounded implementation plans organized by file, explaining what changes, why, and how the changes interact. Use when the user wants to review a concrete code change plan before implementation.
---

# Implementation plans

For code changes, produce a file-by-file plan that the user can review before edits. For other technical plans, choose a structure appropriate to the task instead of inventing source files or code changes. Write in the user's language.

## Investigation and scope

Read project instructions and inspect the relevant code before proposing changes. Trace inputs through callers, state owners, transformations, and consumers, including initialization, persistence, or asynchronous boundaries when relevant. Read the bodies on both sides of the proposed change and look for existing mechanisms that can be reused. Focus on the paths needed to choose and explain the design.

Choose the smallest sufficient solution. Prefer the existing owner of the data or responsibility, and avoid unnecessary state, functions, types, dependencies, layers, and unrelated refactoring. Do not sacrifice correctness, clarity, or existing boundaries for fewer lines, and do not duplicate logic merely to avoid a small shared change. Explain why a new entity or mechanism is needed when existing code cannot handle the responsibility cleanly.

Distinguish inspected facts from proposals. Verify existing symbols and locations, never invent line numbers, and label new paths as proposed. Use clickable absolute file links where supported. If the source or a material fact is unavailable, state the uncertainty and what evidence would resolve it.

For a planning-only request, do not modify application code or begin implementation. Respect session and project restrictions on checks, builds, installation, deployment, and commits. If implementation is already authorized, honor any agreed review checkpoint without requesting duplicate permission. Show the plan in the conversation; save a separate file only when requested or required by the project.

## Plan

Start with a concise recommended approach and any decisions needed to understand its scope. Organize the changes by file, in implementation order when useful. For each file, identify the relevant class, function, or block and explain:

- What behavior or contract will change.
- Why the change belongs there and how it relates to the other affected code.
- The consequential implementation choices, such as state ownership, defaults, lifecycle, error handling, or compatibility, when applicable.

Make each entry concrete enough to review, using actual source names. Name proposed fields, types, or method contracts when they affect behavior or integration, but leave incidental local naming and implementation details for coding. Mention unchanged callers only when that clarifies the scope.

Scale detail to the task. A local change may need only a few sentences. A change across components may need contracts, data flow, and relevant failure cases. Describe changes in prose by default; include short language-tagged code excerpts when they make an algorithm, contract, ordering, or consequential decision easier to assess, or when the user requests code. Do not write full implementations merely to satisfy the format. Distinguish excerpts of existing code from proposed code.

Explain the order of calls or data flow when it matters, especially for asynchronous work, initialization, persistence, or interactions across files. Inspect the actual queue or serialization mechanism before claiming ordering guarantees. Use a diagram only when requested or when it makes a complex interaction clearer.

Briefly describe focused verification of the resulting behavior: starting conditions, actions, and observable results where helpful. Cover the full behavior rather than repeating a test for every file. Give exact commands only when verified from the project, and distinguish proposed checks from checks actually performed. Inspection alone does not establish compilation, device behavior, persistence, or migration guarantees.

Resolve routine choices using the code and task context. Recommend a specific approach; discuss alternatives only when their tradeoffs matter to the decision. Ask about missing information only when it could materially change the design and cannot be resolved through inspection.

Before presenting the plan, check that the file entries and any event sequence agree, that the design covers the requested behavior, and that each proposed addition has a concrete purpose. Remove unnecessary complexity and boilerplate while preserving important risks and uncertainty.
