import os
import urllib.request

import openpyxl

class ExcelReader:
    def download_excel_if_missing(self, file_path, download_url):
        if os.path.exists(file_path):
            return f"Excel file already exists: {file_path}"

        folder = os.path.dirname(os.path.abspath(file_path))
        if folder:
            os.makedirs(folder, exist_ok=True)

        urllib.request.urlretrieve(download_url, file_path)
        return f"Downloaded Excel file to: {file_path}"

    def should_skip_row(self, row_data):
        hdd_value = str(row_data.get("HDD", "")).strip()
        if not hdd_value:
            return True
        return False

    def read_server_configs(self, file_path, sheet_name="Sheet1"):
       
        wb = openpyxl.load_workbook(file_path, data_only=True)

        if sheet_name in wb.sheetnames:
            ws = wb[sheet_name]
        elif wb.sheetnames:
            ws = wb[wb.sheetnames[0]]
        else:
            wb.close()
            raise ValueError("Excel file has no worksheets.")

        headers = [cell.value for cell in ws[1]]
        configs = []

        for row in ws.iter_rows(min_row=2, values_only=True):
            if any(cell is not None for cell in row):
                config = {}
                for header, value in zip(headers, row):
                    config[header] = str(value).strip() if value is not None else ""
                configs.append(config)

        wb.close()
        return configs

    def get_column_values(self, file_path, column_name, sheet_name="ServerConfig"):
       
        configs = self.read_server_configs(file_path, sheet_name)
        return [row.get(column_name, "") for row in configs]
