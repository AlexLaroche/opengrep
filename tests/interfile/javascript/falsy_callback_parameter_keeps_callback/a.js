function run(cb, x) {
  if (!cb) {
    log('no callback');
  }
  cb(x);
}

function go() {
  run(function (y) {
    // ruleid: falsy-callback-parameter-keeps-callback
    sink(y);
  }, source());
  run(function (y) {
    // ok: falsy-callback-parameter-keeps-callback
    log(y);
  }, source());
}
