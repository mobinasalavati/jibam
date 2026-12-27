"""Writes the Excel file offered for importing past entries. No dependencies."""
import zipfile
from xml.sax.saxutils import escape

OUT = 'assets/templates/expenses-template.xlsx'
MAIN = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'
REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
PKG = 'http://schemas.openxmlformats.org/package/2006'
TYPE = 'application/vnd.openxmlformats-officedocument.spreadsheetml'

HEADERS = ['تاریخ', 'مبلغ (تومان)', 'دسته', 'نوع', 'یادداشت']
CATEGORIES = ('خوراک و کافه,حمل‌ونقل,خرید و لوازم,آرایشی و بهداشتی,لیزر,آرایشگاه,'
              'پزشک و درمان,ورزش,آموزش و فرهنگ,اینترنت و اشتراک,اقساط,'
              'طلا و زیورآلات,هدیه,کمک و خیریه,قبض,مسکن,سرگرمی,سایر,حقوق')
GUIDE = [
    'هر ردیفِ برگهٔ «هزینه‌ها» یک تراکنش است.',
    'تاریخ: شمسی، مثل 1405/07/12',
    'مبلغ: به تومان، فقط عدد. مثل 250000',
    'دسته: از فهرست انتخاب کنید یا اسم تازه بنویسید.',
    'نوع: هزینه یا درآمد. اگر خالی بماند، هزینه حساب می‌شود.',
    'یادداشت: اختیاری',
    'ردیف‌های دسته‌ی «طلا و زیورآلات» به «سرمایه‌ی من» می‌روند.',
]


def cell(ref, text, style):
    return (f'<c r="{ref}" s="{style}" t="inlineStr">'
            f'<is><t>{escape(text)}</t></is></c>')


def sheet(rows, widths, extra='', styles=()):
    cols = ''.join(
        f'<col min="{i}" max="{i}" width="{w}" customWidth="1"'
        f'{f" style={chr(34)}{styles[i - 1]}{chr(34)}" if styles else ""}/>'
        for i, w in enumerate(widths, 1))
    return (f'<worksheet xmlns="{MAIN}"><sheetViews>'
            '<sheetView workbookViewId="0" rightToLeft="1">'
            '<pane ySplit="1" topLeftCell="A2" state="frozen"/></sheetView>'
            f'</sheetViews><cols>{cols}</cols>'
            f'<sheetData>{rows}</sheetData>{extra}</worksheet>')


def validation(column, values):
    return (f'<dataValidation type="list" allowBlank="1" showErrorMessage="0" '
            f'sqref="{column}2:{column}2000">'
            f'<formula1>"{values}"</formula1></dataValidation>')


header = ''.join(
    cell(f'{c}1', t, 1) for c, t in zip('ABCDE', HEADERS))
entries = sheet(
    f'<row r="1">{header}</row>', [16, 18, 18, 12, 36],
    '<dataValidations count="2">' + validation('C', CATEGORIES)
    + validation('D', 'هزینه,درآمد') + '</dataValidations>',
    # date as text, so Excel keeps a Jalali date as typed; amount grouped
    styles=(2, 3, 0, 0, 0))
guide = sheet(''.join(
    f'<row r="{i}">{cell(f"A{i}", t, 0)}</row>'
    for i, t in enumerate(GUIDE, 1)), [70])

files = {
    '[Content_Types].xml':
        f'<Types xmlns="{PKG}/content-types">'
        '<Default Extension="rels" ContentType="application/'
        'vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        f'<Override PartName="/xl/workbook.xml" ContentType="{TYPE}.sheet.main+xml"/>'
        f'<Override PartName="/xl/styles.xml" ContentType="{TYPE}.styles+xml"/>'
        + ''.join(
            f'<Override PartName="/xl/worksheets/sheet{n}.xml" '
            f'ContentType="{TYPE}.worksheet+xml"/>' for n in (1, 2))
        + '</Types>',
    '_rels/.rels':
        f'<Relationships xmlns="{PKG}/relationships"><Relationship Id="rId1" '
        f'Type="{REL}/officeDocument" Target="xl/workbook.xml"/></Relationships>',
    'xl/workbook.xml':
        f'<workbook xmlns="{MAIN}" xmlns:r="{REL}"><sheets>'
        '<sheet name="هزینه‌ها" sheetId="1" r:id="rId1"/>'
        '<sheet name="راهنما" sheetId="2" r:id="rId2"/></sheets></workbook>',
    'xl/_rels/workbook.xml.rels':
        f'<Relationships xmlns="{PKG}/relationships">'
        + ''.join(
            f'<Relationship Id="rId{n}" Type="{REL}/worksheet" '
            f'Target="worksheets/sheet{n}.xml"/>' for n in (1, 2))
        + f'<Relationship Id="rId3" Type="{REL}/styles" Target="styles.xml"/>'
        '</Relationships>',
    'xl/styles.xml':
        f'<styleSheet xmlns="{MAIN}">'
        '<fonts count="2"><font><sz val="12"/><name val="Arial"/></font>'
        '<font><b/><sz val="12"/><name val="Arial"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border/></borders>'
        '<cellStyleXfs count="1"><xf/></cellStyleXfs>'
        '<cellXfs count="4"><xf/>'
        '<xf fontId="1" applyFont="1"/>'
        '<xf numFmtId="49" applyNumberFormat="1"/>'
        '<xf numFmtId="3" applyNumberFormat="1"/>'
        '</cellXfs></styleSheet>',
    'xl/worksheets/sheet1.xml': entries,
    'xl/worksheets/sheet2.xml': guide,
}

with zipfile.ZipFile(OUT, 'w', zipfile.ZIP_DEFLATED) as z:
    for name, body in files.items():
        z.writestr(name, '<?xml version="1.0" encoding="UTF-8"?>' + body)
print(OUT)
