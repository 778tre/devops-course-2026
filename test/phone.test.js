const test = require("node:test");
const assert = require("node:assert/strict");
const normalize = require("../phone");
for (const raw of ["+7 (900) 000-00-00", "89000000000", "79000000000"]) {
  test("Принимается " + raw, () => assert.equal(normalize(raw), "+79000000000"));
}
for (const raw of ["", "123", "+89000000000", "69000000000", "790000000000", "7900000000a"]) {
  test("Отклоняется: " + (raw || "пустая строка"), () => assert.throws(() => normalize(raw), /Введите|Нужны/));
}

test("Пробелы вокруг номера допустимы", () => {
  assert.equal(normalize("  +7 900 000 00 00  "), "+79000000000");
});
test("Второй плюс запрещён", () => assert.throws(() => normalize("++79000000000"), /Нужны/));
