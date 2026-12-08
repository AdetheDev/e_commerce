// Builds ShopEase_Project_Reference_and_Change_Log.docx from content.js.
// Usage (from this folder):  node build_log.js
// All text lives in content.js. To log a new change, add an entry to the
// changeLog array there and run this script again.

const fs = require('fs');
const path = require('path');
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType,
  Table, TableRow, TableCell, WidthType, ShadingType, BorderStyle,
  LevelFormat, PageBreak, TableOfContents, Footer, Header, PageNumber,
} = require('docx');

const content = require('./content.js');

const FONT = 'Calibri';
const MONO = 'Consolas';
const PAGE_W = 11906; // A4 width in DXA
const MARGIN = 1134;  // 0.79 inch
const TEXT_W = PAGE_W - MARGIN * 2;

// ---------- inline formatting: **bold**, `code`, *italic* ----------
function runs(text, base = {}) {
  const out = [];
  const re = /(\*\*[^*]+\*\*|`[^`]+`|\*[^*]+\*)/g;
  let last = 0;
  let m;
  while ((m = re.exec(text)) !== null) {
    if (m.index > last) out.push(new TextRun({ text: text.slice(last, m.index), ...base }));
    const tok = m[0];
    if (tok.startsWith('**')) out.push(new TextRun({ text: tok.slice(2, -2), bold: true, ...base }));
    else if (tok.startsWith('`')) out.push(new TextRun({ text: tok.slice(1, -1), font: MONO, size: 19, color: '7A1F3D', ...base }));
    else out.push(new TextRun({ text: tok.slice(1, -1), italics: true, ...base }));
    last = m.index + tok.length;
  }
  if (last < text.length) out.push(new TextRun({ text: text.slice(last), ...base }));
  return out;
}

const para = (text, opts = {}) =>
  new Paragraph({ children: runs(text), spacing: { after: 120, line: 276 }, ...opts });

function codeBlock(code, caption) {
  const out = [];
  if (caption) {
    out.push(new Paragraph({
      children: [new TextRun({ text: caption, bold: true, size: 18, color: '44546A' })],
      spacing: { before: 120, after: 40 }, keepNext: true,
    }));
  }
  const lines = code.replace(/\r/g, '').replace(/\n+$/, '').split('\n');
  lines.forEach((line, i) => {
    out.push(new Paragraph({
      children: [new TextRun({ text: line.length ? line.replace(/\t/g, '  ') : ' ', font: MONO, size: 17 })],
      shading: { type: ShadingType.CLEAR, color: 'auto', fill: 'F3F4F6' },
      border: {
        left: { style: BorderStyle.SINGLE, size: 12, color: '9CA3AF', space: 6 },
        ...(i === 0 ? { top: { style: BorderStyle.SINGLE, size: 4, color: 'E5E7EB', space: 2 } } : {}),
        ...(i === lines.length - 1 ? { bottom: { style: BorderStyle.SINGLE, size: 4, color: 'E5E7EB', space: 2 } } : {}),
      },
      spacing: { before: 0, after: 0, line: 240 },
      indent: { left: 120 },
      keepLines: true,
      keepNext: i < lines.length - 1 && lines.length < 25,
    }));
  });
  out.push(new Paragraph({ children: [], spacing: { after: 100 } }));
  return out;
}

function callout(text, kind = 'note') {
  const colors = {
    note: { fill: 'EAF2FB', bar: '2F6FB2', label: 'NOTE' },
    warn: { fill: 'FDF3E7', bar: 'C2410C', label: 'WARNING' },
    bug: { fill: 'FCECEC', bar: 'B91C1C', label: 'BUG' },
    ok: { fill: 'ECF7EE', bar: '15803D', label: 'RESULT' },
    tip: { fill: 'F3EEFB', bar: '6D28D9', label: 'PRESENTATION TIP' },
  }[kind];
  return new Paragraph({
    children: [new TextRun({ text: colors.label + ':  ', bold: true, color: colors.bar }), ...runs(text)],
    shading: { type: ShadingType.CLEAR, color: 'auto', fill: colors.fill },
    border: { left: { style: BorderStyle.SINGLE, size: 24, color: colors.bar, space: 8 } },
    spacing: { before: 120, after: 160, line: 276 },
    indent: { left: 160, right: 80 },
  });
}

function table(headers, rows, widths) {
  const total = widths.reduce((a, b) => a + b, 0);
  const scaled = widths.map((w) => Math.floor((w / total) * TEXT_W));
  scaled[scaled.length - 1] += TEXT_W - scaled.reduce((a, b) => a + b, 0);
  const border = { style: BorderStyle.SINGLE, size: 4, color: 'BFC5CD' };
  const borders = { top: border, bottom: border, left: border, right: border };
  const cell = (text, i, header) => new TableCell({
    width: { size: scaled[i], type: WidthType.DXA },
    borders,
    shading: header ? { type: ShadingType.CLEAR, color: 'auto', fill: '1C2B48' } : undefined,
    margins: { top: 60, bottom: 60, left: 100, right: 100 },
    children: String(text).split('\n').map((t) => new Paragraph({
      children: header ? [new TextRun({ text: t, bold: true, color: 'FFFFFF', size: 19 })] : runs(t, { size: 19 }),
      spacing: { after: 40 },
    })),
  });
  return new Table({
    width: { size: TEXT_W, type: WidthType.DXA },
    columnWidths: scaled,
    rows: [
      new TableRow({ tableHeader: true, children: headers.map((h, i) => cell(h, i, true)) }),
      ...rows.map((r) => new TableRow({ cantSplit: true, children: r.map((c, i) => cell(c, i, false)) })),
    ],
  });
}

