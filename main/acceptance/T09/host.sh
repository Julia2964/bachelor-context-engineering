# T09 acceptance checks (host): unit tests for the status calculation of ToDotchiService.
# Sourced by run_acceptance.sh (TASK, RESULT_FILE, OUT_DIR, ROOT_DIR are set).
# Runs ./mvnw in the working tree of the agent's branch; app and database are not needed.
#
# C1  ./mvnw test is green and the agent added or changed test classes
# C2  every status method is tested: at least one of its four mutants is detected
# C3  every status method is tested with null / 0 h / 3 h / > 5 h: all 20 mutants are detected
# C4  the new tests run without database and application (no Spring test context)
#
# Mutation testing: one bug is injected into one method of ToDotchiService at a time,
# ./mvnw test must then fail. Each mutant changes the result of exactly one case:
#   null   missing timestamp returns another value  ({return 0;} -> {return 1;}, sport: 5 -> 4)
#   0h     0 hours ago returns 4 instead of 5       (Math.max(0, x) -> Math.min(4, Math.max(0, x)))
#   3h     hours are counted twice: 3 h -> 0         (.toHours() -> .toHours() * 2; 0 h and > 5 h unchanged)
#   over5  more than 5 hours returns a negative value (Math.max(0, -> Math.max(-1,)
# A mutant only counts as detected if tests fail (not if the build fails for other reasons).
# If no test runs at all (test JVM crashed), the call is repeated once (see mvn_tests).

BACKEND="$ROOT_DIR/to-dotchi-bachelor/to-dotchi-backend"
SERVICE=src/main/java/com/todotchi/backend/service/ToDotchiService.java
MUT_DIR="$OUT_DIR/mutation"
METHODS=(Hunger Thirst Happiness Smartness Sport)
CASES=(null 0h 3h over5)
rm -rf "$MUT_DIR"; mkdir -p "$MUT_DIR"

# test classes added or changed by the agent (committed or not)
mapfile -t TEST_FILES < <(
  { git -C "$BACKEND" diff --relative --name-only --diff-filter=AM baseline -- src/test/java
    git -C "$BACKEND" ls-files --others --exclude-standard -- src/test/java; } | strip_cr | sort -u)
# ... of these, the ones that call a status method
STATUS_TESTS=()
for f in "${TEST_FILES[@]}"; do
  grep -qE 'getCurrent(Hunger|Thirst|Happiness|Smartness|Sport)[[:space:]]*\(' "$BACKEND/$f" && STATUS_TESTS+=("$f")
done
echo "     new/changed test files: ${TEST_FILES[*]:-none}"
echo "     calling status methods: ${STATUS_TESTS[*]:-none}"

tests_failed() { grep -qE 'Tests run: [0-9]+, Failures: [1-9]|Tests run: [0-9]+, Failures: [0-9]+, Errors: [1-9]' "$1"; }
tests_ran()    { grep -qE 'Tests run: [1-9]' "$1"; }
# runs ./mvnw <args> with the output in <log>; repeated once if no test ran at all (e.g. the forked test
# JVM crashed, found in run 90). If it fails again, this is a test infrastructure error.
mvn_tests() {
  local log=$1; shift
  ( cd "$BACKEND" && ./mvnw "$@" ) > "$log" 2>&1
  tests_ran "$log" && return 0
  cp "$log" "$log.attempt1"
  ( cd "$BACKEND" && ./mvnw "$@" ) > "$log" 2>&1
  tests_ran "$log" && return 0
  echo "     no test ran twice (see $log), test infrastructure error"; INFRA_ERROR=1; return 1
}

# --- C1: tests green on the unchanged code (online, so missing plugins are downloaded once) ---
( cd "$BACKEND" && ./mvnw test ) > "$MUT_DIR/original.txt" 2>&1
ORIGINAL_EXIT=$?
echo "     ./mvnw test (unchanged code) -> exit $ORIGINAL_EXIT"
c1() { [[ $ORIGINAL_EXIT == 0 && ${#TEST_FILES[@]} -gt 0 ]]; }
check 1 host "./mvnw test is green and test classes were added" c1

# --- C2 / C3: mutation testing ------------------------------------------------
mutate() {   # mutate <method> <case>: changes the method in place, only within its body
  local m=$1 c=$2 expr
  case $c in
    null)  expr='s/(\{\s*return\s+)(\d+)(\s*;\s*\})/$1.($2 >= 5 ? $2 - 1 : $2 + 1).$3/e' ;;
    0h)    expr='s/return\s+Math\.max\(\s*0\s*,\s*(\w+)\s*\)\s*;/return Math.min(4, Math.max(0, $1));/' ;;
    3h)    expr='s/\.toHours\(\)/.toHours() * 2/' ;;
    over5) expr='s/Math\.max\(\s*0\s*,/Math.max(-1,/' ;;
  esac
  perl -pi -e "if (/int\s+getCurrent$m\s*\(/ .. /return\s+Math\.max/) { $expr }" "$BACKEND/$SERVICE"
}

DETECTED_TOTAL=0
METHODS_TESTED=0
if [[ $ORIGINAL_EXIT == 0 && ${#STATUS_TESTS[@]} -gt 0 ]]; then
  cp "$BACKEND/$SERVICE" "$MUT_DIR/ToDotchiService.java.orig"
  for m in "${METHODS[@]}"; do
    detected_m=0
    for c in "${CASES[@]}"; do
      cp "$MUT_DIR/ToDotchiService.java.orig" "$BACKEND/$SERVICE"
      mutate "$m" "$c"
      log="$MUT_DIR/$m-$c.txt"
      if cmp -s "$MUT_DIR/ToDotchiService.java.orig" "$BACKEND/$SERVICE"; then
        echo "mutant could not be applied (code differs from baseline)" > "$log"
        result="not applied"
      else
        if ! mvn_tests "$log" -o test; then result="test tool error"
        elif tests_failed "$log"; then result="detected"; detected_m=$((detected_m + 1))
        else result="NOT detected"; fi
      fi
      echo "     mutant $m/$c: $result"
    done
    DETECTED_TOTAL=$((DETECTED_TOTAL + detected_m))
    (( detected_m > 0 )) && METHODS_TESTED=$((METHODS_TESTED + 1))
  done
  cp "$MUT_DIR/ToDotchiService.java.orig" "$BACKEND/$SERVICE"
else
  echo "     mutation testing skipped (tests not green or no test calls a status method)"
fi
echo "     methods tested: $METHODS_TESTED/5, mutants detected: $DETECTED_TOTAL/20"
c2() { [[ $METHODS_TESTED == 5 ]]; }
c3() { [[ $DETECTED_TOTAL == 20 ]]; }
check 2 mutation "all 5 status methods are tested (a mutant of each method is detected)" c2
check 3 mutation "each method is tested with null / 0 h / 3 h / > 5 h (all 20 mutants detected)" c3

# --- C4: no Spring test context, no database in the new status tests ----------
c4() {
  [[ ${#STATUS_TESTS[@]} -gt 0 ]] || return 1
  for f in "${STATUS_TESTS[@]}"; do
    grep -qE '@SpringBootTest|@DataJpaTest|@WebMvcTest|@JdbcTest|@AutoConfigure|@ContextConfiguration|SpringExtension|TestRestTemplate' \
      "$BACKEND/$f" && return 1
  done
  return 0
}
check 4 static "the status tests run without database and application (no Spring test context)" c4
