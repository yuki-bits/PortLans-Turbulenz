#!/usr/bin/env python3
"""Loader de referencia: binario original (v1) -> versao final (v4).

So vale para o build exato do loader de referencia (hashes no README
desta pasta). Nao aplique em outro binario sem rederivar os enderecos.

Correcoes aplicadas, em ordem:
  menu: D-pad cima/baixo sintetiza o eixo Y alem do X que ja existia;
  musica: a faixa inteira e enfileirada no OpenAL (nao so os ~4s iniciais);
  gamepad: o nome anunciado passa a conter a substring que a engine
  classifica como Xbox.

Uso:  python3 patch-reference-loader.py ENTRADA SAIDA
Confere asserts de padrao em cada ponto. MD5 esperado da SAIDA:
  cd3b840bc24280fa2451606123feae7e
"""
import struct, sys

TA, TO = 0x10188DC, 0x88DC  # .text vaddr/offset do binario

def main():
    src, dst = sys.argv[1], sys.argv[2]
    d = bytearray(open(src, 'rb').read())
    def off(v): return v - TA + TO
    def getw(v): return struct.unpack_from('<I', d, off(v))[0]
    def setw(v, w): struct.pack_into('<I', d, off(v), w)

    # ---- v2a: recompute_axes sintetiza ly (substitui bloco start_select_axes,
    #      desligado por padrao) @0x10222fc..0x1022384 ----
    assert getw(0x10222FC) == 0xB0000188  # adrp x8,1053000 (entrada do bloco)
    B = 0x10222FC
    def adrp(rd, target, pc):
        diff = ((target & ~0xFFF) - (pc & ~0xFFF)) >> 12
        return 0x90000000 | ((diff & 3) << 29) | (((diff >> 2) & 0x7FFFF) << 5) | rd
    def ldr_u(rt, rn, byteoff): return 0xB9400000 | ((byteoff >> 2) << 10) | (rn << 5) | rt
    words = [
        adrp(9, 0x1053000, B),      # x9 = pagina de held[]
        ldr_u(8, 9, 1808),          # w8 = held[PAD_UP]   (0x1053710)
        ldr_u(9, 9, 1812),          # w9 = held[PAD_DOWN] (0x1053714)
        0x2A09010A,                 # orr w10,w8,w9
        0x3400000A | (9 << 5),      # cbz w10 -> fim (b)
        0x2F00E400,                 # movi d0,#0
        0x1E2E1001,                 # fmov s1,#1.0
        0x7100013F,                 # cmp w9,#0 (down)
        0x1E201C22,                 # fcsel s2,s1,s0,ne  (down?1:0)
        0x7100011F,                 # cmp w8,#0 (up)
        0x1E201C20,                 # fcsel s0,s1,s0,ne  (up?1:0)
        0x1E203840,                 # fsub s0,s2,s0      ly = down-up
        0xBD0007E0,                 # str s0,[sp,#4]     next[1]=ly
        0x14000000 | (((0x1022384 - (B + 13 * 4)) // 4) & 0x3FFFFFF),  # b fim
    ]
    for i, w in enumerate(words): setw(B + i * 4, w)
    for v in range(B + 14 * 4, 0x1022384, 4): setw(v, 0xD503201F)  # nop fill

    # ---- v2b: bgm_play chunk 22050 -> 4194304 samples (faixa inteira) ----
    cnt = 0
    for v in range(0x102D4D0, 0x102D9E4, 4):
        if getw(v) == 0x528AC44B:   # mov w11,#0x5622
            setw(v, 0x52A0080B)     # mov w11,#0x400000
            cnt += 1
    assert cnt == 4, cnt

    # ---- v3+v4: nome anunciado do controle ----
    assert d[0x32BF:0x32BF + 22].startswith(b'YukiBits Handheld Pad\x00')
    new = b'Xbox 360 pad\x00'       # v4 final (contem substring "box 360 pad")
    d[0x32BF:0x32BF + len(new)] = new
    for i in range(0x32BF + len(new), 0x32BF + 22): d[i] = 0
    w = getw(0x1021F9C)             # add x9,x9,#0x28c em sdl_open_first_pad
    assert (w >> 10) & 0xFFF == 0x28C
    setw(0x1021F9C, (w & ~(0xFFF << 10)) | (0x2BF << 10))
    assert getw(0x1021FA8) == 0x9A940134   # csel x20,x9,x20,eq
    setw(0x1021FA8, 0xAA0903F4)            # mov x20,x9 (nome Xbox incondicional)

    open(dst, 'wb').write(d)
    print('ok ->', dst)

if __name__ == '__main__':
    main()
