def falsy_object_may_hold_data():
    node = source()
    if not node:
        # ruleid: falsy-branch
        sink(node)
