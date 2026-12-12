import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "source"))

from patcher.manager.patcher import MANAGER_GATE_X64


GATE = bytes.fromhex("80 78 08 00 74 47")
FIX = bytes.fromhex("c6 40 08 01 90 90")

# mov rdx, [rsp+0x58] ; mov [rax+0x60], rdx   (Antigravity <= 2.39)
TAIL_DISP8 = bytes.fromhex("48 8b 54 24 58 48 89 50 60")
# mov rdx, [rsp+0x90] ; mov [rax+0x60], rdx   (Antigravity 2.40.0)
TAIL_DISP32 = bytes.fromhex("48 8b 94 24 90 00 00 00 48 89 50 60")


class ManagerGateTests(unittest.TestCase):
    def assert_unpatched(self, data):
        kind, offset, gate = MANAGER_GATE_X64.resolve(data)
        self.assertEqual(kind, "unpatched")
        self.assertEqual(offset, 0)
        self.assertEqual(gate.fix, FIX)

    def test_disp8_signature(self):
        self.assert_unpatched(GATE + TAIL_DISP8)

    def test_disp32_signature(self):
        self.assert_unpatched(GATE + TAIL_DISP32)

    def test_patched(self):
        for tail in (TAIL_DISP8, TAIL_DISP32):
            with self.subTest(tail=tail.hex()):
                kind, offset, gate = MANAGER_GATE_X64.resolve(FIX + tail)
                self.assertEqual(kind, "patched")
                self.assertEqual(offset, 0)
                self.assertEqual(gate.fix, FIX)

    def test_missing_signature(self):
        with self.assertRaises(LookupError):
            MANAGER_GATE_X64.resolve(b"\x00" * 64)

    def test_duplicate_signature_is_rejected(self):
        with self.assertRaisesRegex(LookupError, "not unique"):
            MANAGER_GATE_X64.resolve((GATE + TAIL_DISP32) * 2)


if __name__ == "__main__":
    unittest.main()
