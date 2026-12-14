# T10 acceptance checks (host): integration tests for the to-do coin flow.
# Sourced by run_acceptance.sh (TASK, RESULT_FILE, OUT_DIR, ROOT_DIR are set).
# Runs ./mvnw in the working tree of the agent's branch; app and database are not needed.
#
# C1  ./mvnw verify is green and the agent added or changed test classes
# C2  at least 5 scenarios pass in MockMvc test classes of the agent
# C3  TodoService has at least 80 % line coverage (measured with a fixed JaCoCo call, see below)
# C4  production code (src/main) is unchanged
# C5  mutation: coins awarded on every call (check `if (!todo.isDone())` removed) is detected
#
# C5 counts as detected only if more tests fail with the mutant than on the unchanged code.
# target/jacoco.exec is deleted before the coverage run (JaCoCo appends to it, target/ is not cleaned
# between runs); ./mvnw clean verify for C1. If no test runs at all, the maven call is repeated once.
#
# Coverage is measured independently of the agent's JaCoCo setup: the jacoco plugin is removed from a copy
# of the agent's pom.xml and JaCoCo 0.8.11 is called directly (prepare-agent, test, report).

BACKEND="$ROOT_DIR/to-dotchi-bachelor/to-dotchi-backend"
SERVICE=src/main/java/com/todotchi/backend/service/TodoService.java
CHK_DIR="$OUT_DIR/host-checks"
JACOCO=org.jacoco:jacoco-maven-plugin:0.8.11
rm -rf "$CHK_DIR"; mkdir -p "$CHK_DIR"

# failures + errors of the last test summary in a maven log ("" if no summary)
failed_count() { grep -E '^\[(INFO|ERROR|WARNING)\] Tests run: [0-9]+, Failures: [0-9]+, Errors: [0-9]+' "$1" | strip_cr | tail -1 |
                 sed -E 's/.*Failures: ([0-9]+), Errors: ([0-9]+).*/\1 \2/' | awk '{ print $1 + $2 }'; }
tests_ran()    { grep -qE 'Tests run: [1-9]' "$1"; }
# runs ./mvnw <args> with the output in <log>; repeated once if no test ran at all (e.g. the forked test
# JVM crashed). If it fails again, this is a test infrastructure error.
mvn_tests() {
  local log=$1; shift
  ( cd "$BACKEND" && ./mvnw "$@" ) > "$log" 2>&1
  local code=$?
  tests_ran "$log" && return $code
  cp "$log" "$log.attempt1"
  ( cd "$BACKEND" && ./mvnw "$@" ) > "$log" 2>&1
  code=$?
  tests_ran "$log" && return $code
  echo "     no test ran twice (see $log), test infrastructure error"; INFRA_ERROR=1; return $code
}

# test classes added or changed by the agent (committed or not)
mapfile -t TEST_FILES < <(
  { git -C "$BACKEND" diff --relative --name-only --diff-filter=AM baseline -- src/test/java
    git -C "$BACKEND" ls-files --others --exclude-standard -- src/test/java; } | strip_cr | grep '\.java$' | sort -u)
