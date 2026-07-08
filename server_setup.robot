*** Settings ***
Resource         keywords.robot


*** Variables ***
${EXCEL_FILE}    ${CURDIR}/input.xlsx
${EXCEL_URL}     https://botsdna.com/server/input.xlsx


*** Tasks ***
Configure Servers From Excel
    [Documentation]    Reads all rows from Excel and configures the page for each
    Ensure Excel File Exists    ${EXCEL_FILE}    ${EXCEL_URL}
    ${configs}=    Read Config From Excel    ${EXCEL_FILE}
    log to console    ${configs}
    Open Server Setup Page

    FOR    ${row}    IN    @{configs}
        Log    \n=== Processing Row: ${row} ===    console=True

        ${skip_row}=    Should Skip Row    ${row}
        IF    ${skip_row}
            Log    Skipping row with missing HDD value    console=True
            CONTINUE
        END

        Uncheck All Applications
        Select Operating System    ${row}[OS]
        select Server Type    ${row}[RAM]

        ${hdd_value}=    Set Variable    ${row}[HDD]
        ${hdd_xpath}=    Set Variable
        ...    //label[contains(normalize-space(),'${hdd_value}')]/preceding-sibling::input[1]
        ${hdd_exists}=    Run Keyword And Return Status
        ...    Wait Until Element Is Visible    xpath:${hdd_xpath}    timeout=5s
        IF    not ${hdd_exists}
            Log    HDD option not found on page: ${hdd_value}    console=True
            CONTINUE
        END

        Select HDD Size    ${hdd_value}
        Select Applications    ${row}[Applications]
        ${table_text}=    Create Server

        Log    Saved server details: ${table_text}    console=True
        Log    Row complete: HDD=${row}[HDD] | Apps=${row}[Applications]    console=True
    END
    close Server Setup Page
