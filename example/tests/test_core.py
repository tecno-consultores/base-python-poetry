"""Stdlib unittest suite verifying Python, Poetry, ODBC/FreeTDS, and C headers."""

from __future__ import annotations

import pathlib
import shutil
import unittest

from poetry_smoke.core import compute_checksum


class PoetrySmokeTest(unittest.TestCase):
    def test_compute_checksum(self) -> None:
        self.assertEqual(compute_checksum([10, 20, 30]), 140)
        self.assertEqual(compute_checksum([]), 0)
        with self.assertRaises(ValueError):
            compute_checksum([-1])

    def test_native_odbc_freetds_and_c_headers_present(self) -> None:
        self.assertIsNotNone(shutil.which("odbcinst"), "odbcinst missing")
        self.assertIsNotNone(shutil.which("tsql"), "tsql missing")
        include_roots = [
            pathlib.Path("/usr/include"),
            pathlib.Path("/usr/include/x86_64-linux-gnu"),
            pathlib.Path("/usr/include/aarch64-linux-gnu"),
        ]
        required_headers = [
            "ffi.h",
            "jpeglib.h",
            "webp/decode.h",
            "openssl/ssl.h",
            "sql.h",
        ]
        for header in required_headers:
            found = any((root / header).is_file() for root in include_roots)
            self.assertTrue(found, f"Missing native C header: {header}")


if __name__ == "__main__":
    unittest.main()
