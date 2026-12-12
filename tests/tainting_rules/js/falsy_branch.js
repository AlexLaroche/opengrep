function negatedTrueBranch() {
  var x = source();
  if (!x) {
    // ok: falsy-branch
    sink(x);
  }
}

function plainFalseBranch() {
  var x = source();
  if (x) {
    other();
  } else {
    // ok: falsy-branch
    sink(x);
  }
}

function plainTrueBranch() {
  var x = source();
  if (x) {
    // ruleid: falsy-branch
    sink(x);
  }
}

function negatedFalseBranch() {
  var x = source();
  if (!x) {
    other();
  } else {
    // ruleid: falsy-branch
    sink(x);
  }
}

function falsyBranchJoinsCleanBranch() {
  var x = source();
  if (!x) {
    other();
  } else {
    x = 'obj';
  }
  // ok: falsy-branch
  sink(x);
}

function falsyBranchJoinsTaintedBranch() {
  var x = source();
  if (!x) {
    other();
  }
  // ruleid: falsy-branch
  sink(x);
}

function falsyFieldKeepsTaint() {
  var o = source();
  if (!o.name) {
    // ruleid: falsy-branch
    sink(o.name);
  }
}

function falsyElementKeepsTaint() {
  var a = source();
  if (!a[0]) {
    // ruleid: falsy-branch
    sink(a[0]);
  }
}

function orRightOperandAfterFalsy() {
  var x = source();
  // ruleid: falsy-branch
  return !x || sink(x);
}

function orRightOperandAfterTruthy() {
  var x = source();
  // ok: falsy-branch
  return x || sink(x);
}