function bullets(items, ref = 'bullets') {
  return items.map((it) => {
    const level = typeof it === 'object' && it.level ? it.level : 0;
    const text = typeof it === 'object' ? it.text : it;
    return new Paragraph({ children: runs(text), numbering: { reference: ref, level }, spacing: { after: 60, line: 264 } });
  });
}

let numberedListCount = 0;
const numberedRefs = [];
function numbered(items) {
  const ref = 'num' + (numberedListCount++);
  numberedRefs.push(ref);
  return items.map((t) => new Paragraph({ children: runs(t), numbering: { reference: ref, level: 0 }, spacing: { after: 60, line: 264 } }));
}

// ---------- block renderer ----------
function render(blocks) {
  const out = [];
  for (const b of blocks) {
    const [type, ...a] = b;
    switch (type) {
      case 'h1': out.push(new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(a[0])], pageBreakBefore: a[1] !== false })); break;
      case 'h2': out.push(new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun(a[0])] })); break;
      case 'h3': out.push(new Paragraph({ heading: HeadingLevel.HEADING_3, children: runs(a[0]) })); break;
      case 'h4': out.push(new Paragraph({ heading: HeadingLevel.HEADING_4, children: runs(a[0]) })); break;
      case 'p': out.push(para(a[0])); break;
      case 'bullets': out.push(...bullets(a[0])); break;
      case 'numbered': out.push(...numbered(a[0])); break;
      case 'code': out.push(...codeBlock(a[0], a[1])); break;
      case 'table': out.push(table(a[0], a[1], a[2])); out.push(new Paragraph({ children: [], spacing: { after: 120 } })); break;
      case 'note': case 'warn': case 'bug': case 'ok': case 'tip': out.push(callout(a[0], type)); break;
      case 'pagebreak': out.push(new Paragraph({ children: [new PageBreak()] })); break;
      default: throw new Error('Unknown block type: ' + type);
    }
  }
  return out;
}

// ---------- change log entries ----------
function renderChange(c) {
  const blocks = [
    ['h2', `${c.id} — ${c.title}`],
    ['table', ['Field', 'Value'], [
      ['Change ID', c.id],
      ['Date / time', c.date],
      ['Made by', c.author],
      ['Commit', c.commit],
      ['Type of change', c.type],
      ['Files touched', c.files.join('\n')],
      ['Status', c.status],
    ], [25, 75]],
  ];
  for (const s of c.sections) blocks.push(s);
  return render(blocks);
}

// ---------- title page ----------
function titlePage() {
  const t = content.meta;
  return [
    new Paragraph({ children: [], spacing: { before: 2400 } }),
    new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: t.title, bold: true, size: 52, color: '1C2B48', font: FONT })], spacing: { after: 200 } }),
    new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: t.subtitle, size: 28, color: '44546A' })], spacing: { after: 600 } }),
    ...t.facts.map(([k, v]) => new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ text: k + ': ', bold: true, size: 22 }), new TextRun({ text: v, size: 22 })], spacing: { after: 80 } })),
    new Paragraph({ children: [new PageBreak()] }),
    new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun('Contents')] }),
    new TableOfContents('Contents', { hyperlink: true, headingStyleRange: '1-2' }),
    new Paragraph({ children: [new TextRun({ text: 'If the page numbers above are blank, right-click the table and choose “Update Field”.', italics: true, size: 18, color: '6B7280' })] }),
  ];
}

// ---------- assemble ----------
const children = [
  ...titlePage(),
  ...render(content.sections),
  ...render([['h1', 'Change Log'], ...content.changeLogIntro]),
  ...content.changeLog.flatMap(renderChange),
  ...render(content.appendix),
];

const bulletLevels = [0, 1, 2].map((level) => ({
  level, format: LevelFormat.BULLET, text: ['•', '◦', '▪'][level], alignment: AlignmentType.LEFT,
  style: { paragraph: { indent: { left: 360 + level * 360, hanging: 260 } } },
}));

const doc = new Document({
  creator: 'ShopEase project log',
  title: content.meta.title,
  styles: {
    default: { document: { run: { font: FONT, size: 22 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 34, bold: true, color: '1C2B48' },
        paragraph: { spacing: { before: 240, after: 160 }, keepNext: true, outlineLevel: 0,
          border: { bottom: { style: BorderStyle.SINGLE, size: 8, color: '1C2B48', space: 4 } } } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 28, bold: true, color: '24354F' },
        paragraph: { spacing: { before: 300, after: 120 }, keepNext: true, outlineLevel: 1 } },
      { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 24, bold: true, color: '2F4A6E' },
        paragraph: { spacing: { before: 220, after: 80 }, keepNext: true, outlineLevel: 2 } },
      { id: 'Heading4', name: 'Heading 4', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 22, bold: true, italics: true, color: '44546A' },
        paragraph: { spacing: { before: 160, after: 60 }, keepNext: true, outlineLevel: 3 } },
    ],
  },
  numbering: {
    config: [
      { reference: 'bullets', levels: bulletLevels },
      ...numberedRefs.map((ref) => ({
        reference: ref,
        levels: [{ level: 0, format: LevelFormat.DECIMAL, text: '%1.', alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 400, hanging: 300 } } } }],
      })),
    ],
  },
  features: { updateFields: true },
  sections: [{
    properties: { page: { size: { width: PAGE_W, height: 16838 }, margin: { top: MARGIN, bottom: MARGIN, left: MARGIN, right: MARGIN } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ text: content.meta.headerText, size: 16, color: '6B7280' })] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: ['Page ', PageNumber.CURRENT, ' of ', PageNumber.TOTAL_PAGES], size: 16, color: '6B7280' })] })] }) },
    children,
  }],
});

const outFile = path.join(__dirname, content.meta.fileName);
Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(outFile, buf);
  console.log('Wrote ' + outFile + ' (' + buf.length + ' bytes)');
});
