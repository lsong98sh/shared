import re

def split_top(s, sep_regex):
    """split on top-level separators matching sep_regex"""
    parts, buf, depth, q = [], [], 0, None
    i = 0
    while i < len(s):
        c = s[i]
        if q:
            buf.append(c)
            if c == q:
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
        if depth == 0:
            m = re.match(sep_regex, s[i:], re.I)
            if m:
                parts.append(''.join(buf)); buf = []; i += len(m.group(0)); continue
        buf.append(c); i += 1
    if ''.join(buf).strip():
        parts.append(''.join(buf))
    return parts

def find_from(body):
    depth = 0; q = None
    j = 0
    while j < len(body):
        c = body[j]
        if q:
            if c == q: q = None
            j += 1; continue
        if c in ('"', "'", '`'):
            q = c; j += 1; continue
        if c == '(': depth += 1
        elif c == ')': depth -= 1
        elif depth == 0 and re.match(r'FROM\b', body[j:j+5], re.I) and (j == 0 or not (body[j-1].isalnum() or body[j-1] == '_')):
            return j
        j += 1
    return None

sql = open(r'E:\XJPprojects\pams-dataworks\output\old\06-gold-jobs\S025__pams_reports_balance_report_3.3.2.sql', encoding='utf-8').read()
sql = '\n'.join(l for l in sql.split('\n') if not l.strip().startswith('--'))

stmts = split_top(sql, r';')
n = 0
for st in stmts:
    if not st.strip():
        continue
    n += 1
    m = re.match(r'\s*(CREATE\s+OR\s+REPLACE\s+TABLE|INSERT\s+INTO)\s+([\w.]+)', st, re.I)
    if not m:
        print(n, 'unrecognized'); continue
    target = m.group(2)
    sel = re.search(r'\bselect\b', st, re.I).end()
    body = st[sel:]
    branches = split_top(body, r'UNION\s+ALL\b')
    counts = []
    for b in branches:
        fp = find_from(b)
        sl = b[:fp] if fp is not None else b
        cols = [c for c in split_top(sl, r',') if c.strip()]
        counts.append(len(cols))
    print('%2d %-70s branches=%d cols=%s' % (n, target, len(branches), counts))
