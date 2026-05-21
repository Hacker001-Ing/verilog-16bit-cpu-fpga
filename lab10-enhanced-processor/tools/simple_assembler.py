#!/usr/bin/env python3
import re
import sys
from pathlib import Path

REGS = {f"r{i}": i for i in range(8)}
REGS["pc"] = 7
OPCODES = {
    "mv": 0b000,
    "mvt": 0b001,
    "add": 0b010,
    "sub": 0b011,
    "ld": 0b100,
    "st": 0b101,
    "and": 0b110,
    "b": 0b111,
    "beq": 0b111,
    "bne": 0b111,
    "bcc": 0b111,
    "bcs": 0b111,
}
COND = {
    "b": 0b000,
    "beq": 0b001,
    "bne": 0b010,
    "bcc": 0b011,
    "bcs": 0b100,
}

def strip_comment(line: str) -> str:
    return line.split("//", 1)[0].strip()

def parse_number(tok, defines, labels):
    tok = tok.strip()
    if tok.startswith('#'):
        tok = tok[1:]
    if tok in defines:
        tok = defines[tok]
    elif tok in labels:
        return labels[tok]
    if isinstance(tok, int):
        return tok
    neg = tok.startswith('-')
    if neg:
        tok = tok[1:]
    if tok.startswith('0x') or tok.startswith('0X'):
        val = int(tok, 16)
    elif tok.startswith('0b') or tok.startswith('0B'):
        val = int(tok, 2)
    else:
        val = int(tok, 10)
    return -val if neg else val

def reg_num(tok):
    tok = tok.strip().lower()
    if tok not in REGS:
        raise ValueError(f"unknown register {tok}")
    return REGS[tok]

def first_pass(lines):
    defines = {}
    labels = {}
    pc = 0
    parsed = []
    for raw in lines:
        line = strip_comment(raw)
        if not line:
            continue
        if line.lower().startswith('.define'):
            _, name, value = line.split(None, 2)
            defines[name] = parse_number(value, defines, labels)
            parsed.append(("define", name, defines[name]))
            continue
        while ':' in line:
            label, rest = line.split(':', 1)
            label = label.strip()
            if label:
                labels[label] = pc
            line = rest.strip()
            if not line:
                break
        if not line:
            continue
        parsed.append(("stmt", line))
        pc += 1
    return defines, labels, parsed

def encode_stmt(stmt, defines, labels):
    s = stmt.strip()
    if s.lower().startswith('.word'):
        val = parse_number(s.split(None, 1)[1], defines, labels) & 0xFFFF
        return val
    parts = s.split(None, 1)
    mnem = parts[0].lower()
    ops = []
    if len(parts) > 1:
        ops = [x.strip() for x in parts[1].split(',')]
    if mnem in ('b', 'beq', 'bne', 'bcc', 'bcs'):
        addr = parse_number(ops[0], defines, labels) & 0x1FF
        return (OPCODES[mnem] << 13) | (1 << 12) | (COND[mnem] << 9) | addr
    if mnem == 'mvt':
        rx = reg_num(ops[0])
        imm_full = parse_number(ops[1], defines, labels)
        imm = (imm_full >> 8) & 0xFF
        return (OPCODES[mnem] << 13) | (1 << 12) | (rx << 9) | imm
    if mnem in ('mv', 'add', 'sub', 'and'):
        rx = reg_num(ops[0])
        op2 = ops[1]
        if op2.startswith('#'):
            imm = parse_number(op2, defines, labels) & 0x1FF
            return (OPCODES[mnem] << 13) | (1 << 12) | (rx << 9) | imm
        ry = reg_num(op2)
        return (OPCODES[mnem] << 13) | (0 << 12) | (rx << 9) | ry
    if mnem in ('ld', 'st'):
        rx = reg_num(ops[0])
        src = ops[1].strip()
        m = re.fullmatch(r'\[(.+)\]', src)
        if not m:
            raise ValueError(f"expected [rY] in {stmt}")
        ry = reg_num(m.group(1).strip())
        return (OPCODES[mnem] << 13) | (0 << 12) | (rx << 9) | ry
    raise ValueError(f"unsupported statement: {stmt}")

def assemble(text: str):
    lines = text.splitlines()
    defines, labels, parsed = first_pass(lines)
    words = []
    listing = []
    pc = 0
    for item in parsed:
        if item[0] != 'stmt':
            continue
        word = encode_stmt(item[1], defines, labels)
        words.append(word)
        listing.append((pc, word, item[1]))
        pc += 1
    return defines, labels, words, listing

def write_mif(words, path: Path, depth=256):
    with path.open('w') as f:
        f.write('DEPTH = 256;\n')
        f.write('WIDTH = 16;\n')
        f.write('ADDRESS_RADIX = HEX;\n')
        f.write('DATA_RADIX = BIN;\n\n')
        f.write('CONTENT\nBEGIN\n')
        for addr in range(depth):
            data = words[addr] if addr < len(words) else 0
            f.write(f'{addr:02X} : {data:016b};\n')
        f.write('END;\n')

def write_verilog(words, path: Path, mod_name='inst_mem'):
    with path.open('w') as f:
        f.write('module %s(address, clock, data, wren, q);\n' % mod_name)
        f.write('    input      [7:0]  address;\n')
        f.write('    input             clock;\n')
        f.write('    input      [15:0] data;\n')
        f.write('    input             wren;\n')
        f.write('    output     [15:0] q;\n\n')
        f.write('    reg [15:0] mem [0:255];\n')
        f.write('    integer i;\n')
        f.write('    initial begin\n')
        f.write('        for (i = 0; i < 256; i = i + 1) mem[i] = 16\'h0000;\n')
        for addr, word in enumerate(words):
            f.write(f'        mem[8\'h{addr:02X}] = 16\'h{word:04X};\n')
        f.write('    end\n\n')
        f.write('    always @(posedge clock) begin\n')
        f.write('        if (wren) mem[address] <= data;\n')
        f.write('    end\n\n')
        f.write('    assign q = mem[address];\n')
        f.write('endmodule\n')

def main():
    if len(sys.argv) < 3:
        print('usage: simple_assembler.py <input.s> <out_base_without_ext>')
        sys.exit(1)
    src = Path(sys.argv[1])
    base = Path(sys.argv[2])
    text = src.read_text()
    defines, labels, words, listing = assemble(text)
    write_mif(words, base.with_suffix('.mif'))
    write_verilog(words, base.with_suffix('.v'))
    with base.with_suffix('.lst').open('w') as f:
        for addr, word, stmt in listing:
            f.write(f'{addr:02X}: {word:04X}    {stmt}\n')
    print(f'[OK] assembled {src} -> {base}.mif/.v/.lst ({len(words)} words)')

if __name__ == '__main__':
    main()
