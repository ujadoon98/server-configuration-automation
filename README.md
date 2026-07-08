# Server Setup Automation

Robot Framework automation for configuring servers from an Excel spreadsheet on the BotsDNA server setup page.

## What This Project Does

This project checks for `input.xlsx`, downloads it if it is missing, reads server configuration rows from the spreadsheet, opens the server setup page, fills the form, selects applications, creates the server, and logs the generated server details.

The automation handles:

- Reading Excel data with a custom Python library
- Downloading the Excel input file when it is not already present
- Selecting operating system, RAM/server type, HDD size, and applications
- Skipping rows with missing HDD values
- Capturing and logging the server details after creation
- Generating Robot Framework reports

## Project Structure

```text
.
|-- ExcelReader.py        # Custom Python library for reading Excel data
|-- keywords.robot        # Reusable Robot Framework keywords
|-- server_setup.robot    # Main Robot Framework task file
|-- input.xlsx            # Excel input file with server configurations
|-- log.html              # Robot Framework execution log
|-- report.html           # Robot Framework execution report
`-- output.xml            # Robot Framework raw execution output
```

## Excel Input Format

The Excel file should contain a header row. The automation expects these columns:

```text
OS
RAM
HDD
Applications
```

Example:

| OS | RAM | HDD | Applications |
| --- | --- | --- | --- |
| Windows | 4GB | 100GB | Chrome,Firefox,Postman |
| Linux | 8GB | 250GB | Docker\|Git |

Applications can be separated with commas or pipes, depending on the current keyword logic.

## Requirements

- Python 3.x
- Robot Framework
- Autosphere Browser library
- openpyxl
- Google Chrome

Install Python dependencies:

```bash
pip install robotframework openpyxl
```

Install any Autosphere dependencies required by your environment before running the browser automation.

## How To Run

From the project folder, run:

```bash
robot server_setup.robot
```

The automation will:

1. Check whether `input.xlsx` exists
2. Download `input.xlsx` from `https://botsdna.com/server/input.xlsx` if missing
3. Read rows from `input.xlsx`
4. Open `https://botsdna.com/server/`
5. Process each server configuration row
6. Create the server
7. Log the resulting server details

## Output Files

After execution, Robot Framework generates:

- `report.html` for a summary report
- `log.html` for detailed step-by-step logs
- `output.xml` for raw execution data

Open `log.html` in a browser to debug selected values, skipped rows, application selection, and captured server details.

## Main Files

### `server_setup.robot`

The main task file. It loops through the Excel rows and calls the reusable keywords for each server setup.

### `keywords.robot`

Contains browser automation keywords such as:

- `Open Server Setup Page`
- `Select Operating System`
- `Select Server Type`
- `Select HDD Size`
- `Select Applications`
- `Create Server`

### `ExcelReader.py`

Custom Robot Framework library that downloads `input.xlsx` when missing, reads it using `openpyxl`, and returns each row as a dictionary.

## Notes

- Rows with an empty `HDD` value are skipped.
- Make sure the values in Excel match the visible options on the web page.
- If an application is not selected, check the console logs for the exact value read from Excel.
- Generated report files can be excluded from Git if you only want to publish the source files.
