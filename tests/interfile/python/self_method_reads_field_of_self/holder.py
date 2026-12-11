class Holder:
    def run(self):
        self.emit()

    def emit(self):
        # ruleid: self-method-reads-field-of-self
        sink(self.x)
