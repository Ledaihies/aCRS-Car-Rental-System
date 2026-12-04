const fs = require('fs');
const path = require('path');

const content = fs.readFileSync('generate_test_cases.js', 'utf8');
const match = content.match(/const sections = (\[[\s\S]*?\]);\s*\/\//);
if (!match) {
  console.error('No match found');
  process.exit(1);
}
const sections = eval(match[1]);

let md = '# BẢNG KỊCH BẢN KIỂM THỬ HỆ THỐNG aCRS (AUTOMATED CAR RENTAL SYSTEM)\n\n';
md += '> [!NOTE]\n';
md += '> Kịch bản kiểm thử được thiết kế dựa trên cấu trúc CSDL thực tế (**CarRentalDB** với 29 bảng), các Controller / Servlet / DAO và quy trình nghiệp vụ thực tế qua 3 Iteration của dự án aCRS.\n\n';
md += '## Hướng dẫn đưa vào Google Sheets / Microsoft Excel\n\n';
md += '1. **Cách 1 (Nhanh & Chuẩn nhất - Giữ nguyên định dạng ô & xuống dòng):** Mở tệp `test-cases-aCRS.html` bằng trình duyệt web (Chrome/Edge), nhấn `Ctrl + A` -> `Ctrl + C`, sau đó sang Google Sheets bấm `Ctrl + V`.\n';
md += '2. **Cách 2:** Mở tệp `test-cases-aCRS.tsv` bằng Notepad / VSCode, copy toàn bộ nội dung và dán trực tiếp vào ô `A1` của Google Sheets hoặc Excel.\n';
md += '3. **Cách 3:** Nhấp đúp chuột mở trực tiếp tệp `test-cases-aCRS.csv` bằng Microsoft Excel (tệp đã được nhúng sẵn mã ký tự UTF-8 BOM hiển thị tiếng Việt có dấu chuẩn 100%).\n\n';

sections.forEach(sec => {
  md += '### ' + sec.sectionId + '\n\n';
  md += '| Test Case ID | Test Case Description | Precondition | Test Steps | Expected Result | Notes | Result | Evidence |\n';
  md += '| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :--- |\n';
  sec.cases.forEach(c => {
    const stepsFormatted = c.steps.split('\n').join('<br>');
    const expFormatted = c.expected.split('\n').join('<br>');
    const notesFormatted = c.notes.split('\n').join('<br>');
    const pipeEsc = (s) => s.replace(/\|/g, '\\|');
    md += `| **${c.id}** | **${pipeEsc(c.desc)}** | ${pipeEsc(c.precondition)} | ${pipeEsc(stepsFormatted)} | ${pipeEsc(expFormatted)} | ${pipeEsc(notesFormatted)} | **${c.result}** | \`${pipeEsc(c.evidence)}\` |\n`;
  });
  md += '\n';
});

const artifactPath = 'C:\\Users\\ledai\\.gemini\\antigravity\\brain\\640316d4-8620-48f1-bd7d-e1fe479e3a8e\\test_cases_matrix.md';
fs.writeFileSync(artifactPath, md, 'utf8');
fs.writeFileSync(path.join(__dirname, 'test_cases_matrix.md'), md, 'utf8');

console.log('Artifact markdown written successfully! Bytes:', md.length);
