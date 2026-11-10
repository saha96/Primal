import unittest
from semver import parse_semver

class TestSemver(unittest.TestCase):
    def test_stable_version(self):
        res = parse_semver("v1.2.3")
        self.assertEqual(res["versionName"], "1.2.3")
        self.assertEqual(res["versionCode"], 1020399)
        self.assertFalse(res["isPrerelease"])

    def test_rc_prerelease(self):
        res = parse_semver("v0.1.0-rc.1")
        self.assertEqual(res["versionName"], "0.1.0-rc.1")
        # 0*1_000_000 + 1*10_000 + 0*100 + (20 + 1) = 10021
        self.assertEqual(res["versionCode"], 10021)
        self.assertTrue(res["isPrerelease"])

    def test_alpha_prerelease(self):
        res = parse_semver("v2.5.8-alpha.3")
        self.assertEqual(res["versionName"], "2.5.8-alpha.3")
        # 2*1_000_000 + 5*10_000 + 8*100 + (0 + 3) = 2050803
        self.assertEqual(res["versionCode"], 2050803)
        self.assertTrue(res["isPrerelease"])

    def test_invalid_tag(self):
        with self.assertRaises(ValueError):
            parse_semver("not-semver")

        with self.assertRaises(ValueError):
            parse_semver("v1.105.0")  # Minor > 99

if __name__ == "__main__":
    unittest.main()
