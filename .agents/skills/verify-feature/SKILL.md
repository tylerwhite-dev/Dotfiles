---
name: verify-feature
description: Verify an implemented app feature against its original specification, prepare the test environment, and draft a step-by-step test plan. After the user approves the plan, delegate it to a subagent using the model the user selected, wait for its report, and present the results. Use for end-to-end feature verification with user approval before testing.
---

# Verify a feature against its specification

The parent agent reviews the requirements and changes, prepares the app, and obtains approval for the plan. The subagent runs the approved checks and reports its observations to the parent agent. Use the user's language for all user-facing communication.

## Compare requirements with the implementation

- Find the original specification and any agreed clarifications using links, the issue number, project documents, or chat context. Refer to specific requirements. If a source is unavailable, note the gap and ask the user only about information that determines the expected outcome. Continue reviewing the requirements you have.
- Identify the repository and the range of changes under review. For a branch or PR, verify the comparison base. For a working tree, include relevant staged, unstaged, and untracked files, as well as in-scope submodule changes.
- For each requirement, trace the path from the user action or input event to the result. Check related flows that share the changed logic, data, or state.
- Record behavior supported by the code, deviations from the specification, and questions that require running the app. For each deviation, cite the requirement, the code location, and the consequence. The original specification informs the plan. The user approves the scope of the actual test run.

**Example.** “Requirement R-1 says the selected mode must survive an app restart. The change saves the mode and reads it at startup. The code review identified the save and restore paths. The test plan will verify what the app displays after relaunch.”

## Prepare the environment

Check the required configuration, device or emulator, test data, and access. Perform only explicitly requested setup actions. If the user explicitly requested a build or launch and you can perform it, do so before presenting the plan. Follow the project's build and launch procedures, including any skills required by its instructions, and respect the current session's permissions.

Before the first setup or test action that writes files, choose and record an absolute path for a directory dedicated to this run. Use the current task workspace provided by the environment, or a dedicated subdirectory of the system temporary directory if no task workspace is available. Keep scratch files and retained evidence in separate locations within the run directory. Never fall back to the current working directory or write test files to a notes vault such as `work-notes` or any unrelated directory. If no suitable location is available, report the limitation before taking a step that requires writing a file.

Record the source revision, build variant, artifact path, device, and launch result when available. Verify that the running app matches the changes under review. During setup, confirm environment readiness and app launch only. Run the test scenarios after the user approves the plan.

If a build or launch is necessary and the user has not requested it yet, include it explicitly as a setup step in the plan. Before asking for approval, list the prerequisites for an autonomous run and say which are ready. If the test requires physical hardware, a connection to a test rig, a test account, or access, state exactly what is needed, why, and what the user needs to prepare in advance. For example, "Connect a physical camera to the test rig to verify stream switching. The subagent will run the entire scenario." If a substitute can verify only part of the behavior, describe that limit in the plan. For each blocker, name the cause and the affected scenarios.

**Example.** “The QA device is connected and an existing build matches the reviewed revision. The user requested a launch, so the parent agent opens the app and confirms that Settings is reachable. Changing the mode and restarting the app are part of the test plan.”

## Present the plan and wait for approval

Briefly describe the feature under test, setup outcome, and limitations. The plan is the testing brief the user approves. Default to one short end-to-end scenario with a few steps that show whether the core logic works. Add a separate scenario only if it is needed to test a material branch of the core logic or if the user requests broader testing. Link each scenario to the relevant requirement. Provide a full coverage matrix and additional regression scenarios on request.

For each scenario, include:

- A stable ID, such as `TC-01`, and the requirement or behavior under test.
- The required starting state, screen, role, data, device, and connections.
- Numbered steps with one specific action and one observable expected result per step. Use actual control names, values, commands, or events. Say where to observe the result.
- Any steps needed to restore the original settings or remove temporary test data.

If the run creates files, give the run directory in the plan and specify which evidence to retain for the report.

Flag any scenario expected to expose a discrepancy already found during review. Explicitly list any automated tests you propose running and any remaining setup actions.

While drafting the plan, ask the user which model to use for the subagent. If the harness lists selectable models, offer the available options. Ask in the user's language, and include the selected model in the plan before requesting approval to run it. Include a reasoning effort only if the user requests it and the harness supports it. Selecting a model does not authorize test execution.

Before requesting approval, check whether the current harness can launch a subagent using the selected model. Check the delegation capabilities and any model settings or overrides exposed by the harness. A model available to the parent agent may be unavailable for delegation. If support cannot be confirmed, disclose that uncertainty and distinguish it from confirmed support. If the requested model is unavailable, explain the limitation and ask the user to select an available model. If the harness only offers its default model, disclose that and ask whether to use it. Show the resulting choice in the plan and obtain explicit approval before running it. If the harness cannot spawn subagents, explain the limitation and wait for the user to decide how to proceed.

Ask **"Run this test plan?"** in the user's language and wait for an explicit answer.

