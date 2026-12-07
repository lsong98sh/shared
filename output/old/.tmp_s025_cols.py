import re, json, sys, io

def split_top(s):
    """split on top-level commas"""
    parts, buf, depth, q = [], [], 0, None
    i = 0
    while i < len(s):
        c = s[i]
        if q:
            buf.append(c)
            if c == q:
                # handle doubled quote
                if i + 1 < len(s) and s[i+1] == q:
                    buf.append(s[i+1]); i += 2; continue
                q = None
            i += 1; continue
        if c in ('"', "'", '`'):
            q = c; buf.append(c); i += 1; continue
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
        if c == ',' and depth == 0:
            parts.append(''.join(buf)); buf = []; i += 1; continue
        buf.append(c); i += 1
    if ''.join(buf).strip():
        parts.append(''.join(buf))
    return parts

def alias_of(expr):
    e = expr.strip()
    m = re.search(r'\bAS\s+`?([A-Za-z_][A-Za-z0-9_]*)`?\s*$', e, re.I | re.S)
    if m:
        return m.group(1)
    m = re.search(r'`([A-Za-z_][A-Za-z0-9_]*)`\s*$', e)
    if m:
        return m.group(1)
    m = re.search(r'([A-Za-z_][A-Za-z0-9_]*)\s*$', e)
    if m:
        return m.group(1)
    return '?'

def find_select_start(stmt):
    m = re.search(r'\bAS\s*\n?\s*select\b', stmt, re.I)
    if m:
        return m.end()
    m = re.search(r'\bselect\b', stmt, re.I)
    return m.end() if m else None

sql = open(r'E:\XJPprojects\pams-dataworks\output\old\06-gold-jobs\S025__pams_reports_balance_report_3.3.2.sql', encoding='utf-8').read()
# strip line comments
lines = []
for ln in sql.split('\n'):
    if ln.strip().startswith('--'):
        continue
    lines.append(ln)
sql2 = '\n'.join(lines)

# split statements at top-level ';'
stmts, buf, depth, q = [], [], 0, None
i = 0
while i < len(sql2):
    c = sql2[i]
    if q:
        buf.append(c)
        if c == q:
            q = None
        i += 1; continue
    if c in ('"', "'", '`'):
        q = c; buf.append(c); i += 1; continue
    if c == '(':
        depth += 1
    elif c == ')':
        depth -= 1
    if c == ';' and depth == 0:
        stmts.append(''.join(buf)); buf = []; i += 1; continue
    buf.append(c); i += 1

print('statement count:', len([s for s in stmts if s.strip()]))
for n, st in enumerate([s for s in stmts if s.strip()], 1):
    head = ' '.join(st.split())[:120]
    print('\n--- STMT %d ---' % n)
    print(head)
    m = re.match(r'\s*(CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO)\s+([\w.]+)', st, re.I)
    if not m:
        print('  (unrecognized)')
        continue
    print('  kind=%s target=%s' % (m.group(1), m.group(2)))
    sel = find_select_start(st)
    body = st[sel:]
    # find top-level FROM
    depth = 0; q = None; frompos = None
    j = 0
    while j < len(body):
        c = body[j]
        if q:
            if c == q: q = None
            j += 1; continue
        if c in ('"', "'", '`'):
            q = c; j += 1; continue
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
        elif depth == 0 and re.match(r'FROM\b', body[j:j+5], re.I) and (j == 0 or not (body[j-1].isalnum() or body[j-1] == '_')):
            frompos = j; break
        j += 1
    sellist = body[:frompos] if frompos is not None else body
    cols = split_top(sellist)
    cols = [c for c in cols if c.strip()]
    print('  column count: %d' % len(cols))
    names = [alias_of(c) for c in cols]
    print('  names:', names)
