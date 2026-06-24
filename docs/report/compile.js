/**
 * Compile all chapter markdown files into a single Final_Report.md
 * Usage: node docs/report/compile.js
 */
const fs = require('fs');
const path = require('path');

const reportDir = __dirname;
const outputFile = path.join(reportDir, '..', 'Final_Project_Report_v2.md');

const chapters = [
  '00_front_matter.md',
  '01_introduction.md',
  '02_literature_survey.md',
  '03_proposed_system.md',
  '04_implementation.md',
  '05_results_discussions.md',
  '06_conclusion.md',
  '07_references.md',
  '08_appendices.md',
];

let combined = '';
for (const file of chapters) {
  const filePath = path.join(reportDir, file);
  if (fs.existsSync(filePath)) {
    combined += fs.readFileSync(filePath, 'utf-8');
    combined += '\n\n';
    console.log(`  ✓ Added: ${file}`);
  } else {
    console.warn(`  ✗ Missing: ${file}`);
  }
}

fs.writeFileSync(outputFile, combined, 'utf-8');
const lines = combined.split('\n').length;
const words = combined.split(/\s+/).length;
const pages = Math.round(words / 350); // ~350 words per page estimate

console.log(`\n✅ Report compiled to: ${outputFile}`);
console.log(`   Lines: ${lines}`);
console.log(`   Words: ~${words}`);
console.log(`   Estimated pages: ~${pages}`);
