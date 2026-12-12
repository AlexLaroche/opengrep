function afterTrue() {
  var x = source();
  // ok: or-right-operand-runs-when-left-is-false
  return true || sink(x);
}

function afterFalse() {
  var x = source();
  // ruleid: or-right-operand-runs-when-left-is-false
  return false || sink(x);
}

function andAfterFalse() {
  var x = source();
  // ok: or-right-operand-runs-when-left-is-false
  return false && sink(x);
}

function andAfterTrue() {
  var x = source();
  // ruleid: or-right-operand-runs-when-left-is-false
  return true && sink(x);
}
