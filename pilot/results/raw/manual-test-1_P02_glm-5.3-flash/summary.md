Manual pipeline test 1 (not part of results)
- iterations: 1, tokens: 6.5k sent / 833 received (rounded, console)
- commits: 1, files changed: ShopController, ShopService, ShopRepository (as expected)
- ./mvnw test: success (2/2), acceptance: 6/6
- issues found: German replies (system locale), summarization error at exit,
  broken umlauts in console, MSYS path conversion for docker exec
- exit code file was written after another command → wrong value (1); must be written directly after the check
