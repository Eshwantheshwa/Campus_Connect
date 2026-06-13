import os
import openpyxl
from openpyxl.styles import Font, Alignment, PatternFill, Border, Side
from openpyxl.utils import get_column_letter
from datetime import datetime

class ExcelReportGenerator:
    """
    Generates a professionally styled Excel spreadsheet report containing the E2E Appium 
    test results, complete with visual metrics, color-coded statuses, and direct 
    clickable links to failure screenshots.
    """
    def __init__(self, filename=None):
        if filename is None:
            # Save to standard reports directory inside the Appium folder
            reports_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "reports"))
            os.makedirs(reports_dir, exist_ok=True)
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            self.filename = os.path.join(reports_dir, f"e2e_test_report_{timestamp}.xlsx")
        else:
            self.filename = filename
            
        self.wb = openpyxl.Workbook()
        self.ws = self.wb.active
        self.ws.title = "Appium Test Suite Results"
        
        # Theme Color Palette - Sleek HSL Tailored Hues
        self.primary_navy = "1B2A4A"  # Dark Slate Navy
        self.accent_blue = "D0E1FD"   # Soft Blue Accent
        self.pass_green = "E2F0D9"    # Soft Mint Green
        self.pass_font_color = "385723"
        self.fail_red = "FCE4D6"      # Soft Salmon Red
        self.fail_font_color = "C00000"
        self.zebra_light = "F9FAFB"
        
        # Font Definitions
        self.title_font = Font(name="Segoe UI", size=15, bold=True, color="FFFFFF")
        self.header_font = Font(name="Segoe UI", size=10, bold=True, color="FFFFFF")
        self.bold_font = Font(name="Segoe UI", size=10, bold=True, color="333333")
        self.regular_font = Font(name="Segoe UI", size=10, color="333333")
        self.pass_font = Font(name="Segoe UI", size=10, bold=True, color=self.pass_font_color)
        self.fail_font = Font(name="Segoe UI", size=10, bold=True, color=self.fail_font_color)
        
        # Fills
        self.header_fill = PatternFill(start_color=self.primary_navy, end_color=self.primary_navy, fill_type="solid")
        self.sub_header_fill = PatternFill(start_color=self.accent_blue, end_color=self.accent_blue, fill_type="solid")
        self.pass_fill = PatternFill(start_color=self.pass_green, end_color=self.pass_green, fill_type="solid")
        self.fail_fill = PatternFill(start_color=self.fail_red, end_color=self.fail_red, fill_type="solid")
        self.zebra_fill = PatternFill(start_color=self.zebra_light, end_color=self.zebra_light, fill_type="solid")
        
        # Borders
        thin_border_side = Side(border_style="thin", color="E0E0E0")
        self.thin_border = Border(left=thin_border_side, right=thin_border_side, top=thin_border_side, bottom=thin_border_side)
        
        # Enable Gridlines
        self.ws.views.sheetView[0].showGridLines = True
        
    def generate_report(self, test_results, summary):
        # 1. Main Header Title
        self.ws.merge_cells("A1:H1")
        self.ws["A1"] = "CAMPUS CONNECT - MOBILE END-TO-END AUTOMATION REPORT"
        self.ws["A1"].font = self.title_font
        self.ws["A1"].fill = self.header_fill
        self.ws["A1"].alignment = Alignment(horizontal="center", vertical="center")
        self.ws.row_dimensions[1].height = 42
        
        # 2. Setup Summary Cards (Date, OS, Run Count, Pass/Fail, Success Rate, Duration)
        summary_labels = [
            ("Date & Time", datetime.now().strftime("%Y-%m-%d %H:%M:%S")),
            ("Platform", "Android (UiAutomator2)"),
            ("Total Test Steps", summary.get("total", len(test_results))),
            ("Passed", summary.get("passed", 0)),
            ("Failed", summary.get("failed", 0)),
            ("Pass Rate", f"{summary.get('pass_rate', 0.0):.1f}%"),
            ("Total Duration", f"{summary.get('duration', 0.0):.2f}s"),
            ("Run Status", "PASSED" if summary.get("failed", 0) == 0 else "FAILURES DETECTED")
        ]
        
        self.ws.row_dimensions[3].height = 20
        self.ws.row_dimensions[4].height = 22
        
        # Populate Summary Block
        for idx, (label, val) in enumerate(summary_labels):
            col_idx = idx + 1
            # Label Row
            lbl_cell = self.ws.cell(row=3, column=col_idx, value=label)
            lbl_cell.font = self.bold_font
            lbl_cell.fill = self.sub_header_fill
            lbl_cell.alignment = Alignment(horizontal="center", vertical="center")
            lbl_cell.border = self.thin_border
            
            # Value Row
            val_cell = self.ws.cell(row=4, column=col_idx, value=val)
            val_cell.font = self.regular_font
            val_cell.alignment = Alignment(horizontal="center", vertical="center")
            val_cell.border = self.thin_border
            
            # Color coding for Overall Status Card
            if label == "Run Status":
                if val == "PASSED":
                    val_cell.fill = self.pass_fill
                    val_cell.font = self.pass_font
                else:
                    val_cell.fill = self.fail_fill
                    val_cell.font = self.fail_font
                    
        # 3. Main Data Table Headers
        headers = [
            "S.No", "Test Case Name", "Target Screen / Flow", 
            "Step Description", "Status", "Duration (s)", 
            "Failure Analysis / Error Msg", "Screenshot (Link)"
        ]
        
        start_row = 6
        self.ws.row_dimensions[start_row].height = 26
        for col_idx, header_text in enumerate(headers, start=1):
            cell = self.ws.cell(row=start_row, column=col_idx, value=header_text)
            cell.font = self.header_font
            cell.fill = self.header_fill
            cell.alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
            cell.border = self.thin_border
            
        # 4. Populate Rows from test_results
        current_row = start_row + 1
        for idx, test in enumerate(test_results, start=1):
            self.ws.row_dimensions[current_row].height = 24
            
            # Serial Number
            c_sno = self.ws.cell(row=current_row, column=1, value=idx)
            c_sno.alignment = Alignment(horizontal="center", vertical="center")
            
            # Test Case Name
            c_name = self.ws.cell(row=current_row, column=2, value=test.get("name", ""))
            
            # Target Screen / Flow
            c_screen = self.ws.cell(row=current_row, column=3, value=test.get("screen", ""))
            
            # Step Description
            c_step = self.ws.cell(row=current_row, column=4, value=test.get("step", ""))
            
            # Status
            status = test.get("status", "PASS").upper()
            c_status = self.ws.cell(row=current_row, column=5, value=status)
            c_status.alignment = Alignment(horizontal="center", vertical="center")
            if status == "PASS":
                c_status.fill = self.pass_fill
                c_status.font = self.pass_font
            else:
                c_status.fill = self.fail_fill
                c_status.font = self.fail_font
                
            # Duration (s)
            c_duration = self.ws.cell(row=current_row, column=6, value=test.get("duration", 0.0))
            c_duration.alignment = Alignment(horizontal="right", vertical="center")
            c_duration.number_format = "0.00"
            
            # Failure Analysis
            c_error = self.ws.cell(row=current_row, column=7, value=test.get("error", ""))
            
            # Screenshot hyperlink
            c_screenshot = self.ws.cell(row=current_row, column=8, value="")
            ss_path = test.get("screenshot", "")
            if ss_path:
                c_screenshot.value = "View Screenshot"
                c_screenshot.hyperlink = ss_path
                c_screenshot.font = Font(name="Segoe UI", size=10, color="0563C1", underline="single")
                c_screenshot.alignment = Alignment(horizontal="center", vertical="center")
            else:
                c_screenshot.value = "N/A"
                c_screenshot.alignment = Alignment(horizontal="center", vertical="center")
                
            # Apply base styling, borders and Zebra rows
            for col_idx in range(1, 9):
                cell = self.ws.cell(row=current_row, column=col_idx)
                cell.border = self.thin_border
                
                # Zebra shading for odd rows (except status cells which have their own green/red fills)
                if idx % 2 != 0 and col_idx != 5:
                    cell.fill = self.zebra_fill
                    
                # Standard alignments for text blocks
                if col_idx in [2, 3, 4, 7]:
                    cell.alignment = Alignment(horizontal="left", vertical="center", wrap_text=True)
                elif col_idx in [1, 5, 8]:
                    cell.alignment = Alignment(horizontal="center", vertical="center")
                    
            current_row += 1
            
        # 5. Dynamically Autostretch columns
        for col in self.ws.columns:
            max_len = 0
            col_letter = get_column_letter(col[0].column)
            # Find max content length in column (skipping header title row)
            for cell in col:
                if cell.row == 1:
                    continue
                if cell.row in [3, 4] and cell.column > 4: # Do not stretch columns based on summary block values
                    continue
                val_str = str(cell.value or '')
                if cell.hyperlink:
                    val_str = "View Screenshot"
                if len(val_str) > max_len:
                    max_len = len(val_str)
            self.ws.column_dimensions[col_letter].width = max(max_len + 3, 11)
            
        # Override specific columns to look premium
        self.ws.column_dimensions["A"].width = 6   # S.No
        self.ws.column_dimensions["B"].width = 22  # Test Case Name
        self.ws.column_dimensions["C"].width = 20  # Target Screen
        self.ws.column_dimensions["D"].width = 35  # Description
        self.ws.column_dimensions["E"].width = 11  # Status
        self.ws.column_dimensions["F"].width = 13  # Duration
        self.ws.column_dimensions["G"].width = 45  # Failure Analysis
        self.ws.column_dimensions["H"].width = 18  # Screenshot Link
        
        # Save Report
        self.wb.save(self.filename)
        return self.filename
