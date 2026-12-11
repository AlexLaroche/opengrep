export function Options(raw) {
  if (!(this instanceof Options)) {
    return new Options(raw);
  }
  // ruleid: prototype-function-called-without-new-stays-function
  sink(raw);
  this.raw = raw;
}

Options.prototype.get = function () {
  return this.raw;
};
