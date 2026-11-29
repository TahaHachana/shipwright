-- | End-to-end tests: run the slug executable that cabal builds for the
-- tests (see build-tool-depends) and check its output and exit codes.
module Main (main) where

import Data.List (isInfixOf)
import GHC.IO.Encoding (setLocaleEncoding, utf8)
import System.Exit (ExitCode (..))
import System.Process (proc, readCreateProcessWithExitCode)
import Test.Hspec

-- | Run slug with these arguments and standard input.
slug :: [String] -> String -> IO (ExitCode, String, String)
slug args = readCreateProcessWithExitCode (proc "slug" args)

-- | Expect a successful run with this output.
succeeds :: [String] -> String -> String -> Expectation
succeeds args input output = slug args input `shouldReturn` (ExitSuccess, output, "")

-- | Expect a usage error (exit code 2) whose message contains this text.
usageError :: [String] -> String -> Expectation
usageError args message = do
  (code, out, err) <- slug args ""
  code `shouldBe` ExitFailure 2
  out `shouldBe` ""
  err `shouldSatisfy` (message `isInfixOf`)

main :: IO ()
main = do
  setLocaleEncoding utf8 -- for the pipes to and from slug
  hspec $ do
    describe "arguments" $ do
      it "slugifies an argument" $
        succeeds ["Hello, World!"] "" "hello-world\n"
      it "joins several arguments with a space" $
        succeeds ["Hello", "big", "World"] "" "hello-big-world\n"
      it "transliterates non-ASCII letters" $
        succeeds ["Crème Brûlée"] "" "creme-brulee\n"

    describe "standard input" $
      it "slugifies each line" $
        succeeds [] "First post\nCrème Brûlée\n\nDon't Panic\n" "first-post\ncreme-brulee\n\ndon-t-panic\n"

    describe "options" $ do
      it "accepts --sep, --max and --keep-case" $
        succeeds ["--sep", "_", "--max", "9", "--keep-case", "One Two Three"] "" "One_Two\n"
      it "accepts the short forms" $
        succeeds ["-s", ".", "-m", "7", "-k", "One Two Three"] "" "One.Two\n"
      it "prints the version" $ do
        (code, out, _) <- slug ["--version"] ""
        code `shouldBe` ExitSuccess
        out `shouldStartWith` "slug "

    describe "usage errors exit with code 2" $ do
      it "rejects a letter as separator" $
        usageError ["--sep", "x", "text"] "invalid separator"
      it "rejects a separator of two characters" $
        usageError ["--sep=ab", "text"] "single character"
      it "rejects a non-numeric maximum" $
        usageError ["--max", "ten", "text"] "--max"
      it "rejects a negative maximum" $
        usageError ["--max", "-1", "text"] "--max"
      it "rejects unknown options" $
        usageError ["--frobnicate"] "--frobnicate"
