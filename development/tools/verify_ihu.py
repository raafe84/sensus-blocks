#!/usr/bin/env python3
"""Static inspection only. Passing does not establish in-car compatibility."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import sys
ROOT=Path(__file__).resolve().parents[1]
def inspect(path,sdk):
    b=path.read_bytes()
    if b[:2]!=b"MZ":raise ValueError("Missing MZ signature")
    pe,=struct.unpack_from("<I",b,60)
    if b[pe:pe+4]!=b"PE\0\0":raise ValueError("Missing PE signature")
    opt=pe+24
    machine,sections=struct.unpack_from("<HH",b,pe+4)
    magic,=struct.unpack_from("<H",b,opt)
    os_version=struct.unpack_from("<HH",b,opt+40)
    sub_version=struct.unpack_from("<HH",b,opt+48)
    subsys,=struct.unpack_from("<H",b,opt+68)
    ep,=struct.unpack_from("<I",b,opt+16)
    if (machine,magic,os_version,sub_version,subsys)!=(0x1c2,0x10b,(7,0),(7,0),9):
        raise ValueError("Unexpected target PE fields")
    if ep&1:raise ValueError("Entry point must be ARM state")
    optsz,=struct.unpack_from("<H",b,pe+20)
    word=None
    for i in range(sections):
        _,va,rs,ro=struct.unpack_from("<IIII",b,opt+optsz+40*i+8)
        if va<=ep and ep+4<=va+rs:
            word,=struct.unpack_from("<I",b,ro+ep-va)
            break
    if word!=0xE92D4010:raise ValueError("Unexpected SDK ARM entry stub")
    sys.path.insert(0,str(sdk/"samples/dim-custom-image/ihu"))
    import toolchain
    types,imports,_=toolchain.pe_info(str(path))
    expected={"COREDLL.dll","Qt5Core.dll","Qt5Gui.dll","Qt5Quick.dll"}
    if set(imports)!=expected:raise ValueError("Unexpected static DLL imports")
    if not set(types)<={0,3}:raise ValueError("Invalid relocation types")
    if any(v.startswith("__") for names in imports.values() for v in names):
        raise ValueError("Compiler helper imports")
    if toolchain.newer_than_a9(str(path)):raise ValueError("Unexpected CPU instructions")
    return {"file":path.name,"bytes":len(b),"sha256":hashlib.sha256(b).hexdigest(),
            "format":"PE32", "machine":"0x01c2 (ARM/Thumb)", "os_version":"7.0",
            "subsystem":"Windows CE GUI (9)", "sections":sections,"arm_entry_rva":hex(ep),
            "sdk_entry_stub":"PASS","relocation_types":sorted(types),
            "static_import_counts":{dll:len(names) for dll,names in imports.items()},
            "cpu_scan":"PASS (SDK heuristic)","static_validation":"PASS",
            "run_on_vehicle":"NOT TESTED","vehicle_release_ready":False}
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sdk",required=True)
    parser.add_argument("--exe",default=str(ROOT/"build/bench_only/SensusBlocksDev.exe"))
    a=parser.parse_args()
    sdk=Path(a.sdk).resolve()
    if (sdk/"sdk").is_dir():sdk=sdk/"sdk"
    print(json.dumps(inspect(Path(a.exe),sdk),indent=2))
if __name__=="__main__":main()
