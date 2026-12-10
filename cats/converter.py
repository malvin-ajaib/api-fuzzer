import pandas as pd
import json
import sys
import re

def clean_illegal_chars(value):
    if isinstance(value, str):
        # Remove illegal characters for Excel (control chars: 0x00-0x1F except tab, newline, carriage return)
        return re.sub(r'[\x00-\x08\x0B-\x0C\x0E-\x1F]', '', value)
    return value

def json_to_excel(json_file, excel_file):
    # Load JSON data
    with open(json_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # If the JSON is a dictionary with a list inside, adjust as needed
    if isinstance(data, dict):
        for value in data.values():
            if isinstance(value, list):
                data = value
                break

    # Clean illegal characters in all string fields
    cleaned_data = []
    for row in data:
        cleaned_row = {k: clean_illegal_chars(v) for k, v in row.items()}
        cleaned_data.append(cleaned_row)

    # Convert to DataFrame
    df = pd.DataFrame(cleaned_data)
    
    # Save to Excel
    df.to_excel(excel_file, index=False)
    print(f"Converted {json_file} to {excel_file}")

if __name__ == "__main__":
    # Set default values
    input_file = "cats-report/cats-summary-report.json"
    output_file = "summary.xlsx"

    # Override defaults if arguments are provided
    if len(sys.argv) > 1:
        input_file = sys.argv[1]
    if len(sys.argv) > 2:
        output_file = sys.argv[2]

    print(f"Input file: {input_file}")
    print(f"Output file: {output_file}")
    json_to_excel(input_file, output_file)