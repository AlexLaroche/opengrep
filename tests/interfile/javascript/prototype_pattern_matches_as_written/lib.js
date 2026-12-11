export function Printer() {}

Printer.prototype.print = function (line) {
  // ruleid: prototype-pattern-matches-as-written
  emit(line);
};

export function other(line) {
  // ok: prototype-pattern-matches-as-written
  emit(line);
}
