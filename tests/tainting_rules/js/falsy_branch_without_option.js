function negatedTrueBranch() {
  var x = source();
  if (!x) {
    // ruleid: falsy-branch-without-option
    sink(x);
  }
}
