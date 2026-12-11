from generate import generate, constant


def replaced(alt):
    (alt or generate)(source())


def known():
    # ok: call-of-or-calls-each-operand
    sink((constant or generate)(source()))
