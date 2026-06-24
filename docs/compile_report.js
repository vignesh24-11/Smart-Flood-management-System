const fs = require('fs');
const path = require('path');

const chaptersDir = path.join(__dirname, 'chapters');
const outputFile = path.join(__dirname, 'Final_Project_Report.md');

// Read all files in the chapters directory
fs.readdir(chaptersDir, (err, files) => {
    if (err) {
        console.error('Error reading the chapters directory:', err);
        return;
    }

    // Filter for markdown files and sort alphabetically to ensure correct order
    const mdFiles = files
        .filter(file => file.endsWith('.md'))
        .sort((a, b) => {
            // Sorting based on numeric prefix if available, otherwise strict string comparison
            const numA = parseInt(a.split('_')[0], 10);
            const numB = parseInt(b.split('_')[0], 10);
            if (!isNaN(numA) && !isNaN(numB)) {
                return numA - numB;
            }
            return a.localeCompare(b);
        });

    let masterContent = '';

    mdFiles.forEach(file => {
        const filePath = path.join(chaptersDir, file);
        const fileContent = fs.readFileSync(filePath, 'utf8');
        
        // Add content with a pagebreak divider for formatting
        masterContent += fileContent;
        masterContent += '\n\n---\n\\pagebreak\n\n';
    });

    // Write to the final output file
    fs.writeFileSync(outputFile, masterContent, 'utf8');
    console.log(`Successfully compiled ${mdFiles.length} chapters into ${outputFile}`);
});
