function main(): i64 {
    if (true) {
        var leaked: i64 = 1;
        if (leaked != 1) { return 1; }
    }
    return leaked;
}
