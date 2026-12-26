function main(): i64 {
    // Letters, digits, symbols, space
    if ('A' != 65 || 'z' != 122 || '0' != 48 || ' ' != 32) { return 1; }
    if ('/' != 47 || '*' != 42 || '(' != 40 || ')' != 41) { return 2; }
    if ('{' != 123 || '}' != 125 || '[' != 91 || ']' != 93) { return 3; }
    if ('"' != 34 || '~' != 126 || '=' != 61 || ';' != 59) { return 4; }

    // Escape sequences
    if ('\n' != 10 || '\t' != 9 || '\r' != 13 || '\0' != 0) { return 5; }
    if ('\a' != 7 || '\b' != 8 || '\f' != 12 || '\v' != 11) { return 6; }
    if ('\\' != 92 || '\'' != 39 || '\"' != 34) { return 7; }

    // Hex byte escapes (\xHH)
    if ('\x00' != 0 || '\x0a' != 10 || '\x41' != 65 || '\xff' != 255 || '\xFF' != 255) { return 8; }

    // u8 adaptation and arithmetic
    var b: u8 = 'Z';
    if (b != 90) { return 9; }
    var diff: i64 = 'd' - 'a';
    if (diff != 3) { return 10; }

    return 0;
}