- A "yes" or other unambiguous acceptance of the displayed plan authorizes the listed, available actions within the project rules. Create the subagent and start testing only after that approval.
- If the user declines, stop after presenting the plan.
- If the user requests changes, present the revised plan and wait for approval. If, after approval, the version under test, the set of scenarios, or the consequences of the actions change materially, get approval for the revised plan before running the affected checks.

**Example.** “Which model should the subagent use?” Once the choice is confirmed as available, list it in the plan. Present `TC-01` for requirement `R-1` with `Standard` as the starting mode.

1. Select `Economy`. Settings shows `Economy` as selected.
2. Restart the app and reopen Settings. Settings still shows `Economy`.

Restore `Standard` afterward. Ask “Run this test plan?” and wait for explicit approval.

## Delegate the approved plan to a subagent

After the user approves the plan, check for any changes to model availability or configuration before dispatch. Use the harness's delegation mechanism to start a subagent with the selected model or the explicitly approved harness default. If support could not be confirmed during planning, attempt the approved launch only if the harness can explicitly request that model. Check the effective model when the harness exposes it. If the harness reports a substitution, disclose the actual model and any checks already run with it. Pause any remaining checks where possible and obtain approval before continuing on a different model. Set a reasoning effort only if the user requested it and the harness supports it. If the approved model becomes unavailable, explain the limitation, ask the user for a new choice, and obtain approval for the updated plan before starting. If subagent delegation is unavailable, explain the limitation and wait for the user's decision on how to proceed.

Give the subagent the full approved plan with its scenario IDs, the original specification and clarifications, the repository and version under test, the build artifact path, the device, the starting state, and any known constraints. List the actions the user approved and the applicable project rules. The subagent performs the steps autonomously. If a prerequisite is missing, wait until it is ready before running the affected scenario, or record it as Blocked. Continue independent approved checks.

Pass the same run directory, evidence to retain, and cleanup rules to the subagent. Before using a tool that saves files automatically, check its destination and direct it into the run directory. If the destination cannot be confirmed or redirected to that directory, skip the file capture and record the observation in text. Report any step that requires the file as blocked.

Instruct the subagent to:

1. Verify that the environment and version match the plan. Run the approved scenarios and record the observed results. If a blocker arises, continue independent checks.
2. Assign each scenario a status of Passed, Failed, Blocked, or Not run. Passed requires actual execution and agreement between observed and expected results. Blocked means a specific missing prerequisite or obstacle prevented the check from being completed. Give a reason for every scenario marked Not run.
3. Use the same scenario IDs in the report as in the plan. For every Passed or Failed scenario, identify the key step and record the actual observation. Attach evidence from the current run when available, such as a screenshot, log line, app response, or command output. If the evidence cannot be saved, describe what was directly observed and explain why the evidence is unavailable. For a discrepancy, include the expected behavior and reproduction conditions. If a scenario stops early, state why and identify the last completed step if execution began. Perform any cleanup required by the plan and report what remains.
4. Before returning the report, delete scratch files created by this run, including after an error or cancellation if cleanup can still run. Keep report evidence in the run directory or transfer it through the environment's supported report mechanism before deleting its temporary source. Delete only files created by this run. Report the path and reason for each scratch file you could not remove.
5. Return the full scenario report through the completion mechanism the harness supports. Include accessible links or attachments for retained evidence.

The subagent works within the approved plan. Code changes and checks outside the plan require a separate request.

**Example.** “Run approved scenario `TC-01` on the QA device using the verified build. Start in `Standard`. Record the mode shown after relaunch, capture a screenshot if available, and restore `Standard`.” If the environment can no longer launch the approved model, explain the limitation and wait for approval of a revised plan.

## Wait for the report and present results

Stay in the current task until you receive the completed report through the mechanism the harness provides. Accept it from a synchronous delegation result, a completion notification, or a status or result facility, as available. If the harness indicates completion without returning a report, try to retrieve it through the available mechanism and report any missing results. If the subagent encounters a blocker you can resolve within the approved actions, resolve it and resume the affected checks. Keep confirmed results. Repeat steps only when necessary to restore the starting state or when the previous result no longer applies. Match the scenario IDs and observations in the report to the approved plan and the version under test. Ask the subagent for any missing statuses, observations, or explanations for discrepancies. If the run is interrupted, report the confirmed observations and say which checks still have no result.

If the subagent is interrupted before it can clean up, inspect the known run directory. Once the subagent has stopped writing, remove only confirmed scratch files from this run within your permissions and preserve report evidence. Apply the same cleanup to scratch files you created during setup. Include the path and reason for any scratch file that remains in the final report.

In the final response, give the version and environment tested, the number of scenarios by status, and the outcome for each scenario ID. Include the key observation and available evidence for Passed and Failed scenarios. For a defect, give the expected behavior and reproduction conditions. Explain why each Blocked or Not run scenario could not be completed. Present findings from code review, setup results, and observations from the test run separately.

**Example.** When the environment reports completion, retrieve the report through its available mechanism. Summarize it as “`TC-01` — Passed. Settings still showed `Economy` after relaunch. Evidence: screenshot from step 2. Restored `Standard`.”
