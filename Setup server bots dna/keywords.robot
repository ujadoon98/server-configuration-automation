*** Settings ***
Library    Autosphere.Browser
Library    String
Library    Collections
Library    ExcelReader.py


*** Keywords ***
Ensure Excel File Exists
    [Documentation]    Downloads the Excel input file only when it is missing locally
    [Arguments]    ${file_path}    ${download_url}
    ${download_status}=    Download Excel If Missing    ${file_path}    ${download_url}
    Log    ${download_status}    console=True

Open Server Setup Page
    [Documentation]    Opens browser and navigates to the server setup page
    Open Browser    https://botsdna.com/server/    chrome
    Maximize Browser Window
    Wait Until Page Contains    Server Setup    timeout=10s

Select Operating System
    [Documentation]    Selects the operating system based on the provided value
    [Arguments]    ${OS}
    ${OS}=    Strip String    ${OS}
    ${xpath}=    Set Variable
    ...    //select[@id="os"]/option[contains(translate(normalize-space(.), ' ', ''), translate('${OS}', ' ', ''))]
    ${element_exists}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${xpath}    timeout=5s
    IF    not ${element_exists}
        Log    OS option not found on page: ${OS}    console=True
        Fail    OS option not found on page: ${OS}
    END
    Click Element                    xpath:${xpath}
    Log    Selected Operating System: ${OS}


Select Server Type
    [Documentation]    Selects the server type based on the provided value
    [Arguments]    ${RAM}
    ${RAM}=    Strip String    ${RAM}
    ${xpath}=    Set Variable
    ...    //select[@id="Ram"]/option[contains(translate(normalize-space(.), ' ', ''), translate('${RAM}', ' ', ''))]
    ${element_exists}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${xpath}    timeout=5s
    IF    not ${element_exists}
        Log    RAM option not found on page: ${RAM}    console=True
        Fail    RAM option not found on page: ${RAM}
    END
    Click Element                    xpath:${xpath}
    Log    Selected Server Type: ${RAM}

Select HDD Size
    [Documentation]    Clicks the radio button matching the given HDD size label
    [Arguments]    ${size}
    ${xpath}=    Set Variable
    ...    //label[contains(normalize-space(),'${size}')]/preceding-sibling::input[1]
    ${element_exists}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath:${xpath}    timeout=5s
    IF    not ${element_exists}
        Log    HDD option not found on page: ${size}    console=True
        Fail    HDD option not found on page: ${size}
    END
    Click Element                    xpath:${xpath}
    Log    Selected HDD Size: ${size}

Select Applications
    [Documentation]    Ticks each application checkbox from the provided value
    [Arguments]    ${apps}
    Log    Applications from Excel: ${apps}    console=True
    ${apps}=    Replace String    ${apps}    |    ,
    @{app_names}=    Split String    ${apps}    ,
    ${app_count}=    Get Length    ${app_names}
    Log    Application count after split: ${app_count}    console=True
    FOR    ${app}    IN    @{app_names}
        ${checkbox_xpath}=    Set Variable
        ...    //label[contains(normalize-space(.),'${app}')]/preceding-sibling::input[1]
        ${checkbox_count}=    Get Element Count    xpath:${checkbox_xpath}
        Log    ${checkbox_count}    console=True
        IF    ${checkbox_count} > 0
            Click Element    xpath:${checkbox_xpath}
            Log    Checked: ${app}
        ELSE
            Log    App not found: ${app}
        END
    END

Uncheck All Applications
     [Documentation]    Unchecks all application checkboxes before each run
     Reload Page
    # ${checkboxes}=    Get WebElements    xpath://input[@type='checkbox']
    # FOR    ${cb}    IN    @{checkboxes}
    #     ${checked}=    Run Keyword And Return Status
    #     ...    Checkbox Should Be Selected    ${cb}
    #     IF    ${checked}
    #         Click Element    ${cb}
    #     END
    # END

Create Server
    [Documentation]    Clicks Create Server and logs the details shown on the success page
    sleep   2s
    Click Element    //input[contains(@value, 'Create Server')]
    sleep    10s
    Wait Until Page Contains Element    xpath://table    timeout=10s

    ${heading}=    Get Text    xpath:(//h1|//h2|//h3)[1]
    Log    Success heading: ${heading}    console=True

    ${rows}=    Get WebElements    xpath://table//tr
    @{table_rows}=    Create List
    FOR    ${row}    IN    @{rows}
        ${row_text}=    Get Text    ${row}
        Log    Table row: ${row_text}    console=True
        Append To List    ${table_rows}    ${row_text}
    END

    ${table_text}=    Catenate    SEPARATOR=\n    @{table_rows}
    ${table_text}=    Strip String    ${table_text}
    IF    $table_text == ''
        ${table_text}=    Get Text    xpath://body
        ${table_text}=    Strip String    ${table_text}
    END
    Log    Server details table: ${table_rows}    console=True
    go Back
    RETURN    ${table_rows}
Read Config From Excel
    [Documentation]    Reads all server config rows from the input Excel file
    [Arguments]    ${file_path}
    ${configs}=    Read Server Configs    ${file_path}
    RETURN    ${configs}

Close Server Setup Page
    [Documentation]    Closes the browser
    Close Browser
