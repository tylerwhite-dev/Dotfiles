# Errors and recovery

On an error, unexpected change, or hook-modified content, pause writes and inspect HEAD, index, and selected content. A failed command may still have created a commit: verify it before retrying. Read errors are not evidence of absent entries.

Continue under existing approval only when the state is understood and the approved plan remains valid. Otherwise revise the plan and seek approval. Do not automatically fix hook failures, reset the index, or amend commits to recover. After a user stop, resume only on an explicit request.

Finally verify status and preservation of unrelated work. Remove only this run's unnecessary scratch files; retain and identify material needed for recovery after a partial failure.

For suggestions, return the messages. After execution, report verified hashes and subjects, checks performed, remaining planned commits, and unexpected or unverified state. Repeat full message bodies only on request.
