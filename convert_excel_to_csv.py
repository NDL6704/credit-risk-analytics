"""Export the credit data worksheet to CSV without Excel or third-party packages."""

import csv
import hashlib
import posixpath
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile


BASE = Path(__file__).resolve().parent
SOURCE = BASE / "Credit Risk Dataset.xlsx"
OUTPUT = BASE / "credit_risk_raw.csv"
SHEET = "Credit Risk Data"
NS = {"s": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}
REL_NS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"


def column_index(reference):
    result = 0
    for letter in reference:
        if not letter.isalpha():
            break
        result = result * 26 + ord(letter.upper()) - ord("A") + 1
    return result - 1


def export_csv():
    original_hash = hashlib.sha256(SOURCE.read_bytes()).hexdigest()
    with ZipFile(SOURCE) as archive:
        shared_strings = []
        if "xl/sharedStrings.xml" in archive.namelist():
            strings = ET.fromstring(archive.read("xl/sharedStrings.xml"))
            shared_strings = [
                "".join(item.itertext())
                for item in strings.findall("s:si", NS)
            ]

        workbook = ET.fromstring(archive.read("xl/workbook.xml"))
        sheet = next(
            item for item in workbook.findall("s:sheets/s:sheet", NS)
            if item.attrib["name"] == SHEET
        )
        relationships = ET.fromstring(archive.read("xl/_rels/workbook.xml.rels"))
        target = next(
            item.attrib["Target"] for item in relationships
            if item.attrib["Id"] == sheet.attrib[f"{{{REL_NS}}}id"]
        )
        sheet_path = (
            target.lstrip("/") if target.startswith("/")
            else posixpath.normpath(posixpath.join("xl", target))
        )
        worksheet = ET.fromstring(archive.read(sheet_path))
        rows = []
        expected_row = 1
        for row in worksheet.findall("s:sheetData/s:row", NS):
            row_number = int(row.attrib["r"])
            while expected_row < row_number:
                rows.append([])
                expected_row += 1
            values = []
            for cell in row.findall("s:c", NS):
                if cell.find("s:f", NS) is not None:
                    raise ValueError("Formula found: evaluate it before raw CSV export.")
                index = column_index(cell.attrib["r"])
                values.extend([""] * (index + 1 - len(values)))
                value = cell.findtext("s:v", default="", namespaces=NS)
                kind = cell.attrib.get("t")
                if kind == "s":
                    value = shared_strings[int(value)]
                elif kind == "inlineStr":
                    value = "".join(
                        node.text or "" for node in cell.findall("s:is//s:t", NS)
                    )
                # Keep the stored numeric text, including its full precision.
                values[index] = value
            rows.append(values)
            expected_row = row_number + 1

    width = len(rows[0])
    if any(len(row) > width for row in rows):
        raise ValueError("A data row has more columns than the header.")
    rows = [row + [""] * (width - len(row)) for row in rows]
    # Exclusive creation prevents accidentally replacing an existing CSV.
    with OUTPUT.open("x", encoding="utf-8-sig", newline="") as handle:
        csv.writer(handle).writerows(rows)

    with OUTPUT.open(encoding="utf-8-sig", newline="") as handle:
        saved_rows = list(csv.reader(handle))
    assert saved_rows == rows, "CSV round-trip mismatch"
    assert hashlib.sha256(SOURCE.read_bytes()).hexdigest() == original_hash
    print(f"Created: {OUTPUT}")
    print(f"Data rows: {len(rows) - 1:,}; columns: {width}")
    print("Verified every CSV field; original XLSX unchanged.")


if __name__ == "__main__":
    export_csv()
