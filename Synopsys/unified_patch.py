import re
import sys
import os

def main():
    if len(sys.argv) != 3:
        print("Usage: python unified_patch.py <input_netlist.v> <output_netlist.v>")
        sys.exit(1)
        
    in_file = sys.argv[1]
    out_file = sys.argv[2]
    
    with open(in_file, 'r') as f:
        content = f.read()

    print("Step 1: Renaming signals and basic cleanup...")
    # 1.1 Rename signals with internal brackets: name[0]suffix -> name_0_suffix
    content = re.sub(r'([a-zA-Z0-9_\\]+)\[(\d+)\]([a-zA-Z0-9_]+)', r'\1_\2_\3', content)
    # 1.2 Rename FDRE_0 to FDRE
    content = content.replace("FDRE_0", "FDRE")
    # 1.3 Remove redundant module definitions
    content = re.sub(r'\bmodule\s+FDRE\b.*?endmodule', '', content, flags=re.DOTALL)
    content = re.sub(r'\bmodule\s+prim_clock_gating\b.*?endmodule', '', content, flags=re.DOTALL)
    content = re.sub(r'\bmodule\s+RAMB36E1\b.*?endmodule', '', content, flags=re.DOTALL)

    print("Step 2: Fixing module headers and missing output declarations...")
    # Fixes .PORT(SIGNAL) in module declarations
    def fix_module_headers(text):
        module_header_pattern = re.compile(r"(module\s+(\w+)\s*)\((.*?)\)\s*;", re.DOTALL)
        offset = 0
        new_text = ""
        for match in module_header_pattern.finditer(text):
            header_pre = match.group(1)
            mname = match.group(2)
            port_list_str = match.group(3)
            new_text += text[offset:match.start()]
            if "." in port_list_str:
                new_ports = []
                added_outputs = []
                ports = port_list_str.split(",")
                for p in ports:
                    p = p.strip()
                    if not p: continue
                    m = re.match(r"\.(\w+)\((.*?)\)", p)
                    if m:
                        pname = m.group(1)
                        new_ports.append(pname)
                        added_outputs.append(f"  output {pname};")
                    else:
                        new_ports.append(p)
                new_port_list_str = ",\n    ".join(new_ports)
                new_header = f"{header_pre}(\n    {new_port_list_str});"
                if added_outputs:
                    new_header += "\n" + "\n".join(added_outputs)
                new_text += new_header
            else:
                new_text += match.group(0)
            offset = match.end()
        new_text += text[offset:]
        return new_text
    content = fix_module_headers(content)

    print("Step 3: Fixing signal width mismatches (1-bit to 32-bit)...")
    # Identify modules with 32-bit ZN ports
    m_with_32_zn = set()
    module_blocks = re.finditer(r"\bmodule\s+(\w+)\s*\(.*?\)\s*;(.*?)\bendmodule\b", content, re.DOTALL)
    for m in module_blocks:
        mname = m.group(1)
        body = m.group(2)
        if re.search(r"output\s*\[31:0\]\s*ZN\s*;", body):
            m_with_32_zn.add(mname)
    
    # Find signals that should be 32-bit
    signals_to_fix = set()
    all_inst = re.finditer(r"\b(\w+)\s+(\\\S+|\w+)\s*\((.*?)\);", content, re.DOTALL)
    for inst in all_inst:
        mname = inst.group(1)
        if mname in m_with_32_zn:
            connections = inst.group(3)
            match = re.search(r"\.ZN\s*\(\s*(\w+)\s*\)", connections)
            if match:
                sname = match.group(1)
                signals_to_fix.add(sname)
    
    # Change declarations only.  Do NOT add a [0] index to the usages: the
    # original version did that for every port of a matching signal, which
    # silently truncated multi-bit connections (e.g. a 32-bit register-file
    # word connected to .D(...) became .D(...[0])).  The shipped netlists have
    # no `wire [0:0]` declarations, so this step is intentionally a no-op for
    # them; it only widens genuinely 1-bit declarations if a different DC run
    # produced one.
    widened = 0
    for s in signals_to_fix:
        if re.search(rf"\bwire\s*\[0:0\]\s*{re.escape(s)}\b", content):
            content = re.sub(rf"(\bwire\s*)\[0:0\](\s*{re.escape(s)}\b)", r"\1[31:0]\2", content)
            widened += 1
    if widened:
        print(f"  widened {widened} 1-bit signal declaration(s); check the netlist")

    print("Step 4: Padding CARRY4 instances...")
    dummy_wires = []
    d_idx = [0]
    
    def pad_port(port_name, port_val):
        val = port_val.strip()
        if val.startswith("{") and val.endswith("}"):
            elements = [e.strip() for e in val[1:-1].split(",") if e.strip()]
        else:
            elements = [val] if val else []
        total_bits = 0
        for e in elements:
            if e == "<const0>" or e == "<const1>": total_bits += 1
            else:
                match = re.search(r"\[(\d+):(\d+)\]", e)
                if match: total_bits += abs(int(match.group(1)) - int(match.group(2))) + 1
                else: total_bits += 1
        if total_bits < 4:
            bits_needed = 4 - total_bits
            padding = []
            for _ in range(bits_needed):
                if port_name in ["CO", "O"]:
                    dummy_name = f"dummy_pad_carry_{d_idx[0]}"
                    d_idx[0] += 1
                    dummy_wires.append(f"  wire {dummy_name};")
                    padding.append(dummy_name)
                else:
                    padding.append("1'b0")
            return "{ " + ", ".join(padding + elements) + " }"
        return port_val

    def fix_carry4(match):
        name = match.group(1)
        ports = match.group(2)
        def replace_port(port_match):
            pname = port_match.group(1)
            pval = port_match.group(2)
            if pname in ["CO", "O", "DI", "S"]:
                return f".{pname}({pad_port(pname, pval)})"
            return port_match.group(0)
        new_ports = re.sub(r"\.(\w+)\((.*?)\)", replace_port, ports, flags=re.DOTALL)
        return f"CARRY4 {name} ({new_ports});"

    content = re.sub(r"CARRY4\s+([\\\S ]+?)\s*\((.*?)\);", fix_carry4, content, flags=re.DOTALL)
    
    # Insert dummy wires into vivado_wrapper
    if dummy_wires:
        wires_block = "\n" + "\n".join(dummy_wires) + "\n"
        pattern = r"(module\s+vivado_wrapper\s*\(.*?\)\s*;)"
        if re.search(pattern, content, re.DOTALL):
            content = re.sub(pattern, r"\1" + wires_block, content, count=1, flags=re.DOTALL)
        else:
            pattern = r"(module\s+vivado_wrapper\s*;)"
            content = re.sub(pattern, r"\1" + wires_block, content, count=1, flags=re.DOTALL)

    print("Step 5: Appending RAMB36E1 wrapper...")
    # Generate RAMB36E1 wrapper (simplified for brevity, but functional)
    ram_params = []
    for i in range(16): ram_params.append(f"parameter [255:0] INITP_{i:02X} = 256'h0;")
    for i in range(128): ram_params.append(f"parameter [255:0] INIT_{i:02X} = 256'h0;")
    params_str = "\n  ".join(ram_params)
    init_concat = "{" + ",".join([f"INIT_{i:02X}" for i in range(127, -1, -1)]) + "}"
    
    ram_wrapper = f"""
module RAMB36E1 (
  output [31:0] DOADO, output [31:0] DOBDO, output [3:0] DOPADOP, output [3:0] DOPBDOP,
  output CASCADEOUTA, output CASCADEOUTB, output INJECTDBITERR, output INJECTSBITERR,
  output [7:0] ECCPARITY, output RDADDRECC,
  input [31:0] DIADI, input [31:0] DIBDI, input [3:0] DIPADIP, input [3:0] DIPBDIP,
  input [15:0] ADDRARDADDR, input [15:0] ADDRBWRADDR, input CASCADEINA, input CASCADEINB,
  input CLKARDCLK, input CLKBWRCLK, input ENARDEN, input ENBWREN,
  input REGCEAREGCE, input REGCEB, input RSTRAMARSTRAM, input RSTRAMB,
  input RSTREGARSTREG, input RSTREGB, input [3:0] WEA, input [7:0] WEBWE
);
  {params_str}
  custom_sram #(.ADDR_WIDTH(16), .DATA_WIDTH(32), .MEMSIZE(32768), .INIT({init_concat})) mem_inst (
    .CLK(CLKARDCLK), .A1ADDR(ADDRARDADDR), .A1DATA(DIADI), .A1EN(WEA),
    .B1ADDR(ADDRARDADDR), .B1DATA(DOADO), .B1EN(ENARDEN),
    .A2ADDR(ADDRBWRADDR), .A2DATA(DIBDI), .A2EN(WEBWE[3:0]),
    .B2ADDR(ADDRBWRADDR), .B2DATA(DOBDO), .B2EN(ENBWREN)
  );
endmodule
"""
    content += "\n" + ram_wrapper

    with open(out_file, 'w') as f:
        f.write(content)
    
    print(f"Successfully applied all patches to {out_file}")

if __name__ == '__main__':
    main()
