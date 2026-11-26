import importlib.machinery
import importlib.util
import unittest
from pathlib import Path

GATE = Path(__file__).resolve().parents[1] / "bin" / "gate"
loader = importlib.machinery.SourceFileLoader("factory_gate", str(GATE))
spec = importlib.util.spec_from_loader("factory_gate", loader)
gate = importlib.util.module_from_spec(spec)
loader.exec_module(gate)


class ProtectedTest(unittest.TestCase):
    def test_added_file_under_protected_path_is_blocked(self):
        self.assertTrue(gate.is_protected("A", "assets/golden/new/sprite.lua", ["assets/golden/*"]))

    def test_modified_protected_file_is_blocked(self):
        self.assertTrue(gate.is_protected("M", "assets/palette.lua", ["assets/palette.lua"]))

    def test_deleted_protected_file_is_blocked(self):
        self.assertTrue(gate.is_protected("D", "assets/golden/hat/render.png", ["assets/golden/*"]))

    def test_unprotected_path_passes(self):
        self.assertFalse(gate.is_protected("A", "assets/sprites/rat/sprite.lua", ["assets/golden/*"]))


if __name__ == "__main__":
    unittest.main()
