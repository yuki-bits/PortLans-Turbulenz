#!/usr/bin/env python3
"""Inspeciona um APK (somente leitura) antes de qualquer port.

Uso:
    python3 tools/inspect_apk.py jogo.apk
    python3 tools/inspect_apk.py jogo.apk --json
    python3 tools/inspect_apk.py jogo.apk --symbols 20

O que ela faz:
  - lista ABIs e bibliotecas .so do APK, com tamanho e hash;
  - le o cabecalho ELF de cada .so (classe, arquitetura);
  - conta simbolos indefinidos da tabela dinamica (o loader precisa
    prover todos eles);
  - procura marcadores de familias de engine por nome de simbolo/string.

O que ela NAO faz:
  - nao extrai nada, nao executa o jogo, nao decide sozinha se o port
    vai funcionar. O veredito continua manual (veja docs/02).

Somente biblioteca padrao do Python 3.
"""
import argparse
import hashlib
import json
import struct
import sys
import zipfile

MARKERS = {
    "jni_onload": b"JNI_OnLoad",
    "controller_codes": b"ControllerCodeToName",
    "controller_state": b"nativeControllerState",
    "mediaplayer_jni": b"doMediaPlayer",
    "bgm_manager": b"BGMManager",
    "dcontroller_state": b"DControllerState",
    "sdl_main": b"SDL_main",
}
MARKERS_LOWER = {
    "unity": (b"libunity", b"unityplayer"),
    "godot": (b"godot",),
    "cocos": (b"cocos2d", b"libcocos"),
}

MACHINE_NAMES = {40: "ARM (32-bit)", 183: "AArch64", 62: "x86-64", 3: "x86"}


def elf_info(data):
    """Retorna dict com classe/arquitetura e simbolos indefinidos."""
    info = {"elf": False}
    if len(data) < 64 or data[:4] != b"\x7fELF":
        return info
    info["elf"] = True
    ei_class = data[4]
    info["class"] = "64-bit" if ei_class == 2 else "32-bit" if ei_class == 1 else str(ei_class)
    if ei_class != 2 or data[5] != 1:
        info["note"] = "parser cobre ELF64 little-endian; use readelf/next para detalhes"
        return info
    e_machine = struct.unpack_from("<H", data, 18)[0]
    info["machine"] = MACHINE_NAMES.get(e_machine, str(e_machine))
    try:
        e_shoff = struct.unpack_from("<Q", data, 0x28)[0]
        e_shentsize, e_shnum = struct.unpack_from("<HH", data, 0x3A)
    except struct.error:
        return info
    if not e_shoff or not e_shnum:
        return info
    sections = []
    for i in range(e_shnum):
        off = e_shoff + i * e_shentsize
        if off + 64 > len(data):
            break
        (name, typ, _flags, _addr, soff, size, link, _info,
         _align, entsize) = struct.unpack_from("<IIQQQQIIQQ", data, off)
        sections.append((typ, soff, size, link, entsize))
    undefined = []
    for typ, soff, size, link, entsize in sections:
        if typ != 11 or not entsize:  # SHT_DYNSYM
            continue
        if link >= len(sections):
            continue
        _, stroff, strsize, _, _ = sections[link]
        count = size // entsize
        for j in range(count):
            symoff = soff + j * entsize
            if symoff + 24 > len(data):
                break
            st_name, _info_b, _other, st_shndx = struct.unpack_from("<IBBH", data, symoff)
            if st_shndx != 0 or st_name == 0:
                continue
            end = data.find(b"\x00", stroff + st_name, stroff + strsize)
            if end < 0:
                continue
            undefined.append(data[stroff + st_name:end].decode("utf-8", "replace"))
    info["undefined_count"] = len(undefined)
    info["undefined_sample"] = undefined[:50]
    return info


def inspect_apk(path):
    result = {"apk": path, "libs": []}
    with zipfile.ZipFile(path) as apk:
        infos = apk.infolist()
        result["entries"] = len(infos)
        assets = [i for i in infos if i.filename.startswith("assets/")]
        result["assets_entries"] = len(assets)
        result["assets_uncompressed_bytes"] = sum(i.file_size for i in assets)
        abis = {}
        for info in infos:
            parts = info.filename.split("/")
            if len(parts) == 3 and parts[0] == "lib" and parts[2].endswith(".so"):
                abis.setdefault(parts[1], []).append(info)
        result["abis"] = {abi: len(v) for abi, v in sorted(abis.items())}
        # ordem: arm64 primeiro (escopo deste repo), depois as demais
        ordered = sorted(abis.items(), key=lambda kv: (kv[0] != "arm64-v8a", kv[0]))
        for abi, members in ordered:
            for info in members:
                data = apk.read(info.filename)
                entry = {
                    "abi": abi,
                    "name": info.filename,
                    "bytes": len(data),
                    "sha256": hashlib.sha256(data).hexdigest(),
                }
                entry.update(elf_info(data))
                low = data.lower()
                entry["markers"] = sorted(
                    [k for k, needle in MARKERS.items() if needle in data]
                    + [k for k, needles in MARKERS_LOWER.items()
                       if any(n in low for n in needles)]
                )
                result["libs"].append(entry)
    return result


def hints(result):
    hints = []
    abis = result.get("abis", {})
    if "arm64-v8a" not in abis:
        hints.append("SEM arm64-v8a: fora do escopo deste loader (so ARM64).")
    arm = [lib for lib in result["libs"] if lib.get("machine") == "AArch64"]
    markers = set()
    for lib in arm:
        markers.update(lib.get("markers", []))
    family = {"bgm_manager", "dcontroller_state", "controller_codes", "mediaplayer_jni"}
    if family & markers:
        hints.append(
            "Indicios da familia documentada neste repo "
            "(simbolos de BGM/controle). Mesmo assim: inspecione JNI e a "
            "tabela de controles deste APK antes de reutilizar codigo."
        )
    if "unity" in markers:
        hints.append("Marcador de Unity: este repo nao cobre Unity.")
    if "godot" in markers:
        hints.append("Marcador de Godot: este repo nao cobre Godot.")
    if not hints:
        hints.append("Sem marcador conhecido: identificar a engine manualmente (docs/02).")
    return hints


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("apk")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--symbols", type=int, default=0,
                    help="mostrar ate N simbolos indefinidos por lib")
    args = ap.parse_args()
    try:
        result = inspect_apk(args.apk)
    except (zipfile.BadZipFile, OSError) as exc:
        print(f"erro: nao consegui ler o APK: {exc}", file=sys.stderr)
        return 2
    if args.json:
        print(json.dumps({"result": result, "hints": hints(result)}, indent=2))
        return 0
    print(f"APK: {result['apk']}")
    print(f"entradas: {result['entries']} | assets: {result['assets_entries']} "
          f"({result['assets_uncompressed_bytes']/1e6:.1f} MB descompactado)")
    print(f"ABIs: {result['abis']}")
    for lib in result["libs"]:
        undef = lib.get("undefined_count", "?")
        print(f"\n{lib['name']} ({lib['bytes']/1e6:.2f} MB)")
        print(f"  ELF: {lib.get('class','?')} {lib.get('machine','?')} "
              f"| indefinidos: {undef} | sha256: {lib['sha256'][:16]}...")
        if lib.get("markers"):
            print(f"  marcadores: {', '.join(lib['markers'])}")
        if args.symbols:
            for sym in lib.get("undefined_sample", [])[:args.symbols]:
                print(f"    undef: {sym}")
    print("\nIndicios (nao e veredito):")
    for h in hints(result):
        print(f"  - {h}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
