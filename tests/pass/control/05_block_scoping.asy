function helper(p: i64): i64 {
    if (true) {
        var p: i64 = 99;
        if (p != 99) { return 0; }
    }
    return p;
}

function main(): i64 {
    // 1. Sequential for loops reusing variable name i
    var sum: i64 = 0;
    for (var i: i64 = 0; i < 4; i = i + 1) {
        sum = sum + i;
    }
    for (var i: i64 = 0; i < 3; i = i + 1) {
        sum = sum + i;
    }
    if (sum != 9) { return 1; }

    // 2. Sibling blocks reusing x with different types
    if (true) {
        var x: i64 = 42;
        if (x != 42) { return 2; }
    }
    if (true) {
        var x: bool = true;
        if (!x) { return 3; }
    }

    // 3. Shadowing outer variable without mutating it
    var v: i64 = 10;
    if (true) {
        var v: i64 = 20;
        if (v != 20) { return 4; }
    }
    if (v != 10) { return 5; }

    // 4. Initializer reads outer binding of same name
    var w: i64 = 10;
    if (true) {
        var w: i64 = w + 5;
        if (w != 15) { return 6; }
    }
    if (w != 10) { return 7; }

    // 5. Shadowing function parameter in inner block
    if (helper(7) != 7) { return 8; }

    // 6. Local variable sharing a function name doesn't break calls
    var helper: i64 = 5;
    if (helper(helper) != 5) { return 9; }

    return 0;
}
