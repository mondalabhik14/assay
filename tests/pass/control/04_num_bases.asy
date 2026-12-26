function main(): i64 {
    // Hexadecimal (0x / 0X)
    if (0x0 != 0 || 0xFF != 255 || 0xff != 255 || 0X1a != 26) { return 1; }
    if (0x401000 != 4198400) { return 2; }
    if (0xFFFFFFFFFFFFFFFF != (0 - 1)) { return 3; }

    // Binary (0b / 0B)
    if (0b0 != 0 || 0b1010 != 10 || 0B11111111 != 255) { return 4; }

    // Octal (0o / 0O)
    if (0o0 != 0 || 0o755 != 493 || 0O644 != 420) { return 5; }

    // u8 adaptation and bitwise ops
    var mask: u8 = 0xFF;
    if (mask != 255) { return 6; }
    var bits: i64 = 0b1100 & 0b1010;
    if (bits != 0b1000) { return 7; }

    return 0;
}
