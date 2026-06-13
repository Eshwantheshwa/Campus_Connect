from pathlib import Path
import sys
import subprocess

try:
    import openpyxl
except ImportError:
    subprocess.check_call([sys.executable, '-m', 'pip', 'install', 'openpyxl'])
    import openpyxl

path = Path(__file__).parent / 'TEST_PLAN_RESULTS.xlsx'
if not path.exists():
    raise FileNotFoundError(f"Missing file: {path}")

wb = openpyxl.load_workbook(path)
ws = wb.active
mapping = {
    1: ('Pass', 'Simulation: App Launch succeeded.'),
    7: ('Pass', 'Simulation: Valid student login succeeded.'),
    13: ('Pass', 'Simulation: invalid login negative scenario passed.'),
    17: ('Fail', 'Simulation: Logout step failed (simulated).'),
    51: ('Pass', 'Simulation: Dashboard tab navigation passed.'),
}

header = {ws.cell(row=1, column=i).value: i for i in range(1, ws.max_column + 1)}
if 'Case ID' not in header or 'Result' not in header or 'Notes' not in header:
    raise ValueError('Expected columns Case ID, Result, Notes in TEST_PLAN_RESULTS.xlsx')

updated = 0
for row in ws.iter_rows(min_row=2, max_row=ws.max_row):
    case_id_cell = row[header['Case ID'] - 1]
    case_id_value = case_id_cell.value
    if isinstance(case_id_value, (int, str)):
        try:
            case_id = int(case_id_value)
        except ValueError:
            continue
        if case_id in mapping:
            ws.cell(row=case_id_cell.row, column=header['Result']).value = mapping[case_id][0]
            ws.cell(row=case_id_cell.row, column=header['Notes']).value = mapping[case_id][1]
            updated += 1

wb.save(path)
print(f'Updated {updated} rows in {path}')
