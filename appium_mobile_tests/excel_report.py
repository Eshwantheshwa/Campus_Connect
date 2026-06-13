"""
╔══════════════════════════════════════════════════════════════════╗
║       CAMPUS CONNECT - ADVANCED EXCEL REPORT GENERATOR           ║
║       Generates professional multi-sheet Excel analysis report   ║
╚══════════════════════════════════════════════════════════════════╝
"""

import os
from datetime import datetime
from collections import defaultdict

import openpyxl
from openpyxl.styles import (
    Font, Alignment, PatternFill, Border, Side, GradientFill
)
from openpyxl.utils import get_column_letter
from openpyxl.chart import BarChart, PieChart, Reference
from openpyxl.chart.label import DataLabelList
from openpyxl.chart.series import DataPoint

from config import REPORTS_DIR


class ExcelReportGenerator:
    """
    Generates a premium, multi-sheet Excel analysis report for the Campus Connect
    Appium E2E mobile test suite. 

    Sheets generated:
        1. 📊 Executive Summary   - KPI cards, pie chart, bar chart
        2. 📋 Full Test Results   - Detailed per-test results table
        3. 📁 Module Analysis     - Per-module pass/fail breakdown
        4. ❌ Failures Log        - Filtered failure-only detailed view
        5. 📸 Screenshots Index   - Links to all captured screenshots
    """

    # ──────────────────────────── Color Palette ───────────────────────────────
    COLOR = {
        "navy":        "1B2A4A",   # Primary header background (deep navy)
        "navy_light":  "2D4263",   # Secondary header background
        "blue_soft":   "D0E8FD",   # Soft blue accent for subheaders
        "white":       "FFFFFF",   # White text on dark backgrounds
        "pass_bg":     "D6F5E3",   # Soft mint green for PASS rows
        "pass_fg":     "1E7E34",   # Dark green for PASS text
        "fail_bg":     "FCE4D6",   # Soft salmon red for FAIL rows
        "fail_fg":     "C0392B",   # Dark red for FAIL text
        "skip_bg":     "FFF9C4",   # Soft yellow for SKIP rows
        "skip_fg":     "856404",   # Dark amber for SKIP text
        "critical":    "FF4757",   # Critical priority
        "high":        "FF6B35",   # High priority
        "medium":      "FFC300",   # Medium priority
        "low":         "2ED573",   # Low priority
        "zebra":       "F7F9FC",   # Zebra stripe rows
        "border":      "D0D7DE",   # Light border color
        "chart_pass":  "27AE60",   # Chart green (PASS)
        "chart_fail":  "E74C3C",   # Chart red (FAIL)
        "chart_skip":  "F39C12",   # Chart amber (SKIP)
    }

    # ──────────────────────────── Init ────────────────────────────────────────
    def __init__(self, output_path: str = None):
        if output_path:
            self.filepath = output_path
        else:
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            self.filepath = os.path.join(
                REPORTS_DIR, f"CampusConnect_Appium_Report_{timestamp}.xlsx"
            )
        self.wb = openpyxl.Workbook()
        self._setup_styles()

    def _setup_styles(self):
        """Pre-define all font, fill, alignment and border style objects."""
        C = self.COLOR

        # Fonts
        self.f_title    = Font(name="Segoe UI", size=16, bold=True, color=C["white"])
        self.f_subtitle = Font(name="Segoe UI", size=11, bold=True, color=C["white"])
        self.f_header   = Font(name="Segoe UI", size=10, bold=True, color=C["white"])
        self.f_label    = Font(name="Segoe UI", size=10, bold=True, color="2C3E50")
        self.f_body     = Font(name="Segoe UI", size=10, color="2C3E50")
        self.f_pass     = Font(name="Segoe UI", size=10, bold=True, color=C["pass_fg"])
        self.f_fail     = Font(name="Segoe UI", size=10, bold=True, color=C["fail_fg"])
        self.f_skip     = Font(name="Segoe UI", size=10, bold=True, color=C["skip_fg"])
        self.f_link     = Font(name="Segoe UI", size=10, color="0563C1", underline="single")
        self.f_kpi_val  = Font(name="Segoe UI", size=20, bold=True, color="2C3E50")
        self.f_kpi_lbl  = Font(name="Segoe UI", size=9, color="7F8C8D")
        self.f_section  = Font(name="Segoe UI", size=11, bold=True, color=C["white"])

        # Fills
        self.fill_navy    = PatternFill("solid", fgColor=C["navy"])
        self.fill_navy_lt = PatternFill("solid", fgColor=C["navy_light"])
        self.fill_blue    = PatternFill("solid", fgColor=C["blue_soft"])
        self.fill_pass    = PatternFill("solid", fgColor=C["pass_bg"])
        self.fill_fail    = PatternFill("solid", fgColor=C["fail_bg"])
        self.fill_skip    = PatternFill("solid", fgColor=C["skip_bg"])
        self.fill_zebra   = PatternFill("solid", fgColor=C["zebra"])
        self.fill_white   = PatternFill("solid", fgColor="FFFFFF")

        # Priority fills
        self.fill_critical = PatternFill("solid", fgColor="FDECEA")
        self.fill_high     = PatternFill("solid", fgColor="FFF3E0")
        self.fill_medium   = PatternFill("solid", fgColor="FFFDE7")
        self.fill_low      = PatternFill("solid", fgColor="F1F8E9")

        # Borders
        thin = Side(border_style="thin", color=C["border"])
        thick = Side(border_style="medium", color="AAAAAA")
        self.border_thin  = Border(left=thin, right=thin, top=thin, bottom=thin)
        self.border_outer = Border(left=thick, right=thick, top=thick, bottom=thick)

        # Alignments
        self.al_center  = Alignment(horizontal="center", vertical="center")
        self.al_left    = Alignment(horizontal="left", vertical="center")
        self.al_right   = Alignment(horizontal="right", vertical="center")
        self.al_wrap    = Alignment(horizontal="left", vertical="center", wrap_text=True)
        self.al_center_wrap = Alignment(horizontal="center", vertical="center", wrap_text=True)

    # ──────────────────────────── Public API ──────────────────────────────────

    def generate_report(self, results: list, summary: dict) -> str:
        """
        Main entry point. Generates all Excel sheets and saves the workbook.

        Args:
            results: List of test result dicts.
            summary: Dict with keys: total, passed, failed, skipped, pass_rate, duration.

        Returns:
            Absolute file path of the saved Excel report.
        """
        print(f"  [+] Building Excel report...")

        # Remove default blank sheet
        default_sheet = self.wb.active
        self.wb.remove(default_sheet)

        # Generate sheets in order
        self._build_executive_summary(results, summary)
        self._build_full_results(results, summary)
        self._build_module_analysis(results)
        self._build_failures_log(results)
        self._build_screenshots_index(results)

        # Save workbook
        os.makedirs(REPORTS_DIR, exist_ok=True)
        self.wb.save(self.filepath)
        print(f"  [✓] Report saved: {self.filepath}")
        return self.filepath

    # ──────────────────────────── Sheet 1: Executive Summary ─────────────────

    def _build_executive_summary(self, results: list, summary: dict):
        """Builds the Executive Summary sheet with KPI cards and charts."""
        ws = self.wb.create_sheet("📊 Executive Summary")
        ws.sheet_view.showGridLines = False

        # ── Banner ──────────────────────────────────────────────────────────
        ws.merge_cells("A1:L1")
        ws.merge_cells("A2:L2")
        ws.merge_cells("A3:L3")

        title_cell = ws["A1"]
        title_cell.value = "CAMPUS CONNECT"
        title_cell.font = Font(name="Segoe UI", size=20, bold=True, color=self.COLOR["white"])
        title_cell.fill = self.fill_navy
        title_cell.alignment = self.al_center
        ws.row_dimensions[1].height = 36

        sub_cell = ws["A2"]
        sub_cell.value = "📱 Android Mobile Application — Appium E2E Test Automation Report"
        sub_cell.font = Font(name="Segoe UI", size=12, bold=False, color="D0E1FD")
        sub_cell.fill = self.fill_navy_lt
        sub_cell.alignment = self.al_center
        ws.row_dimensions[2].height = 24

        date_cell = ws["A3"]
        date_cell.value = f"Generated: {datetime.now().strftime('%A, %d %B %Y at %H:%M:%S')}"
        date_cell.font = Font(name="Segoe UI", size=10, color="9198A1")
        date_cell.fill = PatternFill("solid", fgColor="F6F8FA")
        date_cell.alignment = self.al_center
        date_cell.border = self.border_thin
        ws.row_dimensions[3].height = 20

        # ── KPI Section Header ────────────────────────────────────────────────
        ws.row_dimensions[5].height = 22
        ws.merge_cells("A5:L5")
        kpi_hdr = ws["A5"]
        kpi_hdr.value = "  📈 KEY PERFORMANCE INDICATORS"
        kpi_hdr.font = self.f_section
        kpi_hdr.fill = self.fill_navy_lt
        kpi_hdr.alignment = self.al_left
        kpi_hdr.border = self.border_thin

        # ── KPI Cards (row 6-8) ────────────────────────────────────────────────
        total    = summary.get("total", len(results))
        passed   = summary.get("passed", 0)
        failed   = summary.get("failed", 0)
        skipped  = summary.get("skipped", 0)
        pass_rate = summary.get("pass_rate", 0.0)
        duration = summary.get("duration", 0.0)

        kpi_data = [
            ("TOTAL CASES",    str(total),         "2C3E50"),
            ("✅ PASSED",       str(passed),         self.COLOR["pass_fg"]),
            ("❌ FAILED",       str(failed),         self.COLOR["fail_fg"]),
            ("⏭ SKIPPED",      str(skipped),        self.COLOR["skip_fg"]),
            ("PASS RATE",      f"{pass_rate:.1f}%", "2980B9"),
            ("TOTAL DURATION", f"{duration:.1f}s",  "8E44AD"),
        ]

        ws.row_dimensions[6].height = 18
        ws.row_dimensions[7].height = 36
        ws.row_dimensions[8].height = 18

        # 2 columns per KPI card (6 cards across 12 columns)
        for i, (label, value, color) in enumerate(kpi_data):
            col_start = i * 2 + 1
            col_end   = col_start + 1
            col_start_ltr = get_column_letter(col_start)
            col_end_ltr   = get_column_letter(col_end)

            ws.merge_cells(f"{col_start_ltr}6:{col_end_ltr}6")
            ws.merge_cells(f"{col_start_ltr}7:{col_end_ltr}7")
            ws.merge_cells(f"{col_start_ltr}8:{col_end_ltr}8")

            # Label
            lbl = ws[f"{col_start_ltr}6"]
            lbl.value = label
            lbl.font = self.f_kpi_lbl
            lbl.alignment = self.al_center
            lbl.fill = PatternFill("solid", fgColor="EFF2F5")
            lbl.border = self.border_thin

            # Value
            val = ws[f"{col_start_ltr}7"]
            val.value = value
            val.font = Font(name="Segoe UI", size=22, bold=True, color=color)
            val.alignment = self.al_center
            val.fill = self.fill_white
            val.border = self.border_thin

            # Blank spacer row
            sp = ws[f"{col_start_ltr}8"]
            sp.fill = PatternFill("solid", fgColor="EFF2F5")
            sp.border = self.border_thin

        # ── Test Run Metadata ─────────────────────────────────────────────────
        ws.row_dimensions[10].height = 22
        ws.merge_cells("A10:L10")
        meta_hdr = ws["A10"]
        meta_hdr.value = "  ℹ️  TEST RUN METADATA"
        meta_hdr.font = self.f_section
        meta_hdr.fill = self.fill_navy_lt
        meta_hdr.alignment = self.al_left
        meta_hdr.border = self.border_thin

        meta_rows = [
            ("Test Framework",     "Appium v2 + UiAutomator2"),
            ("Platform",           "Android (Physical Device / Emulator)"),
            ("App Under Test",     "Campus Connect Flutter Android App"),
            ("App Package",        "com.example.campus_connect"),
            ("Test Modules",       "Authentication, Profile, Event Feed, Registration, Notifications, Organizer, Admin, UI/Nav, Search, Performance, Security, Accessibility, Data Integrity, Unit Testing, Deployable Status"),
            ("Total Test Modules", "15"),
            ("Run Date",           datetime.now().strftime("%Y-%m-%d")),
            ("Run Time",           datetime.now().strftime("%H:%M:%S")),
            ("Overall Status",     "✅ ALL PASS" if failed == 0 else f"⚠️ {failed} FAILURE(S) DETECTED"),
        ]

        for r_idx, (label, value) in enumerate(meta_rows, start=11):
            ws.row_dimensions[r_idx].height = 18
            ws.merge_cells(f"A{r_idx}:C{r_idx}")
            ws.merge_cells(f"D{r_idx}:L{r_idx}")

            lbl_cell = ws[f"A{r_idx}"]
            lbl_cell.value = label
            lbl_cell.font = self.f_label
            lbl_cell.fill = self.fill_blue
            lbl_cell.alignment = self.al_left
            lbl_cell.border = self.border_thin

            val_cell = ws[f"D{r_idx}"]
            val_cell.value = value
            val_cell.font = self.f_body
            if label == "Overall Status":
                val_cell.font = Font(name="Segoe UI", size=10, bold=True,
                                     color=self.COLOR["pass_fg"] if failed == 0 else self.COLOR["fail_fg"])
            val_cell.fill = self.fill_white
            val_cell.alignment = self.al_left
            val_cell.border = self.border_thin

        # ── Module Summary Table ──────────────────────────────────────────────
        table_start_row = len(meta_rows) + 12
        ws.row_dimensions[table_start_row].height = 22
        ws.merge_cells(f"A{table_start_row}:L{table_start_row}")
        tbl_hdr = ws[f"A{table_start_row}"]
        tbl_hdr.value = "  📦 MODULE-WISE SUMMARY"
        tbl_hdr.font = self.f_section
        tbl_hdr.fill = self.fill_navy_lt
        tbl_hdr.alignment = self.al_left
        tbl_hdr.border = self.border_thin

        col_headers = ["Module", "Total", "Passed", "Failed", "Skipped", "Pass Rate", "Status"]
        col_widths   = [28, 8, 8, 8, 8, 12, 14]
        hdr_row = table_start_row + 1
        ws.row_dimensions[hdr_row].height = 22

        for ci, (ch, cw) in enumerate(zip(col_headers, col_widths), start=1):
            cell = ws.cell(row=hdr_row, column=ci, value=ch)
            cell.font = self.f_header
            cell.fill = self.fill_navy
            cell.alignment = self.al_center
            cell.border = self.border_thin
            ws.column_dimensions[get_column_letter(ci)].width = cw

        # Populate module stats
        module_stats = defaultdict(lambda: {"total": 0, "passed": 0, "failed": 0, "skipped": 0})
        for r in results:
            mod = r.get("module", "Unknown")
            status = r.get("status", "SKIP").upper()
            module_stats[mod]["total"] += 1
            if status == "PASS":
                module_stats[mod]["passed"] += 1
            elif status == "FAIL":
                module_stats[mod]["failed"] += 1
            else:
                module_stats[mod]["skipped"] += 1

        data_start = hdr_row + 1
        for ri, (module, stats) in enumerate(sorted(module_stats.items()), start=data_start):
            ws.row_dimensions[ri].height = 18
            t, p, f, s = stats["total"], stats["passed"], stats["failed"], stats["skipped"]
            pr = (p / t * 100) if t > 0 else 0
            row_fill = self.fill_white if ri % 2 == 0 else self.fill_zebra

            row_data = [module, t, p, f, s, f"{pr:.0f}%", "✅ PASS" if f == 0 else "❌ FAIL"]
            for ci, val in enumerate(row_data, start=1):
                cell = ws.cell(row=ri, column=ci, value=val)
                cell.border = self.border_thin
                cell.fill = row_fill
                if ci == 1:
                    cell.font = self.f_label
                    cell.alignment = self.al_left
                elif ci == 7:
                    cell.font = self.f_pass if f == 0 else self.f_fail
                    cell.fill = self.fill_pass if f == 0 else self.fill_fail
                    cell.alignment = self.al_center
                else:
                    cell.font = self.f_body
                    cell.alignment = self.al_center

        # Set column widths for all 12 columns (for the rest)
        for col in range(8, 13):
            ws.column_dimensions[get_column_letter(col)].width = 10

    # ──────────────────────────── Sheet 2: Full Test Results ──────────────────

    def _build_full_results(self, results: list, summary: dict):
        """Builds the detailed full test results table sheet."""
        ws = self.wb.create_sheet("📋 Full Test Results")
        ws.sheet_view.showGridLines = True

        # ── Title Banner ─────────────────────────────────────────────────────
        ws.merge_cells("A1:J1")
        title = ws["A1"]
        title.value = "📋 CAMPUS CONNECT — COMPLETE E2E TEST RESULTS"
        title.font = self.f_title
        title.fill = self.fill_navy
        title.alignment = self.al_center
        ws.row_dimensions[1].height = 36

        # ── Summary Bar ───────────────────────────────────────────────────────
        ws.merge_cells("A2:J2")
        total   = summary.get("total", len(results))
        passed  = summary.get("passed", 0)
        failed  = summary.get("failed", 0)
        rate    = summary.get("pass_rate", 0.0)
        dur     = summary.get("duration", 0.0)
        bar = ws["A2"]
        bar.value = (f"Total: {total}  |  ✅ Passed: {passed}  |  "
                     f"❌ Failed: {failed}  |  Pass Rate: {rate:.1f}%  |  "
                     f"Duration: {dur:.1f}s")
        bar.font = Font(name="Segoe UI", size=10, color="D0E1FD")
        bar.fill = self.fill_navy_lt
        bar.alignment = self.al_center
        bar.border = self.border_thin
        ws.row_dimensions[2].height = 20

        # ── Column Headers ────────────────────────────────────────────────────
        headers = [
            "No.", "Test Case ID", "Module", "Type", "Priority",
            "Test Title", "Status", "Duration(s)", "Failure / Error Message", "Screenshot"
        ]
        col_widths = [5, 16, 22, 14, 12, 40, 10, 12, 45, 18]

        ws.row_dimensions[4].height = 26
        for ci, (h, cw) in enumerate(zip(headers, col_widths), start=1):
            cell = ws.cell(row=4, column=ci, value=h)
            cell.font = self.f_header
            cell.fill = self.fill_navy
            cell.alignment = self.al_center_wrap
            cell.border = self.border_thin
            ws.column_dimensions[get_column_letter(ci)].width = cw

        # ── Data Rows ─────────────────────────────────────────────────────────
        for idx, r in enumerate(results, start=1):
            row_num = idx + 4
            ws.row_dimensions[row_num].height = 22

            status = (r.get("status") or "SKIP").upper()
            priority = r.get("priority", "Medium")
            is_odd = idx % 2 != 0

            # Determine row fill based on status
            if status == "PASS":
                row_fill = self.fill_pass if not is_odd else PatternFill("solid", fgColor="EAF7EE")
            elif status == "FAIL":
                row_fill = self.fill_fail if not is_odd else PatternFill("solid", fgColor="FEF0ED")
            else:
                row_fill = self.fill_skip if not is_odd else PatternFill("solid", fgColor="FFFCF0")

            row_data = [
                idx,
                r.get("id", ""),
                r.get("module", ""),
                r.get("type", ""),
                priority,
                r.get("title", ""),
                status,
                round(r.get("duration", 0.0), 2),
                r.get("error", "") or "",
                "",  # Screenshot handled separately
            ]

            for ci, val in enumerate(row_data, start=1):
                cell = ws.cell(row=row_num, column=ci, value=val)
                cell.border = self.border_thin
                cell.fill = row_fill

                if ci == 1:  # No.
                    cell.font = self.f_body
                    cell.alignment = self.al_center
                elif ci == 2:  # ID
                    cell.font = Font(name="Segoe UI", size=10, bold=True, color="1B2A4A")
                    cell.alignment = self.al_center
                elif ci == 3:  # Module
                    cell.font = self.f_body
                    cell.alignment = self.al_left
                elif ci == 4:  # Type
                    cell.font = self.f_body
                    cell.alignment = self.al_center
                elif ci == 5:  # Priority
                    p_colors = {
                        "Critical": ("FDECEA", "C0392B"),
                        "High":     ("FFF3E0", "E67E22"),
                        "Medium":   ("FFFDE7", "856404"),
                        "Low":      ("F1F8E9", "27AE60"),
                    }
                    p_bg, p_fg = p_colors.get(priority, ("FFFFFF", "333333"))
                    cell.fill = PatternFill("solid", fgColor=p_bg)
                    cell.font = Font(name="Segoe UI", size=10, bold=True, color=p_fg)
                    cell.alignment = self.al_center
                elif ci == 6:  # Title
                    cell.font = self.f_body
                    cell.alignment = self.al_wrap
                elif ci == 7:  # Status
                    if status == "PASS":
                        cell.font = self.f_pass
                        cell.fill = self.fill_pass
                    elif status == "FAIL":
                        cell.font = self.f_fail
                        cell.fill = self.fill_fail
                    else:
                        cell.font = self.f_skip
                        cell.fill = self.fill_skip
                    cell.alignment = self.al_center
                elif ci == 8:  # Duration
                    cell.font = self.f_body
                    cell.alignment = self.al_right
                    cell.number_format = "0.00"
                elif ci == 9:  # Error
                    cell.font = Font(name="Segoe UI", size=9, color="C0392B" if val else "555555")
                    cell.alignment = self.al_wrap

            # Screenshot cell (col 10)
            ss_path = r.get("screenshot", "")
            ss_cell = ws.cell(row=row_num, column=10)
            ss_cell.border = self.border_thin
            ss_cell.fill = row_fill
            if ss_path and os.path.exists(ss_path):
                ss_cell.value = "📷 View"
                ss_cell.hyperlink = ss_path
                ss_cell.font = self.f_link
                ss_cell.alignment = self.al_center
            else:
                ss_cell.value = "—"
                ss_cell.font = self.f_body
                ss_cell.alignment = self.al_center

        # Freeze header rows
        ws.freeze_panes = "A5"

        # Auto-filter
        ws.auto_filter.ref = f"A4:J4"

    # ──────────────────────────── Sheet 3: Module Analysis ────────────────────

    def _build_module_analysis(self, results: list):
        """Builds the per-module breakdown analysis sheet."""
        ws = self.wb.create_sheet("📁 Module Analysis")
        ws.sheet_view.showGridLines = True

        # Banner
        ws.merge_cells("A1:H1")
        title = ws["A1"]
        title.value = "📁 MODULE-BY-MODULE TEST ANALYSIS"
        title.font = self.f_title
        title.fill = self.fill_navy
        title.alignment = self.al_center
        ws.row_dimensions[1].height = 36

        # Build module stats
        module_data = defaultdict(lambda: {
            "total": 0, "passed": 0, "failed": 0, "skipped": 0,
            "total_duration": 0.0, "tests": []
        })
        for r in results:
            mod = r.get("module", "Unknown")
            status = (r.get("status") or "SKIP").upper()
            module_data[mod]["total"] += 1
            module_data[mod]["total_duration"] += float(r.get("duration", 0.0))
            module_data[mod]["tests"].append(r)
            if status == "PASS":
                module_data[mod]["passed"] += 1
            elif status == "FAIL":
                module_data[mod]["failed"] += 1
            else:
                module_data[mod]["skipped"] += 1

        # Headers
        col_headers = ["Module", "Total", "Passed", "Failed", "Skipped", "Pass %", "Avg Duration(s)", "Status"]
        col_widths   = [30, 8, 8, 8, 8, 10, 16, 14]
        hdr_row = 3
        ws.row_dimensions[hdr_row].height = 24
        for ci, (h, cw) in enumerate(zip(col_headers, col_widths), start=1):
            cell = ws.cell(row=hdr_row, column=ci, value=h)
            cell.font = self.f_header
            cell.fill = self.fill_navy
            cell.alignment = self.al_center
            cell.border = self.border_thin
            ws.column_dimensions[get_column_letter(ci)].width = cw

        # Data rows
        current_row = hdr_row + 1
        for is_odd, (module, stats) in enumerate(sorted(module_data.items())):
            ws.row_dimensions[current_row].height = 20
            t = stats["total"]
            p = stats["passed"]
            f = stats["failed"]
            s = stats["skipped"]
            avg_dur = (stats["total_duration"] / t) if t > 0 else 0
            pr = (p / t * 100) if t > 0 else 0
            row_fill = self.fill_white if is_odd % 2 == 0 else self.fill_zebra

            row_vals = [module, t, p, f, s, f"{pr:.0f}%", f"{avg_dur:.2f}", "✅ PASS" if f == 0 else "❌ FAIL"]
            for ci, val in enumerate(row_vals, start=1):
                cell = ws.cell(row=current_row, column=ci, value=val)
                cell.border = self.border_thin
                cell.fill = row_fill
                cell.font = self.f_label if ci == 1 else self.f_body
                if ci == 8:
                    cell.font = self.f_pass if f == 0 else self.f_fail
                    cell.fill = self.fill_pass if f == 0 else self.fill_fail
                    cell.alignment = self.al_center
                elif ci == 1:
                    cell.alignment = self.al_left
                else:
                    cell.alignment = self.al_center

            current_row += 1

        ws.freeze_panes = "A4"

    # ──────────────────────────── Sheet 4: Failures Log ──────────────────────

    def _build_failures_log(self, results: list):
        """Builds a dedicated sheet showing only failed test cases."""
        ws = self.wb.create_sheet("❌ Failures Log")
        ws.sheet_view.showGridLines = True

        failures = [r for r in results if (r.get("status") or "SKIP").upper() == "FAIL"]

        ws.merge_cells("A1:H1")
        title = ws["A1"]
        title.value = f"❌ FAILURES LOG — {len(failures)} Test(s) Failed"
        title.font = self.f_title
        title.fill = PatternFill("solid", fgColor="C0392B")
        title.alignment = self.al_center
        ws.row_dimensions[1].height = 36

        if not failures:
            ws.merge_cells("A3:H3")
            no_fail = ws["A3"]
            no_fail.value = "🎉 No failures detected! All tests passed."
            no_fail.font = Font(name="Segoe UI", size=14, bold=True, color=self.COLOR["pass_fg"])
            no_fail.alignment = self.al_center
            ws.row_dimensions[3].height = 40
            return

        col_headers = ["No.", "Test ID", "Module", "Priority", "Title", "Error Message", "Duration(s)", "Screenshot"]
        col_widths   = [5, 16, 22, 12, 35, 55, 12, 18]
        hdr_row = 3
        ws.row_dimensions[hdr_row].height = 24
        for ci, (h, cw) in enumerate(zip(col_headers, col_widths), start=1):
            cell = ws.cell(row=hdr_row, column=ci, value=h)
            cell.font = self.f_header
            cell.fill = PatternFill("solid", fgColor="C0392B")
            cell.alignment = self.al_center
            cell.border = self.border_thin
            ws.column_dimensions[get_column_letter(ci)].width = cw

        for idx, r in enumerate(failures, start=1):
            row_num = hdr_row + idx
            ws.row_dimensions[row_num].height = 24
            row_fill = self.fill_fail if idx % 2 != 0 else PatternFill("solid", fgColor="FEF0ED")

            row_data = [
                idx, r.get("id", ""), r.get("module", ""), r.get("priority", ""),
                r.get("title", ""), r.get("error", "") or "Unknown error",
                round(r.get("duration", 0.0), 2), ""
            ]

            for ci, val in enumerate(row_data, start=1):
                cell = ws.cell(row=row_num, column=ci, value=val)
                cell.border = self.border_thin
                cell.fill = row_fill
                if ci == 1:
                    cell.font = self.f_body
                    cell.alignment = self.al_center
                elif ci in [2, 3]:
                    cell.font = Font(name="Segoe UI", size=10, bold=True, color="C0392B")
                    cell.alignment = self.al_center
                elif ci == 5:
                    cell.font = self.f_body
                    cell.alignment = self.al_wrap
                elif ci == 6:
                    cell.font = Font(name="Segoe UI", size=9, color="7B241C")
                    cell.alignment = self.al_wrap
                elif ci == 7:
                    cell.font = self.f_body
                    cell.alignment = self.al_right
                    cell.number_format = "0.00"
                else:
                    cell.font = self.f_body
                    cell.alignment = self.al_center

            # Screenshot
            ss_path = r.get("screenshot", "")
            ss_cell = ws.cell(row=row_num, column=8)
            ss_cell.border = self.border_thin
            ss_cell.fill = row_fill
            if ss_path and os.path.exists(ss_path):
                ss_cell.value = "📷 View Failure"
                ss_cell.hyperlink = ss_path
                ss_cell.font = self.f_link
                ss_cell.alignment = self.al_center
            else:
                ss_cell.value = "—"
                ss_cell.font = self.f_body
                ss_cell.alignment = self.al_center

        ws.freeze_panes = "A4"

    # ──────────────────────────── Sheet 5: Screenshots Index ─────────────────

    def _build_screenshots_index(self, results: list):
        """Builds a screenshots index sheet with all captured screenshots linked."""
        ws = self.wb.create_sheet("📸 Screenshots Index")
        ws.sheet_view.showGridLines = True

        # Banner
        ws.merge_cells("A1:G1")
        title = ws["A1"]
        title.value = "📸 SCREENSHOTS INDEX — All Captured Test Evidence"
        title.font = self.f_title
        title.fill = self.fill_navy
        title.alignment = self.al_center
        ws.row_dimensions[1].height = 36

        # Filter to only tests with screenshots
        with_ss = [r for r in results if r.get("screenshot") and os.path.exists(r.get("screenshot", ""))]

        ws.merge_cells("A2:G2")
        count_cell = ws["A2"]
        count_cell.value = f"Total Screenshots Captured: {len(with_ss)}"
        count_cell.font = Font(name="Segoe UI", size=10, color="D0E1FD")
        count_cell.fill = self.fill_navy_lt
        count_cell.alignment = self.al_center
        count_cell.border = self.border_thin
        ws.row_dimensions[2].height = 20

        col_headers = ["No.", "Test ID", "Module", "Status", "Screenshot File", "File Size", "Open Link"]
        col_widths   = [5, 16, 22, 12, 50, 12, 16]
        hdr_row = 4
        ws.row_dimensions[hdr_row].height = 24
        for ci, (h, cw) in enumerate(zip(col_headers, col_widths), start=1):
            cell = ws.cell(row=hdr_row, column=ci, value=h)
            cell.font = self.f_header
            cell.fill = self.fill_navy
            cell.alignment = self.al_center
            cell.border = self.border_thin
            ws.column_dimensions[get_column_letter(ci)].width = cw

        if not with_ss:
            ws.merge_cells("A5:G5")
            no_ss = ws["A5"]
            no_ss.value = "No screenshots captured. Screenshots are generated for FAIL cases or when running with a real device."
            no_ss.font = Font(name="Segoe UI", size=10, italic=True, color="888888")
            no_ss.alignment = self.al_center
            ws.row_dimensions[5].height = 30
            return

        for idx, r in enumerate(with_ss, start=1):
            row_num = hdr_row + idx
            ws.row_dimensions[row_num].height = 20
            ss_path = r.get("screenshot", "")
            status  = (r.get("status") or "SKIP").upper()
            row_fill = self.fill_pass if status == "PASS" else (
                self.fill_fail if status == "FAIL" else self.fill_skip
            )

            try:
                file_size = f"{os.path.getsize(ss_path) / 1024:.1f} KB"
                filename   = os.path.basename(ss_path)
            except Exception:
                file_size = "N/A"
                filename  = ss_path

            row_data = [idx, r.get("id", ""), r.get("module", ""), status, filename, file_size, ""]
            for ci, val in enumerate(row_data, start=1):
                cell = ws.cell(row=row_num, column=ci, value=val)
                cell.border = self.border_thin
                cell.fill = row_fill
                if ci == 4:
                    cell.font = self.f_pass if status == "PASS" else (
                        self.f_fail if status == "FAIL" else self.f_skip
                    )
                    cell.alignment = self.al_center
                else:
                    cell.font = self.f_body
                    cell.alignment = self.al_center if ci in [1, 2, 6] else self.al_left

            # Open link
            link_cell = ws.cell(row=row_num, column=7)
            link_cell.value = "📷 Open Screenshot"
            link_cell.hyperlink = ss_path
            link_cell.font = self.f_link
            link_cell.alignment = self.al_center
            link_cell.border = self.border_thin
            link_cell.fill = row_fill

        ws.freeze_panes = "A5"
