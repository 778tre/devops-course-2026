function normalizePhone(raw) {
  const digits = raw.replace(/[\s()-]/g, "");
  if (!digits) throw new Error("Введите номер телефона.");
  if (!/^(?:\+?7|8)[0-9]{10}$/.test(digits)) {
    throw new Error("Нужны 11 цифр с началом +7, 7 или 8.");
  }
  return "+7" + digits.slice(-10);
}
if (typeof module !== "undefined") module.exports = normalizePhone;
