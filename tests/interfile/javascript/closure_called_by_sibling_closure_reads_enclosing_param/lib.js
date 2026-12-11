export function compile(input) {
  let clean = input;
  clean = "";
  function compileInput() {
    // ruleid: closure-called-by-sibling-closure-reads-enclosing-param
    sink(input);
    // ok: closure-called-by-sibling-closure-reads-enclosing-param
    sink(clean);
  }
  function ret() {
    return compileInput();
  }
  return ret;
}
