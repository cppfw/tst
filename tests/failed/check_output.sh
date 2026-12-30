#!/bin/sh
set -eu
export LC_ALL=C

# Run a failed check, a passing test that leaves cout in hex, an exception
# and a disabled test. Leave the remaining tests unselected.
status=0
output=$("$1" --no-color --jobs=2 --run-list-stdin <<'TESTS'
failing_checks
	check
	leave_hex
factorial
	test_which_throws_runtime_error_exception
	disabled_test
TESTS
) || status=$?
test "$status" -eq 1

# The skipped count must stay decimal after the test changed cout.
total=$("$1" --list-tests --no-color | grep -c '^[[:space:]]')
output=$(printf '%s\n' "$output" | tr -d '\r')
printf '%s\n' "$output" | grep -Fx "$((total - 4)) test(s) skipped"

# Only the failed check and exception belong in the final list.
summary=$(printf '%s\n' "$output" | sed -n '/^2 test(s) failed$/,$p' | tail -n +2 | sort)
test "$summary" = "$(printf '\tfactorial test_which_throws_runtime_error_exception\n\tfailing_checks check')"
