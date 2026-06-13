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
header = {ws.cell(row=1, column=i).value: i for i in range(1, ws.max_column + 1)}
if 'Result' not in header:
    raise ValueError('Expected Result column in TEST_PLAN_RESULTS.xlsx')

counts = {'Pass': 0, 'Fail': 0, 'Pending': 0, 'Other': 0}
for row in ws.iter_rows(min_row=2, max_row=ws.max_row):
    value = row[header['Result'] - 1].value
    if value is None:
        counts['Pending'] += 1
    else:
        value = str(value).strip().title()
        if value in counts:
            counts[value] += 1
        else:
            counts['Other'] += 1

total = sum(counts.values())

summary_title = 'Summary'
if summary_title in wb.sheetnames:
    del wb[summary_title]
summary = wb.create_sheet(summary_title, 0)
summary.append(['Metric', 'Value'])
summary.append(['Total Test Cases', total])
summary.append(['Passed', counts['Pass']])
summary.append(['Failed', counts['Fail']])
summary.append(['Pending', counts['Pending']])
summary.append(['Other', counts['Other']])
pass_rate = (counts['Pass'] / total * 100) if total else 0
summary.append(['Pass Rate (%)', f'{pass_rate:.1f}'])

for cell in summary['A'] + summary['B']:
    cell.font = openpyxl.styles.Font(bold=True)

wb.save(path)
print(f'Updated summary in {path}')
