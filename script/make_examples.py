#!/usr/bin/env python3
"""Independent, completely synthetic OOXML fixture; no Bael implementation dependency."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from xml.sax.saxutils import escape
root = Path(__file__).resolve().parent.parent
strings = ['Nombre','RUT','Promedio','Asistencia','Alicia Ejemplo','RUT-FICTICIO-A','Bruno Prueba','RUT-FICTICIO-B','MARCADOR_OCULTO_SINTETICO']
rels = 'http://schemas.openxmlformats.org/package/2006/relationships'
main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'
base = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/'
parts = {
 '[Content_Types].xml': '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/data.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/strings.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sharedStrings+xml"/><Override PartName="/xl/worksheets/alumnos.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/><Override PartName="/xl/worksheets/oculta.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>',
 '_rels/.rels': f'<Relationships xmlns="{rels}"><Relationship Id="main" Type="{base}officeDocument" Target="xl/data.xml"/></Relationships>',
 'xl/data.xml': f'<workbook xmlns="{main}" xmlns:r="{base[:-1]}"><sheets><sheet name="Registro sintético" sheetId="1" r:id="visible"/><sheet name="Oculta sintética" sheetId="2" state="hidden" r:id="hidden"/></sheets></workbook>',
 'xl/_rels/data.xml.rels': f'<Relationships xmlns="{rels}"><Relationship Id="visible" Type="{base}worksheet" Target="worksheets/alumnos.xml"/><Relationship Id="hidden" Type="{base}worksheet" Target="worksheets/oculta.xml"/><Relationship Id="strings" Type="{base}sharedStrings" Target="strings.xml"/></Relationships>',
 'xl/strings.xml': f'<sst xmlns="{main}" count="9" uniqueCount="9">' + ''.join(f'<si><t>{escape(value)}</t></si>' for value in strings) + '</sst>',
 'xl/worksheets/alumnos.xml': f'<worksheet xmlns="{main}"><sheetData><row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c><c r="C1" t="s"><v>2</v></c><c r="D1" t="s"><v>3</v></c></row><row r="2"><c r="A2" t="s"><v>4</v></c><c r="B2" t="s"><v>5</v></c><c r="C2"><v>4.2</v></c><c r="D2"><v>0.65</v></c></row><row r="3"><c r="A3" t="s"><v>6</v></c><c r="B3" t="s"><v>7</v></c><c r="C3"><v>6.1</v></c><c r="D3"><v>0.95</v></c></row></sheetData></worksheet>',
 'xl/worksheets/oculta.xml': f'<worksheet xmlns="{main}"><sheetData><row r="1"><c r="A1" t="s"><v>8</v></c></row></sheetData></worksheet>',
 'docProps/private.xml': '<private>MARCADOR_METADATO_SINTETICO</private>'
}
path = root/'Tests/BaelTests/Fixtures/Registro-sintetico.xlsx'
with ZipFile(path, 'w', ZIP_DEFLATED) as archive:
 for name, text in sorted(parts.items()):
  archive.writestr(name, '<?xml version="1.0" encoding="UTF-8"?>'+text)
print(path)
