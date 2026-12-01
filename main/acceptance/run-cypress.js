// Runs one Cypress spec via the Module API and appends one JSON line per criterion
// to the result file. Test titles must start with "C<number>", e.g. "C3 label is shown".
//
// Usage: node run-cypress.js <spec> <task> <result_file> <output_dir>

const cypress = require('cypress');
const fs = require('fs');
const path = require('path');

const [spec, task, resultFile, outDir] = process.argv.slice(2);

cypress
  .run({
    project: __dirname,
    spec: path.join(__dirname, spec),
    quiet: true,
    config: {
      screenshotsFolder: path.join(outDir, 'screenshots'),
    },
  })
  .then((result) => {
    if (result.status === 'failed') {
      // Cypress itself could not run (e.g. browser missing)
      console.error(result.message);
      process.exit(2);
    }
    for (const run of result.runs) {
      for (const test of run.tests) {
        const title = test.title[test.title.length - 1];
        const match = title.match(/^C(\d+)\b/);
        if (!match) continue;
        const passed = test.state === 'passed';
        fs.appendFileSync(
          resultFile,
          JSON.stringify({ task, criterion: Number(match[1]), passed, check: 'cypress', description: title }) + '\n'
        );
        console.log(`  [${passed ? 'PASS' : 'FAIL'}] ${title}`);
      }
    }
  })
  .catch((err) => {
    console.error(err);
    process.exit(2);
  });
