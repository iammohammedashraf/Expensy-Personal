import sys

def check(path):
    s = open(path, encoding='utf-8').read()
    stack = []
    i = 0
    line = 1
    n = len(s)
    pairs = {')': '(', ']': '[', '}': '{'}
    while i < n:
        c = s[i]
        if c == '\n':
            line += 1
            i += 1
            continue
        if c == '/' and i + 1 < n and s[i + 1] == '/':
            while i < n and s[i] != '\n':
                i += 1
            continue
        if c == '/' and i + 1 < n and s[i + 1] == '*':
            i += 2
            while i + 1 < n and not (s[i] == '*' and s[i + 1] == '/'):
                if s[i] == '\n':
                    line += 1
                i += 1
            i += 2
            continue
        if c in ("'", '"'):
            q = c
            triple = s[i:i + 3] == q * 3
            if triple:
                i += 3
                while i + 1 < n and s[i:i + 3] != q * 3:
                    if s[i] == '\n':
                        line += 1
                    if s[i] == '\\':
                        i += 1
                    i += 1
                i += 3
                continue
            i += 1
            while i < n and s[i] != q:
                if s[i] == '\\':
                    i += 1
                elif s[i] == '\n':
                    line += 1
                i += 1
            i += 1
            continue
        if c in '([{':
            stack.append((c, line))
        elif c in ')]}':
            if not stack:
                return 'extra %s at line %d' % (c, line)
            op, ol = stack.pop()
            if op != pairs[c]:
                return 'mismatch %s (line %d) closing %s opened line %d' % (c, line, op, ol)
        i += 1
    if stack:
        return 'unclosed %s opened at line %d' % (stack[-1][0], stack[-1][1])
    return 'ok'

for p in sys.argv[1:]:
    print(p, check(p))
