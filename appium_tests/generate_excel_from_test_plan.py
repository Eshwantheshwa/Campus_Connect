from pathlib import Path
import sys
import subprocess

try:
    from openpyxl import Workbook
    from openpyxl.styles import Font
except ImportError:
    subprocess.check_call([sys.executable, '-m', 'pip', 'install', 'openpyxl'])
    from openpyxl import Workbook
    from openpyxl.styles import Font

md_path = Path(__file__).parent / 'TEST_PLAN.md'
if not md_path.exists():
    raise FileNotFoundError(f"Missing file: {md_path}")

text = md_path.read_text(encoding='utf-8')
lines = text.splitlines()

wb = Workbook()
ws = wb.active
ws.title = 'Appium Test Plan'
ws.append(['Category', 'Case ID', 'Description'])
for cell in ws[1]:
    cell.font = Font(bold=True)

current_category = ''

for line in lines:
    stripped = line.strip()
    if stripped.startswith('### '):
        current_category = stripped[4:].strip()
        continue
    if stripped and stripped[0].isdigit() and '.' in stripped:
        parts = stripped.split('.', 1)
        case_id = parts[0].strip()
        desc = parts[1].strip()
        ws.append([current_category, case_id, desc])

output = Path(__file__).parent / 'TEST_PLAN.xlsx'
wb.save(output)
print(f'Created: {output.resolve()}')
