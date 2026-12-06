from pathlib import Path
import unittest


SOURCE = Path(__file__).resolve().parents[1] / "mods/gamelab-hands/scripts/GameLab/HandsUi.as"


class MenuDiagnosticTests(unittest.TestCase):
    def test_existing_call_and_guard_are_unchanged(self):
        source = SOURCE.read_text()
        verb = source.split("void VerbMenuContinue(", 1)[1].split("\n\t}\n", 1)[0]
        self.assertEqual(verb.count("ContinueGame();"), 1)
        self.assertLess(verb.index("GetLocalPlayerRecord()"), verb.index('MenuContinueDiagnostic("before")'))
        self.assertLess(verb.index('MenuContinueDiagnostic("before")'), verb.index("ContinueGame();"))
        self.assertLess(verb.index("ContinueGame();"), verb.index('MenuContinueDiagnostic("after")'))
        self.assertIn('Emit(Reply(id, true).Str("did", "ContinueGame"));', verb)
        self.assertIn("g_menuContinueDiagnostics < 30", verb)

    def test_diagnostic_uses_sdk_fields_and_bounded_output(self):
        source = SOURCE.read_text()
        diagnostic = source.split("void MenuContinueDiagnostic(", 1)[1].split("\n\t}\n", 1)[0]
        for field in ("cast<BaseGameMode>(g_gameMode)", "GetCurrentWindow()", "m_objects.length()",
                      "cast<WindowMainMenu>", "menu.m_menuState", 'GetVarInt("g_save_slot")',
                      'GetVarBool("g_save_slot_cloud")', "Reflect::GetTypeName(g_gameMode)",
                      "Reflect::GetTypeName(top)"):
            self.assertIn(field, diagnostic)
        self.assertIn('j.Close().length() <= 507', diagnostic)
        self.assertIn('"line too long"', diagnostic)
        for mutation in ("OnFunc(", "ContinueGame(", "SetVar(", "AddWindowObject("):
            self.assertNotIn(mutation, diagnostic)


if __name__ == "__main__":
    unittest.main()
