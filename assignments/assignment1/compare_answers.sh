#!/usr/bin/env bash

set -u

DB_PATH="${1:-imdb-cmudb2022.db}"
ANSWER_DIR="${2:-ans}"
SOLUTION_DIR="${3:-hw1-sols}"
DIFF_DIR=".answer-diffs"

if ! command -v sqlite3 >/dev/null 2>&1; then
    echo "Error: sqlite3 was not found in PATH." >&2
    exit 2
fi

if [[ ! -f "$DB_PATH" ]]; then
    echo "Error: database not found: $DB_PATH" >&2
    exit 2
fi

if [[ ! -d "$ANSWER_DIR" || ! -d "$SOLUTION_DIR" ]]; then
    echo "Error: expected directories '$ANSWER_DIR' and '$SOLUTION_DIR'." >&2
    exit 2
fi

mkdir -p "$DIFF_DIR"
rm -f "$DIFF_DIR"/*.actual "$DIFF_DIR"/*.expected \
    "$DIFF_DIR"/*.diff "$DIFF_DIR"/*.error 2>/dev/null || true

passed=0
failed=0
errors=0
missing=0
compared=0

run_sql() {
    local sql_file="$1"
    local output_file="$2"
    local error_file="$3"

    sqlite3 -batch -bail -noheader "$DB_PATH" \
        < "$sql_file" > "$output_file" 2> "$error_file"
}

for solution_file in "$SOLUTION_DIR"/q[0-9]*.sql; do
    [[ -e "$solution_file" ]] || continue

    filename="$(basename "$solution_file")"
    answer_file="$ANSWER_DIR/$filename"
    stem="${filename%.sql}"

    if [[ ! -f "$answer_file" ]]; then
        printf 'MISSING  %s\n' "$filename"
        missing=$((missing + 1))
        continue
    fi

    compared=$((compared + 1))
    actual="$DIFF_DIR/$stem.actual"
    expected="$DIFF_DIR/$stem.expected"
    actual_error="$DIFF_DIR/$stem.actual.error"
    expected_error="$DIFF_DIR/$stem.expected.error"
    diff_file="$DIFF_DIR/$stem.diff"

    if ! run_sql "$answer_file" "$actual" "$actual_error"; then
        printf 'ERROR    %s (your SQL failed; see %s)\n' \
            "$filename" "$actual_error"
        errors=$((errors + 1))
        continue
    fi

    if ! run_sql "$solution_file" "$expected" "$expected_error"; then
        printf 'ERROR    %s (solution SQL failed; see %s)\n' \
            "$filename" "$expected_error"
        errors=$((errors + 1))
        continue
    fi

    if diff -u "$expected" "$actual" > "$diff_file"; then
        printf 'PASS     %s\n' "$filename"
        passed=$((passed + 1))
        rm -f "$actual" "$expected" "$actual_error" "$expected_error" "$diff_file"
    else
        printf 'FAIL     %s (see %s)\n' "$filename" "$diff_file"
        failed=$((failed + 1))
        rm -f "$actual_error" "$expected_error"
    fi
done

for answer_file in "$ANSWER_DIR"/q[0-9]*.sql; do
    [[ -e "$answer_file" ]] || continue

    filename="$(basename "$answer_file")"
    if [[ ! -f "$SOLUTION_DIR/$filename" ]]; then
        printf 'NO SOL   %s\n' "$filename"
        missing=$((missing + 1))
    fi
done

printf '\nCompared: %d  Passed: %d  Failed: %d  Errors: %d  Missing: %d\n' \
    "$compared" "$passed" "$failed" "$errors" "$missing"

if (( failed > 0 || errors > 0 || missing > 0 )); then
    exit 1
fi