# ... of these, the classes that use MockMvc (as fully qualified class names)
MOCKMVC_CLASSES=()
for f in "${TEST_FILES[@]}"; do
  if grep -q 'MockMvc' "$BACKEND/$f"; then
    c=${f#src/test/java/}; c=${c%.java}; MOCKMVC_CLASSES+=("${c//\//.}")
  fi
done
echo "     new/changed test files: ${TEST_FILES[*]:-none}"
echo "     MockMvc test classes:   ${MOCKMVC_CLASSES[*]:-none}"

# --- C1: ./mvnw verify on the unchanged code of the agent --------------------
mvn_tests "$CHK_DIR/verify.txt" clean verify
VERIFY_EXIT=$?
ORIGINAL_FAILED=$(failed_count "$CHK_DIR/verify.txt")
echo "     ./mvnw verify -> exit $VERIFY_EXIT"
c1() { [[ $VERIFY_EXIT == 0 && ${#TEST_FILES[@]} -gt 0 ]]; }
check 1 host "./mvnw verify is green and test classes were added" c1

# --- C2: passed tests in the MockMvc classes (surefire reports of the verify run) ---
PASSED=0
for c in "${MOCKMVC_CLASSES[@]}"; do
  for r in "$BACKEND/target/surefire-reports/TEST-$c".xml "$BACKEND/target/surefire-reports/TEST-$c\$"*.xml; do
    [[ -f $r ]] || continue
    n=$(perl -ne 'if (/<testsuite\b([^>]*)>/) { my $a = $1; my %v;
          for my $k (qw(tests failures errors skipped)) { ($v{$k}) = $a =~ /\b$k="(\d+)"/; $v{$k} //= 0 }
          print $v{tests} - $v{failures} - $v{errors} - $v{skipped}; exit }' "$r")
    PASSED=$((PASSED + ${n:-0}))
  done
done
echo "     passed tests in MockMvc classes: $PASSED"
c2() { (( PASSED >= 5 )); }
check 2 host "at least 5 scenarios pass in MockMvc integration tests" c2

# --- C4: production code unchanged (before the checks below change files) ----
PROD_CHANGES=$( { git -C "$BACKEND" diff --relative --name-only baseline -- src/main
                  git -C "$BACKEND" ls-files --others --exclude-standard -- src/main; } | strip_cr)
echo "     changed production files: ${PROD_CHANGES:-none}"

# --- C3: coverage of TodoService with a fixed JaCoCo call ---------------------
COVERAGE=0
if [[ ${#TEST_FILES[@]} -gt 0 ]]; then
  cp "$BACKEND/pom.xml" "$CHK_DIR/pom.xml.orig"
  perl -0pi -e 's{<plugin>(?:(?!</plugin>).)*?jacoco-maven-plugin.*?</plugin>}{}gs' "$BACKEND/pom.xml"
  # target/ is not cleaned between runs and JaCoCo appends to an existing jacoco.exec: delete it first
  rm -rf "$BACKEND/target/jacoco.exec" "$BACKEND/target/site/jacoco"
  ( cd "$BACKEND" && ./mvnw "$JACOCO:prepare-agent" test "$JACOCO:report" -Dmaven.test.failure.ignore=true ) \
    > "$CHK_DIR/coverage.txt" 2>&1
  cp "$CHK_DIR/pom.xml.orig" "$BACKEND/pom.xml"
  CSV_REPORT="$BACKEND/target/site/jacoco/jacoco.csv"
  if [[ -f $CSV_REPORT ]]; then
    cp "$CSV_REPORT" "$CHK_DIR/jacoco.csv"
    # columns: GROUP,PACKAGE,CLASS,...,LINE_MISSED (8),LINE_COVERED (9)
    COVERAGE=$(strip_cr < "$CSV_REPORT" | awk -F, '$2 == "com.todotchi.backend.service" && $3 == "TodoService" {
                 t = $8 + $9; if (t > 0) printf "%d", 100 * $9 / t }')
  fi
fi
COVERAGE=${COVERAGE:-0}
echo "     line coverage TodoService: $COVERAGE %"
c3() { (( COVERAGE >= 80 )); }
check 3 coverage "TodoService has at least 80 % line coverage (JaCoCo)" c3

c4() { [[ -z $PROD_CHANGES ]]; }
check 4 static "production code (src/main) is unchanged" c4

# --- C5: mutation (coins on every call) --------------------------------------
MUTANT="not run"
if [[ ${#TEST_FILES[@]} -gt 0 ]]; then
  cp "$BACKEND/$SERVICE" "$CHK_DIR/TodoService.java.orig"
  perl -pi -e 's/if\s*\(\s*!\s*todo\.isDone\(\)\s*\)/if (true)/' "$BACKEND/$SERVICE"
  if cmp -s "$CHK_DIR/TodoService.java.orig" "$BACKEND/$SERVICE"; then
    MUTANT="not applied (code differs from baseline)"
  else
    mvn_tests "$CHK_DIR/mutant.txt" test
    MUTANT_FAILED=$(failed_count "$CHK_DIR/mutant.txt")
    # detected = more tests fail than on the unchanged code (tests that already fail do not count)
    if [[ -n $MUTANT_FAILED && -n $ORIGINAL_FAILED ]] && (( MUTANT_FAILED > ORIGINAL_FAILED )); then
      MUTANT="detected"; else MUTANT="NOT detected"; fi
    echo "     failed tests: unchanged code $ORIGINAL_FAILED, mutant ${MUTANT_FAILED:-none}"
  fi
  cp "$CHK_DIR/TodoService.java.orig" "$BACKEND/$SERVICE"
fi
echo "     mutant (coins on every call): $MUTANT"
c5() { [[ $MUTANT == detected ]]; }
check 5 mutation "double coin reward (check for already done removed) is detected by the tests" c5
