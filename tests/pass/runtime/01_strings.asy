// EXPECT_EXIT: 0
// EXPECT_OUT: 5
// EXPECT_OUT: 72
// EXPECT_OUT: 10
// EXPECT_OUT: 34
// EXPECT_OUT: 92
// EXPECT_OUT: 0

function first_byte(s: str): u8 {
    return str_byte(s, 0);
}

function identity(s: str): str {
    return s;
}

function main(): i64 {
    const s: str = "Hi\"\\\n";
    var t: str = identity(s);
    var empty: str = "";

    var n: i64 = str_len(t);
    write(n);

    var b0: u8 = first_byte(t);
    if (b0 == 72) { write(72); } else { write(0); }

    var b4: u8 = str_byte(t, 4);
    if (b4 == 10) { write(10); } else { write(0); }

    var b2: u8 = str_byte(t, 2);
    if (b2 == 34) { write(34); } else { write(0); }

    var b3: u8 = str_byte(t, 3);
    if (b3 == 92) { write(92); } else { write(0); }

    write(str_len(empty));

    const esc: str = "\n\t\r\0\a\b\f\v\\\'\"\x00\x41\xFF\x0aB";
    if (str_len(esc) != 16) { return 1; }
    if (str_byte(esc, 0) != '\n' || str_byte(esc, 1) != '\t') { return 2; }
    if (str_byte(esc, 2) != '\r' || str_byte(esc, 3) != '\0') { return 3; }
    if (str_byte(esc, 4) != '\a' || str_byte(esc, 5) != '\b') { return 4; }
    if (str_byte(esc, 6) != '\f' || str_byte(esc, 7) != '\v') { return 5; }
    if (str_byte(esc, 8) != '\\' || str_byte(esc, 9) != '\'') { return 6; }
    if (str_byte(esc, 10) != '"') { return 7; }
    if (str_byte(esc, 11) != 0x00 || str_byte(esc, 12) != 0x41) { return 8; }
    if (str_byte(esc, 13) != 0xFF || str_byte(esc, 14) != 0x0a) { return 9; }
    if (str_byte(esc, 15) != 'B') { return 10; }
    return 0;
}
