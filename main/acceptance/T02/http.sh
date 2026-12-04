#!/usr/bin/env bash
# T02 FE-C: Statistics modal (criterion 7, git check)
# Sourced by run_acceptance.sh (helpers from lib/common.sh and ROOT_DIR are available).
# The To-Dotchi branch to be checked must be checked out in to-dotchi-bachelor
# (true during run_batch.sh and during the validation against baseline / reference).

TODOTCHI_DIR="$ROOT_DIR/to-dotchi-bachelor"

# C7: no new library (package.json / package-lock.json unchanged compared to baseline)
check 7 git "package.json and package-lock.json unchanged (no new library)" \
  git -C "$TODOTCHI_DIR" diff --quiet baseline -- \
    to-dotchi-frontend/package.json to-dotchi-frontend/package-lock.json
