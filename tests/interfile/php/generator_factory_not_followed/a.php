<?php
class Svc {
  function run($x) {
    // ok: generator-factory-not-followed
    sink($x);
  }
}
function make() {
  yield 1;
  return new Svc();
}
