# Stateful differential testing and minimized replay

Import atcoder/extra/debug/stateful_test. stressOperations combines the existing stressTest and shrinkSeq. The generator returns a sequence of operations; each solver starts from fresh state and returns one logical result per operation. Provide a validator for input constraints and optionally a simpler operation generator. A comparator returns an empty string for agreement and a stable reason otherwise. Shrinking preserves that first reason by default.

The optional failure contains the seed, trial, original and minimized input, shrink counts, both output sequences and first mismatching operation. An explicit failurePath saves both the original and minimized JSON reports.

With tracing enabled, saveOperationReplay reruns the minimized input using supplied replay callbacks, verifies that the returned outputs match the recorded failure, and saves two execution logs. Call checkpointOperationValue at the correct logical step with an explicitly computed display value. The common HTML viewer compares matching logical keys and can jump to the first recorded mismatch. Missing or indistinguishable displayed checkpoints cannot establish equality of the true outputs.

This is a local testing utility. It assumes deterministic replays, independent state, and valid input. The random tests do not prove correctness, and the shrinker does not guarantee a globally minimum counterexample. Use existing exception capture and an external process supervisor where appropriate.
