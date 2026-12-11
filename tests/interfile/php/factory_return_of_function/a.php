<?php
class Svc {
  function run($x) {
    // ruleid: factory-return-of-function
    sink($x);
  }
}
function make() {
  return new Svc();
}
