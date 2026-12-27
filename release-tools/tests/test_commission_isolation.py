import subprocess
import unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
class EditionIsolationTests(unittest.TestCase):
    def test_identity(self):
        subprocess.run(['python3',str(ROOT/'source/tests/ckmt_identity.py')],check=True)
