#!/usr/bin/env python3
"""Static source, metadata, and forward-declaration checks for Rounded Corners."""
import ast
import plistlib
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def check_metadata():
    plist = plistlib.loads((ROOT / 'RoundedCorners.plist').read_bytes())
    assert plist == {'Filter': {'Bundles': ['com.tencent.xin']}}, f'Unexpected plist: {plist}'

    ctrl = (ROOT / 'control').read_text()
    fields = dict(line.split(': ', 1) for line in ctrl.splitlines() if line)
    assert fields['Package'] == 'com.ning.roundedcorners', fields
    assert fields['Name'] == 'Rounded Corners', fields
    assert fields['Version'] == '1.0', fields
    assert fields['Author'] == 'Ning&wkk', fields
    assert fields['Maintainer'] == 'Ning&wkk', fields
    assert fields['Depends'] == 'mobilesubstrate (>= 0.9.5000)', fields

    tbd = (ROOT / 'packaging/stubs/libroothide.tbd').read_text()
    assert '@loader_path/.jbroot/usr/lib/libroothide.dylib' in tbd

def check_sources():
    src_dir = ROOT / 'Sources'
    m_files = sorted(src_dir.glob('*.m'))
    h_files = sorted(src_dir.glob('*.h'))
    assert len(m_files) == 7 and len(h_files) == 7, (len(m_files), len(h_files))

    for p in m_files + h_files:
        text = p.read_text()
        for forbidden in ('SoftwareBreakpoint', '32213390257@chatroom', 'openCoffeeRewardPage',
                          'openAddWechatPage', 'WXMCDecompiled', 'ptr__objc_msgSend'):
            assert forbidden not in text, f'Forbidden token {forbidden} in {p.name}'

        # Check static forward declarations (GLOBAL.md rule)
        if p.suffix in ('.m', '.h'):
            code = re.sub(r'//[^\n]*|/\*.*?\*/', '', text, flags=re.S)
            # Strip string literals to avoid false positives
            code_clean = re.sub(r'@?"(?:\\.|[^"\\])*"', '""', code)
            defs = list(re.finditer(r'(?m)^static\s+(?:inline\s+)?[^;{}\n=]+?\b(RC\w+)\s*\([^;{}]*?\)\s*\{', code_clean))
            for m in defs:
                fn = m.group(1)
                prefix = code_clean[:m.start()]
                decls = list(re.finditer(rf'(?m)^static\s+(?:inline\s+)?[^;{{}}\n=]+?\b{fn}\s*\([^;{{}}]*?\)\s*;', prefix))
                first_decl_end = decls[0].end() if decls else None
                for call in re.finditer(rf'\b{fn}\s*\(', prefix):
                    # Ignore the forward declaration prototype(s) themselves
                    if any(d.start() <= call.start() <= d.end() for d in decls):
                        continue
                    assert first_decl_end is not None and call.start() >= first_decl_end, (
                        f'{p.name}: static {fn} called before definition without forward declaration!'
                    )
                    break

    prefs = (src_dir / 'RCPreferences.m').read_text()
    assert 'return YES;' in prefs and 'com.ning.roundedcorners' in prefs

def check_python_tools():
    for py in sorted((ROOT / 'tools').glob('*.py')):
        ast.parse(py.read_text())

if __name__ == '__main__':
    check_metadata()
    check_sources()
    check_python_tools()
    print('Rounded Corners static checks OK.')
