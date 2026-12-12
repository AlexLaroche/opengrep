function negatedTrueBranch() {
  const x = source();
  if (!x) {
    // ok: falsy-branch
    sink(x);
  }
}

function plainTrueBranch() {
  const x = source();
  if (x) {
    // ruleid: falsy-branch
    sink(x);
  }
}
