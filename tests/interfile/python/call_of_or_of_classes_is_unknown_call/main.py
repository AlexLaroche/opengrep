from lib import A, B


def tainted():
    o = (A or B)(source())
    # ruleid: call-of-or-of-classes-is-unknown-call
    sink(o.data)


def constant():
    o = (A or B)("constant")
    # ok: call-of-or-of-classes-is-unknown-call
    sink(o.data)
